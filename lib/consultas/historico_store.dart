part of '../listas/listas_store.dart';

typedef CorredorHistorico = ({
  EtapaCompra etapa,
  List<ItemDeCaixa> itens,
  BigInt subtotal,
  bool parcial,
});

extension HistoricoLocal on ListasStore {
  ItemDeCaixa _itemHistorico(Row r, EtapaCompra etapa) {
    final centavos = r['subtotal_centavos'] as String?;
    return (
      etapa: etapa,
      linha: _lerLinha(r),
      subtotal: centavos == null ? null : BigInt.parse(centavos),
    );
  }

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
    for (final r in _linhasNoPercurso(compra)) {
      final id = r['corredor_id'] as int;
      itens[id]!.add(_itemHistorico(r, porId[id]!));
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
