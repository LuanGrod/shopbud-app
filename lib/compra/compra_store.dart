part of '../listas/listas_store.dart';

const _esquemaCompras = '''
  CREATE TABLE compras (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    lista_origem INTEGER REFERENCES listas(id) ON DELETE SET NULL,
    loja TEXT NOT NULL,
    estado TEXT NOT NULL DEFAULT 'ativa',
    posicao_atual INTEGER NOT NULL
  );
  CREATE UNIQUE INDEX uma_compra_ativa ON compras(estado) WHERE estado='ativa';
  CREATE TABLE percurso_compra (
    id INTEGER PRIMARY KEY, compra_id INTEGER NOT NULL REFERENCES compras(id) ON DELETE CASCADE,
    nome TEXT NOT NULL, posicao INTEGER NOT NULL, UNIQUE(compra_id,posicao)
  );
  CREATE TABLE linhas_compra (
    id INTEGER PRIMARY KEY, corredor_id INTEGER NOT NULL REFERENCES percurso_compra(id) ON DELETE CASCADE,
    produto_id INTEGER NOT NULL, nome TEXT NOT NULL, posicao INTEGER NOT NULL,
    quantidade INTEGER NOT NULL DEFAULT 0 CHECK(quantidade>=0), preco_centavos INTEGER,
    UNIQUE(corredor_id,posicao)
  );
''';

typedef CompraAtiva = ({int id, String loja, int posicaoAtual});
typedef EtapaCompra = ({int id, String nome, int posicao});
typedef LinhaCompra = ({
  int id,
  int produtoId,
  String nome,
  int quantidadeMilesimos,
  String unidade,
  String marca,
  String embalagem,
  String observacao,
  int? precoCentavos,
  ModoPreco modo,
  bool zeroAConfirmar,
});

class CondicaoDaCompra implements Exception {
  const CondicaoDaCompra(this.mensagem);
  final String mensagem;
}

extension ComprasLocais on ListasStore {
  CompraAtiva? compraAtiva() {
    final r = _db
        .select(
          "SELECT id,loja,posicao_atual FROM compras WHERE estado='ativa'",
        )
        .firstOrNull;
    return r == null
        ? null
        : (
            id: r['id'] as int,
            loja: r['loja'] as String,
            posicaoAtual: r['posicao_atual'] as int,
          );
  }

  List<EtapaCompra> percursoDaCompra(int compra) => [
    for (final r in _db.select(
      'SELECT id,nome,posicao FROM percurso_compra WHERE compra_id=? ORDER BY posicao',
      [compra],
    ))
      (
        id: r['id'] as int,
        nome: r['nome'] as String,
        posicao: r['posicao'] as int,
      ),
  ];

  List<LinhaCompra> linhasDoCorredor(int corredor) => [
    for (final r in _db.select(
      'SELECT * FROM linhas_compra WHERE corredor_id=? ORDER BY posicao',
      [corredor],
    ))
      _lerLinha(r),
  ];

  LinhaCompra _lerLinha(Row r) {
    final valor = r['preco_centavos'] as int?;
    final pendente = valor == 0 && r['zero_confirmado'] == 0;
    return (
      id: r['id'] as int,
      produtoId: r['produto_id'] as int,
      nome: r['nome'] as String,
      quantidadeMilesimos: r['quantidade_milesimos'] as int,
      unidade: r['unidade'] as String,
      marca: r['marca'] as String,
      embalagem: r['embalagem'] as String,
      observacao: r['observacao'] as String,
      precoCentavos: pendente ? null : valor,
      zeroAConfirmar: pendente,
      modo: ModoPreco.values.byName(r['modo_preco'] as String),
    );
  }

  /// Todas as linhas, o seletor e o cabeçalho vêm da mesma versão da sessão.
  ({
    CompraAtiva ativa,
    List<EtapaCompra> percurso,
    int index,
    List<LinhaCompra> linhas,
    TotalCarrinho subtotal,
    TotalCarrinho total,
    List<({EtapaCompra etapa, LinhaCompra linha})> ausentes,
  })?
  lerCompraAtual(int id) => _transacao(() {
    final ativa = compraAtiva();
    if (ativa == null || ativa.id != id) return null;
    final percurso = percursoDaCompra(id);
    final index = percurso.indexWhere(
      (etapa) => etapa.posicao == ativa.posicaoAtual,
    );
    final subtotal = TotalCarrinho(), total = TotalCarrinho();
    final ausentes = <({EtapaCompra etapa, LinhaCompra linha})>[];
    final atuais = <LinhaCompra>[];
    final etapas = {for (final etapa in percurso) etapa.id: etapa};
    for (final row in _db.select(
      'SELECT l.* FROM linhas_compra l JOIN percurso_compra p ON p.id=l.corredor_id WHERE p.compra_id=? ORDER BY p.posicao,l.posicao',
      [id],
    )) {
      final etapa = etapas[row['corredor_id']]!;
      final linha = _lerLinha(row);
      final visivel = etapa.id == percurso[index].id;
      if (visivel) atuais.add(linha);
      if (linha.quantidadeMilesimos == 0) continue;
      final valor = subtotalLinha(
        quantidadeMilesimos: linha.quantidadeMilesimos,
        precoCentavos: linha.precoCentavos,
        unidade: linha.unidade,
        modo: linha.modo,
      );
      total.incluir(valor);
      if (visivel) subtotal.incluir(valor);
      if (valor == null) ausentes.add((etapa: etapa, linha: linha));
    }
    return (
      total: total,
      subtotal: subtotal,
      ausentes: ausentes,
      ativa: ativa,
      percurso: percurso,
      index: index,
      linhas: atuais,
    );
  }, leitura: true);

  /// A troca confirmada remove a sessão observada apenas se o novo percurso puder ser criado.
  int iniciarCompra(int lista, {int? substituir}) {
    late int compra;
    _alterar(() {
      final ativa = compraAtiva();
      if (ativa?.id != substituir) {
        throw const CondicaoDaCompra(
          'A compra ativa mudou. Confira a tela inicial.',
        );
      }
      final origem = listaPorId(lista);
      if (origem == null) {
        throw const CondicaoDaCompra('Escolha uma lista para iniciar.');
      }
      final percurso = _db.select(
        'SELECT id,nome,posicao FROM corredores WHERE lista_id=? ORDER BY posicao',
        [lista],
      );
      if (percurso.isEmpty) {
        throw const CondicaoDaCompra(
          'Adicione um corredor antes de iniciar a compra.',
        );
      }
      if (substituir != null) _apagarAtiva(substituir);
      _db.execute(
        'INSERT INTO compras(lista_origem,origem_copiada,loja,posicao_atual) VALUES(?,?,?,?)',
        [lista, lista, origem.nome, percurso.first['posicao']],
      );
      compra = _db.lastInsertRowId;
      for (final etapa in percurso) {
        _db.execute(
          'INSERT INTO percurso_compra(compra_id,nome,posicao) VALUES(?,?,?)',
          [compra, etapa['nome'], etapa['posicao']],
        );
        final corredor = _db.lastInsertRowId;
        _db.execute('INSERT INTO origem_etapa(etapa,corredor) VALUES(?,?)', [
          corredor,
          etapa['id'],
        ]);
        _db.execute(
          'INSERT OR IGNORE INTO produtos_iniciais(compra,produto) SELECT ?,produto_id FROM vinculos WHERE corredor_id=?',
          [compra, etapa['id']],
        );
        _db.execute(
          '''
          INSERT INTO linhas_compra(corredor_id,produto_id,nome,posicao)
          SELECT ?,p.id,p.nome,v.posicao FROM vinculos v JOIN produtos p ON p.id=v.produto_id
          WHERE v.corredor_id=?
        ''',
          [corredor, etapa['id']],
        );
      }
    });
    return compra;
  }

  void visitarCorredor(int compra, int etapa) => _alterar(() {
    _db.execute(
      '''
      UPDATE compras SET posicao_atual=(SELECT posicao FROM percurso_compra WHERE id=?)
      WHERE id=? AND estado='ativa' AND EXISTS(SELECT 1 FROM percurso_compra WHERE id=? AND compra_id=?)
    ''',
      [etapa, compra, etapa, compra],
    );
    if (_db.updatedRows != 1) {
      throw const CondicaoDaCompra('Este percurso já não está ativo.');
    }
  });

  void descartarCompra(int id) => _alterar(() => _apagarAtiva(id));

  void _apagarAtiva(int id) {
    _db.execute("DELETE FROM compras WHERE id=? AND estado='ativa'", [id]);
    if (_db.updatedRows != 1) {
      throw const CondicaoDaCompra('Esta compra já foi encerrada.');
    }
  }
}
