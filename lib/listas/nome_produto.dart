import 'package:diacritic/diacritic.dart';

/// Chave de consulta do catálogo. A grafia original fica no produto.
String normalizarNomeProduto(String nome) {
  final palavras = removeDiacritics(nome.toLowerCase())
      .replaceAll(RegExp(r'\p{M}', unicode: true), '')
      .replaceAll(RegExp(r'[\s\p{Pd}]+', unicode: true), ' ')
      .trim();
  return palavras.replaceAllMapped(
    RegExp(r'(\d) (?=(?:kg|mg|g|ml|l|un|unid|cm|mm|m)\b)'),
    (m) => m[1]!,
  );
}
