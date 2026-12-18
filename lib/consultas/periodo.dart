enum FiltroGastos {
  mesAtual('Mês atual'),
  trintaDias('Últimos 30 dias'),
  tresMeses('Últimos três meses'),
  seisMeses('Últimos seis meses'),
  anoAtual('Ano atual'),
  anoAnterior('Ano civil anterior'),
  completo('Período completo'),
  personalizado('Personalizado');

  const FiltroGastos(this.rotulo);
  final String rotulo;
}

/// Dias civis do calendário local. Construções por ano/mês/dia evitam
/// pressupor que cada dia tenha exatamente 24 horas no fuso do aparelho.
class PeriodoGastos {
  PeriodoGastos(DateTime inicio, DateTime fim)
    : inicio = DateTime(inicio.year, inicio.month, inicio.day),
      fim = DateTime(fim.year, fim.month, fim.day) {
    if (this.fim.isBefore(this.inicio)) {
      throw ArgumentError('O fim precisa ser igual ou posterior ao início.');
    }
  }
  final DateTime inicio;
  final DateTime fim;

  DateTime get limiteExclusivo => DateTime(fim.year, fim.month, fim.day + 1);
  int get dias =>
      DateTime.utc(
        fim.year,
        fim.month,
        fim.day,
      ).difference(DateTime.utc(inicio.year, inicio.month, inicio.day)).inDays +
      1;

  static PeriodoGastos resolver(
    FiltroGastos filtro,
    DateTime hoje, {
    PeriodoGastos? historico,
    PeriodoGastos? personalizado,
  }) {
    final ano = hoje.year, mes = hoje.month, dia = hoje.day;
    // Janela móvel terminando hoje. Usa o dia correspondente do mês
    // anterior à janela (limitado ao fim daquele mês), exclusive.
    DateTime inicioMovel(int meses) {
      final ultimoDia = DateTime(ano, mes - meses + 1, 0).day;
      return DateTime(ano, mes - meses, dia.clamp(1, ultimoDia) + 1);
    }

    return switch (filtro) {
      FiltroGastos.mesAtual => PeriodoGastos(DateTime(ano, mes), hoje),
      FiltroGastos.trintaDias => PeriodoGastos(
        DateTime(ano, mes, dia - 29),
        hoje,
      ),
      FiltroGastos.tresMeses => PeriodoGastos(inicioMovel(3), hoje),
      FiltroGastos.seisMeses => PeriodoGastos(inicioMovel(6), hoje),
      FiltroGastos.anoAtual => PeriodoGastos(DateTime(ano), hoje),
      FiltroGastos.anoAnterior => PeriodoGastos(
        DateTime(ano - 1),
        DateTime(ano - 1, 12, 31),
      ),
      FiltroGastos.completo => historico ?? PeriodoGastos(hoje, hoje),
      FiltroGastos.personalizado =>
        personalizado ?? (throw ArgumentError('Informe as datas.')),
    };
  }

  Iterable<PeriodoGastos> get pontos sync* {
    final duracao = dias;
    // Em consultas muito longas, manter até cerca de 60 pontos no gráfico.
    final meses = (fim.year - inicio.year) * 12 + fim.month - inicio.month + 1;
    final passoMeses = (meses + 59) ~/ 60;
    var data = inicio;
    while (!data.isAfter(fim)) {
      final proxima = duracao <= 31
          ? DateTime(data.year, data.month, data.day + 1)
          : duracao <= 120
          ? DateTime(data.year, data.month, data.day + 7)
          : DateTime(data.year, data.month + passoMeses);
      final ultimo = DateTime(proxima.year, proxima.month, proxima.day - 1);
      yield PeriodoGastos(data, ultimo.isAfter(fim) ? fim : ultimo);
      data = proxima;
    }
  }
}

typedef PontoGastos = ({PeriodoGastos intervalo, BigInt pago});
typedef GastosPeriodo = ({
  PeriodoGastos periodo,
  List<PontoGastos> pontos,
  BigInt total,
});
