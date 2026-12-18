import 'package:material_ui/material_ui.dart';

import '../aparencia/tema.dart';
import '../listas/listas_store.dart';
import 'precos.dart';

typedef PendenciaPreco = ({EtapaCompra etapa, LinhaCompra linha});

class RodapePrecos extends StatelessWidget {
  const RodapePrecos({
    super.key,
    required this.subtotal,
    required this.total,
    required this.ausentes,
    required this.aoCorrigir,
  });
  final TotalCarrinho subtotal, total;
  final List<PendenciaPreco> ausentes;
  final ValueChanged<PendenciaPreco> aoCorrigir;

  Future<void> _mostrarPendencias(BuildContext context) async {
    final escolha = await showModalBottomSheet<PendenciaPreco>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => ListView(
        children: [
          const ListTile(title: Text('Produtos sem preço')),
          for (final pendente in ausentes)
            ListTile(
              title: Text(
                [
                  pendente.linha.nome,
                  pendente.linha.marca,
                  pendente.linha.embalagem,
                ].where((s) => s.isNotEmpty).join(' · '),
              ),
              subtitle: Text(pendente.etapa.nome),
              onTap: () => Navigator.pop(ctx, pendente),
            ),
        ],
      ),
    );
    if (context.mounted && escolha != null) aoCorrigir(escolha);
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: PainelVidro(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${subtotal.semPreco > 0 ? "Subtotal parcial" : "Subtotal do corredor"}: ${subtotal.valor}',
            ),
            Text(
              '${total.semPreco > 0 ? "Total parcial" : "Total"}: ${total.valor}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (ausentes.isNotEmpty)
              TextButton(
                onPressed: () => _mostrarPendencias(context),
                child: Text('Sem preço: ${total.semPreco}'),
              ),
          ],
        ),
      ),
    ),
  );
}
