part of '../listas/listas_store.dart';

const _migrarVariacoes = '''
ALTER TABLE linhas_compra RENAME TO linhas_v5;
CREATE TABLE linhas_compra (
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 corredor_id INTEGER NOT NULL REFERENCES percurso_compra(id) ON DELETE CASCADE,
 produto_id INTEGER NOT NULL, nome TEXT NOT NULL, posicao INTEGER NOT NULL,
 quantidade_milesimos INTEGER NOT NULL DEFAULT 0 CHECK(typeof(quantidade_milesimos)='integer' AND quantidade_milesimos>=0),
 preco_centavos INTEGER CHECK(preco_centavos>=0),
 unidade TEXT NOT NULL DEFAULT 'un' CHECK(trim(unidade)<>''),
 marca TEXT NOT NULL DEFAULT '', embalagem TEXT NOT NULL DEFAULT '', observacao TEXT NOT NULL DEFAULT '',
 UNIQUE(corredor_id,posicao)
);
INSERT INTO linhas_compra(id,corredor_id,produto_id,nome,posicao,quantidade_milesimos,preco_centavos)
 SELECT id,corredor_id,produto_id,nome,posicao,quantidade*1000,preco_centavos FROM linhas_v5;
DROP TABLE linhas_v5;
''';

typedef DetalhesVariacao = ({
  int quantidadeMilesimos,
  int? precoCentavos,
  String unidade,
  String marca,
  String embalagem,
  String observacao,
});

extension VariacoesLocais on ListasStore {
  void _exigirCorredorAtivo(int compra, int corredor) {
    final registro = _db.select(
      """
      SELECT 1 FROM percurso_compra p JOIN compras c ON c.id=p.compra_id
      WHERE c.id=? AND c.estado='ativa' AND p.id=?
    """,
      [compra, corredor],
    );
    if (registro.isEmpty) {
      throw const CondicaoDaCompra('Esta compra foi encerrada.');
    }
  }

  void _exigirLinhaAlterada() {
    if (_db.updatedRows != 1) {
      throw const CondicaoDaCompra('Esta variação foi removida.');
    }
  }

  void definirQuantidade(int compra, int corredor, int linha, int milesimos) =>
      _alterar(() {
        _exigirCorredorAtivo(compra, corredor);
        if (milesimos < 0) throw const CondicaoDaCompra('Quantidade inválida.');
        _db.execute(
          'UPDATE linhas_compra SET quantidade_milesimos=? WHERE id=? AND corredor_id=?',
          [milesimos, linha, corredor],
        );
        _exigirLinhaAlterada();
      });

  void ajustarUmaUnidade(
    int compra,
    int corredor,
    int linha, {
    required bool aumentar,
  }) => _alterar(() {
    _exigirCorredorAtivo(compra, corredor);
    _db.execute(
      'UPDATE linhas_compra SET quantidade_milesimos=max(0,quantidade_milesimos+?) WHERE id=? AND corredor_id=?',
      [aumentar ? 1000 : -1000, linha, corredor],
    );
    _exigirLinhaAlterada();
  });

  void removerVariacao(int compra, int corredor, int linha) => _alterar(() {
    _exigirCorredorAtivo(compra, corredor);
    _db.execute('DELETE FROM linhas_compra WHERE id=? AND corredor_id=?', [
      linha,
      corredor,
    ]);
    _exigirLinhaAlterada();
  });

  void salvarVariacao(
    int compra,
    int corredor,
    DetalhesVariacao dados, {
    required String nome,
    int? produto,
    int? linha,
    bool criarDistinto = false,
    ModoPreco modo = ModoPreco.unitario,
    bool zeroConfirmado = false,
  }) => _alterar(() {
    _exigirCorredorAtivo(compra, corredor);
    if (nome.trim().isEmpty ||
        dados.unidade.trim().isEmpty ||
        dados.quantidadeMilesimos < 0 ||
        (dados.precoCentavos ?? 0) < 0) {
      throw const CondicaoDaCompra('Confira os dados da variação.');
    }
    if (dados.precoCentavos == 0 && !zeroConfirmado) {
      throw const CondicaoDaCompra('Confirme o preço zero.');
    }
    if (linha == null) {
      if (produto == null &&
          !criarDistinto &&
          correspondencias(nome).isNotEmpty) {
        throw const CondicaoDaCompra(
          'Escolha um cadastro ou crie um produto distinto.',
        );
      }
      if (produto != null &&
          _db.select('SELECT id FROM produtos WHERE id=?', [produto]).isEmpty) {
        throw const CondicaoDaCompra(
          'O produto selecionado não está no catálogo.',
        );
      }
      final idProduto = produto ?? _criarProduto(nome);
      _db.execute(
        'INSERT INTO linhas_compra(corredor_id,produto_id,nome,posicao) VALUES(?,?,?,?)',
        [
          corredor,
          idProduto,
          nome.trim(),
          _proximaPosicao('linhas_compra', 'corredor_id', corredor),
        ],
      );
      linha = _db.lastInsertRowId;
    }
    _db.execute(
      'UPDATE linhas_compra SET quantidade_milesimos=?,preco_centavos=?,modo_preco=?,zero_confirmado=?,unidade=?,marca=?,embalagem=?,observacao=? WHERE corredor_id=? AND id=?',
      [
        dados.quantidadeMilesimos,
        dados.precoCentavos,
        modo.name,
        dados.precoCentavos == 0 && zeroConfirmado ? 1 : 0,
        dados.unidade.trim(),
        dados.marca.trim(),
        dados.embalagem.trim(),
        dados.observacao.trim(),
        corredor,
        linha,
      ],
    );
    _exigirLinhaAlterada();
  });
}
