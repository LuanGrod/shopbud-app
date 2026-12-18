import 'package:material_ui/material_ui.dart';

import '../aparencia/tema.dart';
import '../compra/precos.dart';
import '../listas/listas_store.dart';
import '../listas/nome_dialog.dart';
import 'historico_page.dart';
import 'referencias.dart';
import 'rotulo_preco.dart';

class CatalogoPage extends StatefulWidget {
  const CatalogoPage({super.key, required this.store});
  final ListasStore store;
  @override
  State<CatalogoPage> createState() => _CatalogoPageState();
}

class _CatalogoPageState extends State<CatalogoPage> {
  String busca = '';
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Produtos'),
      flexibleSpace: const CabecalhoVidro(),
    ),
    body: FundoVidro(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Buscar produto',
                hintText: 'Nome, marca, observação ou loja',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (valor) => setState(() => busca = valor),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: widget.store,
              builder: (context, _) {
                final encontrados = widget.store.buscarProdutos(busca);
                if (encontrados.isEmpty) {
                  return Center(
                    child: Text(
                      busca.isEmpty
                          ? 'Nenhum produto cadastrado.'
                          : 'Nenhum produto encontrado.',
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: encontrados.length,
                  itemBuilder: (context, index) {
                    final p = encontrados[index];
                    return PainelVidro(
                      key: ValueKey(p.id),
                      child: ListTile(
                        title: Text(p.nome),
                        subtitle: p.homonimo ? Text('Cadastro ${p.id}') : null,
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => DetalheProdutoPage(
                              store: widget.store,
                              produto: p.id,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class DetalheProdutoPage extends StatelessWidget {
  const DetalheProdutoPage({
    super.key,
    required this.store,
    required this.produto,
  });
  final ListasStore store;
  final int produto;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final atual = store.produtoPorId(produto);
      final compras = store.comprasDoProduto(produto);
      final referencias = referenciasPorApresentacao(compras).entries.toList();
      return Scaffold(
        appBar: AppBar(
          flexibleSpace: const CabecalhoVidro(),
          title: Text(atual?.nome ?? 'Produto'),
          actions: [
            if (atual != null)
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Corrigir nome',
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => NomeDialog(
                    titulo: 'Corrigir nome do produto',
                    campo: 'Nome do catálogo',
                    inicial: atual.nome,
                    salvar: (nome) => store.corrigirNomeProduto(produto, nome),
                  ),
                ),
              ),
          ],
        ),
        body: FundoVidro(
          child: ListView.builder(
            itemCount: compras.length + 1 + referencias.length,
            itemBuilder: (context, i) {
              if (i == 0) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(switch (compras.length) {
                    0 => 'Este produto ainda não foi comprado.',
                    1 => '1 compra',
                    final n => '$n compras',
                  }, style: Theme.of(context).textTheme.titleMedium),
                );
              }
              if (i <= referencias.length) {
                final entrada = referencias[i - 1];
                final a = entrada.key;
                return PainelVidro(
                  child: ListTile(
                    title: Text(
                      [
                        if (a.marca.isNotEmpty) entrada.value.ultimo.marca,
                        if (a.embalagem.isNotEmpty) a.embalagem,
                        a.unidade,
                      ].join(' · '),
                    ),
                    subtitle: Text(
                      [
                        rotuloHistorico(
                          'Menor preço',
                          entrada.value.menor,
                          unidadeReferencia(a.unidade),
                        ),
                        rotuloHistorico(
                          'Último preço',
                          entrada.value.ultimo,
                          unidadeReferencia(a.unidade),
                        ),
                      ].join('\n'),
                    ),
                  ),
                );
              }
              final c = compras[i - referencias.length - 1];
              return PainelVidro(
                child: Column(
                  children: [
                    ListTile(
                      title: Text(c.loja),
                      subtitle: Text(
                        [
                          dataHistorica(c.data),
                          'Valor pago na compra · ${moeda(c.pago)}',
                          if (c.itens.any((i) => i.subtotal == null))
                            'Subtotal parcial do produto · ${moeda(c.itens.fold(BigInt.zero, (s, i) => s + (i.subtotal ?? BigInt.zero)))}',
                        ].join('\n'),
                      ),
                    ),
                    for (final item in c.itens) LinhaHistorica(item),
                  ],
                ),
              );
            },
          ),
        ),
      );
    },
  );
}
