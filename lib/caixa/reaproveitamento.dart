part of '../listas/listas_store.dart';

enum DestinoDoModelo { manter, incorporar, criar }

typedef ChaveDeVinculo = ({int etapa, int produto});
typedef ProdutoNovo = ({ChaveDeVinculo chave, String nome, String corredor});
typedef EscolhaDeModelo = ({
  DestinoDoModelo destino,
  Set<ChaveDeVinculo> selecionados,
  String loja,
});
const manterModelo = (
  destino: DestinoDoModelo.manter,
  selecionados: <ChaveDeVinculo>{},
  loja: '',
);

// Metadados temporários da compra. A FK impede reutilizar um ID de corredor
// excluído e distingue corredores homônimos inclusive após renomear/reordenar.
const _esquemaReaproveitamento = '''
CREATE TABLE origem_etapa (
 etapa INTEGER PRIMARY KEY REFERENCES percurso_compra(id) ON DELETE CASCADE,
 corredor INTEGER NOT NULL REFERENCES corredores(id) ON DELETE CASCADE
);
CREATE TABLE produtos_iniciais (
 compra INTEGER NOT NULL REFERENCES compras(id) ON DELETE CASCADE,
 produto INTEGER NOT NULL,
 PRIMARY KEY(compra, produto)
);
''';

extension Reaproveitamento on ListasStore {
  List<ProdutoNovo> _novosParaOrigem(int compra) => [
    for (final r in _db.select(
      '''
      SELECT p.id AS etapa, l.produto_id, c.nome AS corredor, pr.nome
      FROM compras co JOIN percurso_compra p ON p.compra_id=co.id
      JOIN origem_etapa oe ON oe.etapa=p.id
      JOIN corredores c ON c.id=oe.corredor AND c.lista_id=co.lista_origem
      JOIN linhas_compra l ON l.corredor_id=p.id JOIN produtos pr ON pr.id=l.produto_id
      WHERE co.id=? AND co.estado='ativa' AND l.quantidade_milesimos>0
        AND NOT EXISTS (SELECT 1 FROM produtos_iniciais i WHERE i.compra=co.id AND i.produto=l.produto_id)
        AND NOT EXISTS (SELECT 1 FROM vinculos v JOIN corredores dest ON dest.id=v.corredor_id
                        WHERE dest.lista_id=co.lista_origem AND v.produto_id=l.produto_id)
      GROUP BY p.id,l.produto_id ORDER BY p.posicao,min(l.posicao)
    ''',
      [compra],
    ))
      (
        chave: (etapa: r['etapa'] as int, produto: r['produto_id'] as int),
        nome: r['nome'] as String,
        corredor: r['corredor'] as String,
      ),
  ];

  void _aplicarEscolha(RevisaoCaixa atual, EscolhaDeModelo escolha) {
    switch (escolha.destino) {
      case DestinoDoModelo.manter:
        return;
      case DestinoDoModelo.incorporar:
        final validos = atual.novos.map((v) => v.chave).toSet();
        if (escolha.selecionados.isEmpty ||
            !validos.containsAll(escolha.selecionados)) {
          throw const CondicaoDaCompra(
            'Revise os produtos selecionados na lista de origem.',
          );
        }
        for (final novo in atual.novos.where(
          (n) => escolha.selecionados.contains(n.chave),
        )) {
          final destino = _db.select(
            'SELECT corredor FROM origem_etapa WHERE etapa=?',
            [novo.chave.etapa],
          ).single;
          _vincular(destino['corredor'] as int, novo.chave.produto);
        }
      case DestinoDoModelo.criar:
        if (escolha.loja.trim().isEmpty) {
          throw const CondicaoDaCompra('Informe a loja da nova lista.');
        }
        final lista = _inserirLista(escolha.loja);
        final destinos = <int, int>{};
        for (final item in atual.positivos) {
          final corredor = destinos.putIfAbsent(item.etapa.id, () {
            _db.execute(
              'INSERT INTO corredores(lista_id,nome,posicao) VALUES(?,?,?)',
              [lista, item.etapa.nome, item.etapa.posicao],
            );
            return _db.lastInsertRowId;
          });
          _vincular(corredor, item.linha.produtoId);
        }
    }
  }
}
