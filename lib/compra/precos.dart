enum ModoPreco { unitario, porReferencia, total }

String unidadeReferencia(String unidade) => switch (unidade) {
  'g' => 'kg',
  'ml' => 'L',
  _ => unidade,
};

int _fatorReferencia(String unidade) =>
    unidadeReferencia(unidade) != unidade ? 1000 : 1;

/// Entradas não negativas. A divisão inteira evita perda de precisão e o
/// produto intermediário em BigInt não transborda ao multiplicar dois int64.
BigInt _arredondar(BigInt numerador, BigInt denominador) =>
    (numerador + denominador ~/ BigInt.two) ~/ denominador;

BigInt? subtotalLinha({
  required int quantidadeMilesimos,
  required int? precoCentavos,
  required String unidade,
  required ModoPreco modo,
}) {
  if (quantidadeMilesimos == 0) return BigInt.zero;
  if (precoCentavos == null) return null;
  final preco = BigInt.from(precoCentavos);
  if (modo == ModoPreco.total) return preco;
  final fator = modo == ModoPreco.porReferencia ? _fatorReferencia(unidade) : 1;
  return _arredondar(
    preco * BigInt.from(quantidadeMilesimos),
    BigInt.from(1000 * fator),
  );
}

BigInt? equivalenteCentavos({
  required int quantidadeMilesimos,
  required int? precoCentavos,
  required String unidade,
  required ModoPreco modo,
}) {
  if (precoCentavos == null) return null;
  final preco = BigInt.from(precoCentavos);
  final fator = _fatorReferencia(unidade);
  return switch (modo) {
    ModoPreco.unitario => preco * BigInt.from(fator),
    ModoPreco.porReferencia => preco,
    ModoPreco.total =>
      quantidadeMilesimos == 0
          ? null
          : _arredondar(
              preco * BigInt.from(fator * 1000),
              BigInt.from(quantidadeMilesimos),
            ),
  };
}

String moeda(BigInt centavos) {
  final texto = centavos.toString().padLeft(3, '0');
  return 'R\$ ${texto.substring(0, texto.length - 2)},${texto.substring(texto.length - 2)}';
}

String moedaFalada(BigInt centavos) {
  final reais = centavos ~/ BigInt.from(100);
  final resto = centavos % BigInt.from(100);
  return '$reais ${reais == BigInt.one ? 'real' : 'reais'} e $resto ${resto == BigInt.one ? 'centavo' : 'centavos'}';
}

class TotalCarrinho {
  BigInt centavos = BigInt.zero;
  int semPreco = 0;
  int comPreco = 0;

  void incluir(BigInt? subtotal) {
    if (subtotal == null) {
      semPreco++;
    } else {
      centavos += subtotal;
      comPreco++;
    }
  }

  String get valor =>
      semPreco > 0 && comPreco == 0 ? 'Aguardando preços' : moeda(centavos);
}
