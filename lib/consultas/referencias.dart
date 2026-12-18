import '../compra/precos.dart';
import '../listas/listas_store.dart';

typedef Apresentacao = ({String marca, String embalagem, String unidade});

Apresentacao apresentacao(String marca, String embalagem, String unidade) {
  String limpar(String texto) => texto.trim().replaceAll(RegExp(r'\s+'), ' ');
  return (
    marca: limpar(marca).toLowerCase(),
    embalagem: limpar(embalagem),
    unidade: marca.trim().isEmpty ? unidade : unidadeReferencia(unidade),
  );
}

typedef PrecoHistorico = ({
  PrecoExato preco,
  DateTime data,
  String loja,
  String marca,
});
typedef Referencias = ({PrecoHistorico menor, PrecoHistorico ultimo});

/// Recebe compras da mais recente à mais antiga. Um empate conserva a recente.
Map<Apresentacao, Referencias> referenciasPorApresentacao(
  List<CompraDoProduto> compras,
) {
  final resultado = <Apresentacao, Referencias>{};
  for (final compra in compras) {
    for (final item in compra.itens) {
      final l = item.linha;
      final preco = precoReferenciaExato(
        quantidadeMilesimos: l.quantidadeMilesimos,
        precoCentavos: l.precoCentavos,
        unidade: l.unidade,
        modo: l.modo,
      );
      if (preco == null) continue;
      final chave = apresentacao(l.marca, l.embalagem, l.unidade);
      final atual = (
        preco: preco,
        data: compra.data,
        loja: compra.loja,
        marca: l.marca,
      );
      final anterior = resultado[chave];
      resultado[chave] = (
        menor: anterior == null || preco.compareTo(anterior.menor.preco) < 0
            ? atual
            : anterior.menor,
        ultimo: anterior?.ultimo ?? atual,
      );
    }
  }
  return resultado;
}
