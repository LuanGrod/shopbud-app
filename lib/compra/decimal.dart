/// Interpreta dígitos sem separador de milhar, sem passar por ponto flutuante.
int? lerDecimalEscalado(String texto, int casas) {
  final partes = texto.trim().replaceAll(',', '.').split('.');
  if (partes.length > 2 || partes.any((p) => !RegExp(r'^\d+$').hasMatch(p))) {
    return null;
  }
  final fracao = partes.length == 2 ? partes.last : '';
  if (fracao.length > casas) return null;
  return int.tryParse(partes.first + fracao.padRight(casas, '0'));
}

String exibirDecimal(int valor, int casas, {bool fixo = false}) {
  final n = valor.toString().padLeft(casas + 1, '0');
  final inteiro = n.substring(0, n.length - casas);
  final resto = n.substring(n.length - casas);
  final fracao = fixo ? resto : resto.replaceFirst(RegExp(r'0+$'), '');
  return fracao.isEmpty ? inteiro : '$inteiro,$fracao';
}
