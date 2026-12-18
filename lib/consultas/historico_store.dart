part of '../listas/listas_store.dart';

typedef CorredorHistorico = ({
  EtapaCompra etapa,
  List<ItemDeCaixa> itens,
  BigInt subtotal,
  bool parcial,
});

extension HistoricoLocal on ListasStore {
  List<RegistroDeCompra> comprasFinalizadas() => [
    for (final r in _db.select(
      "SELECT * FROM compras WHERE estado='finalizada' ORDER BY confirmado_em DESC, id DESC",
    ))
      _lerRegistro(r),
  ];

  List<CorredorHistorico> corredoresHistoricos(int compra) => _transacao(() {
    if (registroConfirmado(compra) == null) return <CorredorHistorico>[];
    final etapas = percursoDaCompra(compra);
    final porId = {for (final etapa in etapas) etapa.id: etapa};
    final itens = {for (final etapa in etapas) etapa.id: <ItemDeCaixa>[]};
    for (final r in _db.select(
      '''SELECT l.* FROM linhas_compra l JOIN percurso_compra p ON p.id=l.corredor_id
             WHERE p.compra_id=? ORDER BY p.posicao,l.posicao''',
      [compra],
    )) {
      final id = r['corredor_id'] as int;
      final valor = r['subtotal_centavos'] as String?;
      itens[id]!.add((
        etapa: porId[id]!,
        linha: _lerLinha(r),
        subtotal: valor == null ? null : BigInt.parse(valor),
      ));
    }
    return [
      for (final e in etapas)
        (
          etapa: e,
          itens: List<ItemDeCaixa>.unmodifiable(itens[e.id]!),
          parcial: itens[e.id]!.any((i) => i.subtotal == null),
          subtotal: itens[e.id]!.fold(
            BigInt.zero,
            (s, i) => s + (i.subtotal ?? BigInt.zero),
          ),
        ),
    ];
  }, leitura: true);
}
