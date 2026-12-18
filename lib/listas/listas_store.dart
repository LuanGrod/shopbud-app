import 'package:flutter/foundation.dart';
import 'package:sqlite3/sqlite3.dart';

import 'nome_produto.dart';

part 'catalogo.dart';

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
      db.execute('PRAGMA foreign_keys = ON');
      store._transacao(() {
        if (db.userVersion > 3 || db.userVersion < 0) {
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
      });
      return store;
    } catch (_) {
      store.dispose();
      rethrow;
    }
  }

  void _transacao(void Function() executar) {
    _db.execute('BEGIN IMMEDIATE');
    try {
      executar();
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  void _alterar(void Function() executar) {
    _transacao(executar);
    notifyListeners();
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

  void criarLista(String nome) {
    _db.execute('INSERT INTO listas(nome) VALUES (?)', [nome.trim()]);
    notifyListeners();
  }

  void renomearLista(int id, String nome) {
    _db.execute('UPDATE listas SET nome = ? WHERE id = ?', [nome.trim(), id]);
    notifyListeners();
  }

  void excluirLista(int id) {
    _db.execute('DELETE FROM listas WHERE id = ?', [id]);
    notifyListeners();
  }

  void adicionarCorredor(int lista, String nome) {
    _db.execute(
      '''
      INSERT INTO corredores(lista_id, nome, posicao)
      SELECT ?, ?, coalesce(max(posicao), -1) + 1 FROM corredores WHERE lista_id = ?
    ''',
      [lista, nome.trim(), lista],
    );
    notifyListeners();
  }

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
    _db.close();
    super.dispose();
  }
}
