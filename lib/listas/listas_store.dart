import 'package:flutter/foundation.dart';
import 'package:sqlite3/sqlite3.dart';

import '../compra/precos.dart';
import '../consultas/periodo.dart';
import 'nome_produto.dart';
import 'modelo_arquivo.dart';

part 'catalogo.dart';
part '../caixa/caixa_store.dart';
part '../consultas/historico_store.dart';
part '../consultas/gastos_store.dart';
part '../consultas/produtos_store.dart';
part '../caixa/reaproveitamento.dart';
part '../compra/compra_store.dart';
part '../compra/variacoes_store.dart';
part '../compra/unidades_store.dart';
part 'intercambio_store.dart';

enum TemaApp { sistema, claro, escuro }

typedef Lista = ({int id, String nome});
typedef Corredor = ({int id, String nome});

/// Persiste o percurso local. Observadores só recebem mudanças já confirmadas.
class ListasStore extends ChangeNotifier {
  ListasStore._(this._db);
  final Database _db;

  factory ListasStore.abrir(String caminho) {
    final db = sqlite3.open(caminho);
    final store = ListasStore._(db);
    try {
      db.createFunction(
        functionName: 'normalizar',
        argumentCount: const AllowedArgumentCount(1),
        deterministic: true,
        function: (args) => normalizarNomeProduto(args.single as String),
      );
      db.execute('PRAGMA foreign_keys = ON');
      store._transacao(() {
        if (db.userVersion > 13 || db.userVersion < 0) {
          throw StateError('Versão da base incompatível.');
        }
        if (db.userVersion == 0) {
          db.execute('''
              CREATE TABLE listas (
                id INTEGER PRIMARY KEY, nome TEXT NOT NULL CHECK(trim(nome) <> '')
              );
              CREATE TABLE corredores (
                id INTEGER PRIMARY KEY,
                lista_id INTEGER NOT NULL REFERENCES listas(id) ON DELETE CASCADE,
                nome TEXT NOT NULL CHECK(trim(nome) <> ''),
                posicao INTEGER NOT NULL,
                UNIQUE(lista_id, posicao)
              );
            ''');
          db.userVersion = 1;
        }
        if (db.userVersion == 1) {
          db.execute(_esquemaCatalogo);
          db.userVersion = 3;
        } else if (db.userVersion == 2) {
          for (final row in db.select('SELECT id, nome FROM produtos')) {
            db.execute('UPDATE produtos SET chave = ? WHERE id = ?', [
              normalizarNomeProduto(row['nome'] as String),
              row['id'],
            ]);
          }
          db.userVersion = 3;
        }
        if (db.userVersion == 3) {
          db.execute('''CREATE TABLE preferencias(id INTEGER PRIMARY KEY CHECK(id=1), tema TEXT NOT NULL DEFAULT 'sistema', tutorial_visto INTEGER NOT NULL DEFAULT 0);
            INSERT INTO preferencias(id) VALUES(1);''');
          db.userVersion = 4;
        }
        if (db.userVersion == 4) {
          db.execute(_esquemaCompras);
          db.userVersion = 5;
        }
        if (db.userVersion == 5) {
          db.execute(_migrarVariacoes);
          db.userVersion = 6;
        }
        if (db.userVersion == 6 || db.userVersion == 7) {
          _migrarUnidades(db);
          db.userVersion = 8;
        }
        if (db.userVersion == 8) {
          db.execute(
            "ALTER TABLE linhas_compra ADD COLUMN modo_preco TEXT NOT NULL DEFAULT 'unitario' CHECK(modo_preco IN ('unitario','porReferencia','total'))",
          );
          db.userVersion = 9;
        }
        if (db.userVersion == 9) {
          // Bases anteriores guardavam o valor, mas não a confirmação de gratuidade.
          db.execute(
            "ALTER TABLE linhas_compra ADD COLUMN zero_confirmado INTEGER NOT NULL DEFAULT 0 CHECK(zero_confirmado IN (0,1))",
          );
          db.userVersion = 10;
        }
        if (db.userVersion == 10) {
          db.execute(_esquemaCaixa);
          db.userVersion = 11;
        }
        if (db.userVersion == 11) {
          db.execute(_esquemaReaproveitamento);
          db.userVersion = 12;
        }
        if (db.userVersion == 12) {
          db.execute(
            "CREATE INDEX IF NOT EXISTS compras_pagas_data ON compras(confirmado_em) WHERE estado='finalizada'",
          );
          db.userVersion = 13;
        }
      });
      final prefs = db
          .select('SELECT tema,tutorial_visto FROM preferencias WHERE id=1')
          .single;
      store._preferencias.value = (
        tema: TemaApp.values.byName(prefs['tema'] as String),
        tutorialVisto: prefs['tutorial_visto'] == 1,
      );
      return store;
    } catch (_) {
      store.dispose();
      rethrow;
    }
  }

  final _preferencias = ValueNotifier((
    tema: TemaApp.sistema,
    tutorialVisto: false,
  ));
  ValueListenable<({TemaApp tema, bool tutorialVisto})> get preferencias =>
      _preferencias;
  TemaApp get tema => _preferencias.value.tema;
  bool get tutorialVisto => _preferencias.value.tutorialVisto;

  void alterarTema(TemaApp novo) {
    _db.execute('UPDATE preferencias SET tema=? WHERE id=1', [novo.name]);
    _preferencias.value = (tema: novo, tutorialVisto: tutorialVisto);
  }

  void concluirTutorial() {
    _db.execute('UPDATE preferencias SET tutorial_visto=1 WHERE id=1');
    _preferencias.value = (tema: tema, tutorialVisto: true);
  }

  T _transacao<T>(T Function() executar, {bool leitura = false}) {
    _db.execute(leitura ? 'BEGIN' : 'BEGIN IMMEDIATE');
    try {
      final resultado = executar();
      _db.execute('COMMIT');
      return resultado;
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  T _alterar<T>(T Function() executar) {
    final resultado = _transacao(executar);
    notifyListeners();
    return resultado;
  }

  List<Lista> listas() => _nomes('SELECT id, nome FROM listas ORDER BY id', []);

  Lista? listaPorId(int id) =>
      _nomes('SELECT id, nome FROM listas WHERE id = ?', [id]).firstOrNull;

  List<Corredor> corredores(int lista) => _nomes(
    'SELECT id, nome FROM corredores WHERE lista_id = ? ORDER BY posicao',
    [lista],
  );

  List<({int id, String nome})> _nomes(String sql, List<Object?> args) => [
    for (final row in _db.select(sql, args))
      (id: row['id'] as int, nome: row['nome'] as String),
  ];

  int _inserirLista(String nome) {
    _db.execute('INSERT INTO listas(nome) VALUES (?)', [nome.trim()]);
    return _db.lastInsertRowId;
  }

  void criarLista(String nome) {
    _inserirLista(nome);
    notifyListeners();
  }

  int? duplicarLista(int origem, String nome) {
    int? copia;
    _alterar(() {
      if (listaPorId(origem) == null) return;
      copia = _inserirLista(nome);
      _db.execute(
        '''
        INSERT INTO corredores(lista_id, nome, posicao)
        SELECT ?, nome, posicao FROM corredores WHERE lista_id = ?
      ''',
        [copia, origem],
      );
      // A posição é única na filial e identifica inclusive corredores homônimos.
      _db.execute(
        '''
        INSERT INTO vinculos(corredor_id, produto_id, posicao)
        SELECT novo.id, v.produto_id, v.posicao
        FROM corredores antigo
        JOIN vinculos v ON v.corredor_id = antigo.id
        JOIN corredores novo ON novo.lista_id = ? AND novo.posicao = antigo.posicao
        WHERE antigo.lista_id = ?
      ''',
        [copia, origem],
      );
    });
    return copia;
  }

  void renomearLista(int id, String nome) {
    _db.execute('UPDATE listas SET nome = ? WHERE id = ?', [nome.trim(), id]);
    notifyListeners();
  }

  void excluirLista(int id) {
    _db.execute('DELETE FROM listas WHERE id = ?', [id]);
    notifyListeners();
  }

  // Só chamado em transação. Um arquivo externo pode usar até a última
  // posição SQLite. Compactar na ordem crescente conserva o percurso e UNIQUE.
  int _proximaPosicao(String tabela, String grupo, int id) {
    final ultima =
        _db.select(
              'SELECT MAX(posicao) AS ultima FROM $tabela WHERE $grupo=?',
              [id],
            ).single['ultima']
            as int?;
    if (ultima == null) return 0;
    if (ultima < 0x7fffffffffffffff) return ultima + 1;
    final linhas = _db.select(
      'SELECT rowid AS linha FROM $tabela WHERE $grupo=? ORDER BY posicao',
      [id],
    );
    for (final (posicao, row) in linhas.indexed) {
      _db.execute('UPDATE $tabela SET posicao=? WHERE rowid=?', [
        posicao,
        row['linha'],
      ]);
    }
    return linhas.length;
  }

  void adicionarCorredor(int lista, String nome) => _alterar(() {
    _db.execute('INSERT INTO corredores(lista_id,nome,posicao) VALUES(?,?,?)', [
      lista,
      nome.trim(),
      _proximaPosicao('corredores', 'lista_id', lista),
    ]);
  });

  void moverCorredor(int lista, int de, int para) {
    if (de == para) return;
    _transacao(() {
      final ordem = corredores(lista);
      ordem.insert(para, ordem.removeAt(de));
      // Libera as posições antes de aplicar a nova ordem para preservar UNIQUE.
      _db.execute(
        'UPDATE corredores SET posicao = -posicao - 1 WHERE lista_id = ?',
        [lista],
      );
      for (var i = 0; i < ordem.length; i++) {
        _db.execute('UPDATE corredores SET posicao = ? WHERE id = ?', [
          i,
          ordem[i].id,
        ]);
      }
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _preferencias.dispose();
    _db.close();
    super.dispose();
  }
}
