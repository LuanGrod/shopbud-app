import 'package:diacritic/diacritic.dart';

/// Chave de consulta do catálogo. A grafia original fica no produto.
String normalizarNomeProduto(String nome) {
  final palavras = removeDiacritics(nome.toLowerCase())
      .replaceAll(RegExp(r'\p{M}', unicode: true), '')
      .replaceAll(RegExp(r'[\s\p{Pd}]+', unicode: true), ' ')
      .trim();
  return palavras.replaceAllMapped(
    RegExp(
      r'(\d) (?=(?:kg|mg|g|ml|l|cm|mm|m|un|unid|unidades?|'
      r'pacotes?|pct|caixas?|cx|duzias?|dz|gramas?|quilos?|'
      r'quilogramas?|mililitros?|litros?)\b)',
    ),
    (m) => m[1]!,
  );
}
