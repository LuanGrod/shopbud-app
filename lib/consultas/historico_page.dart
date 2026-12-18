import 'package:material_ui/material_ui.dart';

import '../aparencia/tema.dart';
import '../compra/decimal.dart';
import '../compra/precos.dart';
import '../listas/listas_store.dart';
import 'gastos_page.dart';

String dataHistorica(DateTime data) {
  String dois(int valor) => valor.toString().padLeft(2, '0');
  return '${dois(data.day)}/${dois(data.month)}/${data.year} às ${dois(data.hour)}:${dois(data.minute)}';
}

class ConsultasPage extends StatelessWidget {
  const ConsultasPage({super.key, required this.store});
  final ListasStore store;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Consultas'),
      flexibleSpace: const CabecalhoVidro(),
    ),
    body: FundoVidro(
      child: ListView(
        children: [
          PainelVidro(
            child: ListTile(
              leading: const Icon(Icons.show_chart),
              title: const Text('Dashboard de gastos'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => GastosPage(store: store),
                ),
              ),
            ),
          ),
          PainelVidro(
            child: ListTile(
              leading: const Icon(Icons.receipt_long),
              title: const Text('Histórico de compras'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => HistoricoPage(store: store),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class HistoricoPage extends StatelessWidget {
  const HistoricoPage({super.key, required this.store});
  final ListasStore store;

  @override
  Widget build(BuildContext context) {
    final compras = store.comprasFinalizadas();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico de compras'),
        flexibleSpace: const CabecalhoVidro(),
      ),
      body: FundoVidro(
        child: compras.isEmpty
            ? const Center(child: Text('Nenhuma compra finalizada.'))
            : ListView.builder(
                itemCount: compras.length,
                itemBuilder: (context, index) {
                  final compra = compras[index];
                  return PainelVidro(
                    child: ListTile(
                      title: Text(compra.loja),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(dataHistorica(compra.confirmadoEm)),
                          _Valor('Valor pago', compra.pago),
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        final corredores = store.corredoresHistoricos(
                          compra.id,
                        );
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => _Registro(
                              compra: compra,
                              corredores: corredores,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _Registro extends StatelessWidget {
  const _Registro({required this.compra, required this.corredores});
  final RegistroDeCompra compra;
  final List<CorredorHistorico> corredores;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(compra.loja),
      flexibleSpace: const CabecalhoVidro(),
    ),
    body: FundoVidro(
      child: ListView(
        children: [
          PainelVidro(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dataHistorica(compra.confirmadoEm)),
                  _Valor('Valor pago', compra.pago),
                  _Valor('Soma dos itens', compra.soma),
                ],
              ),
            ),
          ),
          for (final corredor in corredores)
            PainelVidro(
              child: ExpansionTile(
                key: PageStorageKey(corredor.etapa.id),
                title: Text(corredor.etapa.nome),
                subtitle: _Valor(
                  corredor.parcial ? 'Subtotal parcial' : 'Subtotal',
                  corredor.subtotal,
                ),
                children: [
                  if (corredor.itens.isEmpty)
                    const ListTile(
                      title: Text('Nenhum produto comprado neste corredor.'),
                    ),
                  for (final item in corredor.itens) LinhaHistorica(item),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

class _Valor extends StatelessWidget {
  const _Valor(this.rotulo, this.valor);
  final String rotulo;
  final BigInt valor;
  @override
  Widget build(BuildContext context) => Text(
    '$rotulo · ${moeda(valor)}',
    semanticsLabel: '$rotulo, ${moedaFalada(valor)}',
  );
}

class LinhaHistorica extends StatelessWidget {
  const LinhaHistorica(this.item, {super.key});
  final ItemDeCaixa item;
  @override
  Widget build(BuildContext context) {
    final l = item.linha;
    final rotulo = switch (l.modo) {
      ModoPreco.total => 'Preço total informado',
      ModoPreco.unitario => 'Preço por ${l.unidade}',
      ModoPreco.porReferencia => 'Preço por ${unidadeReferencia(l.unidade)}',
    };
    return ListTile(
      title: Text(l.nome),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (l.marca.isNotEmpty) Text('Marca · ${l.marca}'),
          if (l.embalagem.isNotEmpty) Text('Embalagem · ${l.embalagem}'),
          Text(
            'Quantidade · ${exibirDecimal(l.quantidadeMilesimos, 3)} ${l.unidade}',
          ),
          if (l.precoCentavos case final preco?)
            _Valor(rotulo, BigInt.from(preco))
          else
            Text('$rotulo · Não informado'),
          if (item.subtotal case final subtotal?)
            _Valor('Subtotal da variação', subtotal),
          if (l.observacao.isNotEmpty) Text('Observação · ${l.observacao}'),
        ],
      ),
    );
  }
}
