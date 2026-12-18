part of '../listas/listas_store.dart';

extension GastosLocal on ListasStore {
  GastosPeriodo gastosNoPeriodo(
    FiltroGastos filtro,
    DateTime hoje, {
    PeriodoGastos? personalizado,
  }) => _transacao(() {
    PeriodoGastos? historico;
    if (filtro == FiltroGastos.completo) {
      final limites = _db
          .select(
            "SELECT min(confirmado_em) AS primeira, max(confirmado_em) AS ultima FROM compras WHERE estado='finalizada'",
          )
          .single;
      if (limites['primeira'] case final int primeira) {
        historico = PeriodoGastos(
          DateTime.fromMillisecondsSinceEpoch(primeira),
          DateTime.fromMillisecondsSinceEpoch(limites['ultima'] as int),
        );
      }
    }
    final periodo = PeriodoGastos.resolver(
      filtro,
      hoje,
      historico: historico,
      personalizado: personalizado,
    );
    final pagamentos = _db.select(
      """
        SELECT confirmado_em, pago_centavos FROM compras
        WHERE estado='finalizada' AND confirmado_em >= ? AND confirmado_em < ?
        ORDER BY confirmado_em
        """,
      [
        periodo.inicio.millisecondsSinceEpoch,
        periodo.limiteExclusivo.millisecondsSinceEpoch,
      ],
    );
    var linha = 0;
    var total = BigInt.zero;
    final pontos = <PontoGastos>[];
    for (final intervalo in periodo.pontos) {
      var pago = BigInt.zero;
      final limite = intervalo.limiteExclusivo.millisecondsSinceEpoch;
      while (linha < pagamentos.length &&
          (pagamentos[linha]['confirmado_em'] as int) < limite) {
        pago += BigInt.parse(pagamentos[linha]['pago_centavos'] as String);
        linha++;
      }
      total += pago;
      pontos.add((intervalo: intervalo, pago: pago));
    }
    return (periodo: periodo, pontos: pontos, total: total);
  }, leitura: true);
}
