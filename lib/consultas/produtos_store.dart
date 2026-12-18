part of '../listas/listas_store.dart';

typedef ResultadoProduto = ({int id, String nome, bool homonimo});
typedef CompraDoProduto = ({
  int compra,
  DateTime data,
  String loja,
  List<ItemDeCaixa> itens,
});

extension ConsultaProdutos on ListasStore {
  List<ResultadoProduto> buscarProdutos(String texto) {
    final termo = normalizarNomeProduto(texto);
    // UNION usa a identidade local: várias marcas ou filiais geram um resultado.
    const filtro = '''
      WHERE p.id IN (
        SELECT id FROM produtos WHERE instr(chave, ?1)>0
        UNION
        SELECT v.produto_id FROM listas s
        JOIN corredores c ON c.lista_id=s.id JOIN vinculos v ON v.corredor_id=c.id
        WHERE instr(normalizar(s.nome), ?1)>0
        UNION
        SELECT l.produto_id FROM compras c
        JOIN percurso_compra e ON e.compra_id=c.id JOIN linhas_compra l ON l.corredor_id=e.id
        WHERE c.estado='finalizada' AND l.quantidade_milesimos>0 AND (
          instr(normalizar(l.nome), ?1)>0 OR instr(normalizar(l.marca), ?1)>0
          OR instr(normalizar(l.observacao), ?1)>0 OR instr(normalizar(c.loja), ?1)>0)
      )
    ''';
    return [
      for (final row in _db.select(
        '''
      SELECT p.id,p.nome,EXISTS(SELECT 1 FROM produtos h WHERE h.chave=p.chave AND h.id<>p.id) AS homonimo
      FROM produtos p ${termo.isEmpty ? '' : filtro} ORDER BY p.chave,p.id
    ''',
        termo.isEmpty ? [] : [termo],
      ))
        (
          id: row['id'] as int,
          nome: row['nome'] as String,
          homonimo: row['homonimo'] == 1,
        ),
    ];
  }

  Produto? produtoPorId(int id) =>
      _nomes('SELECT id,nome FROM produtos WHERE id=?', [id]).firstOrNull;

  void corrigirNomeProduto(int id, String nome) => _alterar(() {
    _db.execute('UPDATE produtos SET nome=?,chave=? WHERE id=?', [
      nome.trim(),
      normalizarNomeProduto(nome),
      id,
    ]);
  });

  List<CompraDoProduto> comprasDoProduto(int id) {
    final compras = <int, CompraDoProduto>{};
    for (final r in _db.select(
      '''
      SELECT l.*,c.id AS compra,c.loja,c.confirmado_em,e.posicao AS ordem,e.nome AS corredor
      FROM linhas_compra l JOIN percurso_compra e ON e.id=l.corredor_id JOIN compras c ON c.id=e.compra_id
      WHERE c.estado='finalizada' AND l.produto_id=? AND l.quantidade_milesimos>0
      ORDER BY c.confirmado_em DESC,c.id DESC,e.posicao,l.posicao
    ''',
      [id],
    )) {
      final compra = r['compra'] as int;
      final entrada = compras.putIfAbsent(
        compra,
        () => (
          compra: compra,
          data: DateTime.fromMillisecondsSinceEpoch(r['confirmado_em'] as int),
          loja: r['loja'] as String,
          itens: <ItemDeCaixa>[],
        ),
      );
      final soma = r['subtotal_centavos'] as String?;
      entrada.itens.add((
        etapa: (
          id: r['corredor_id'] as int,
          posicao: r['ordem'] as int,
          nome: r['corredor'] as String,
        ),
        linha: _lerLinha(r),
        subtotal: soma == null ? null : BigInt.parse(soma),
      ));
    }
    return compras.values.toList();
  }
}
