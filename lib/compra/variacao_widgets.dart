import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../aparencia/tema.dart';
import '../listas/listas_store.dart';
import 'decimal.dart';

String? _gravar(void Function() acao) {
  try {
    acao();
    return null;
  } on CondicaoDaCompra catch (e) {
    return e.mensagem;
  } on SqliteException {
    return 'Falha ao salvar. Confira os valores e tente novamente.';
  }
}

Future<void> abrirDetalhes(
  BuildContext context,
  ListasStore store,
  int compra,
  int corredor, {
  LinhaCompra? linha,
}) async {
  final outra = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _Detalhes(
      store: store,
      compra: compra,
      corredor: corredor,
      linha: linha,
    ),
  );
  if (outra == true && context.mounted && linha != null) {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _Detalhes(
        store: store,
        compra: compra,
        corredor: corredor,
        produto: (id: linha.produtoId, nome: linha.nome),
      ),
    );
  }
}

class VariacaoTile extends StatelessWidget {
  const VariacaoTile({
    super.key,
    required this.store,
    required this.compra,
    required this.corredor,
    required this.linha,
  });
  final ListasStore store;
  final int compra, corredor;
  final LinhaCompra linha;

  void _ajustar(BuildContext context, bool aumentar) {
    final erro = _gravar(
      () => store.ajustarUmaUnidade(
        compra,
        corredor,
        linha.id,
        aumentar: aumentar,
      ),
    );
    if (erro != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro)));
    }
  }

  Future<void> _quantidade(BuildContext context) async {
    final form = GlobalKey<FormState>();
    var texto = exibirDecimal(linha.quantidadeMilesimos, 3);
    String? erro;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, atualizar) => AlertDialog(
          scrollable: true,
          title: Text('Quantidade de ${linha.nome}'),
          content: Form(
            key: form,
            child: TextFormField(
              initialValue: texto,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Quantidade',
                errorText: erro,
              ),
              onChanged: (v) => texto = v,
              validator: (v) => lerDecimalEscalado(v ?? '', 3) == null
                  ? 'Use um número positivo ou zero, com até três casas.'
                  : null,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (!form.currentState!.validate()) return;
                final falha = _gravar(
                  () => store.definirQuantidade(
                    compra,
                    corredor,
                    linha.id,
                    lerDecimalEscalado(texto, 3)!,
                  ),
                );
                if (falha != null) {
                  atualizar(() => erro = falha);
                  return;
                }
                Navigator.pop(ctx);
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titulo = [
      linha.nome,
      if (linha.marca.isNotEmpty) linha.marca,
      if (linha.embalagem.isNotEmpty) linha.embalagem,
    ].join(' · ');
    void detalhes() =>
        abrirDetalhes(context, store, compra, corredor, linha: linha);
    final qtd = exibirDecimal(linha.quantidadeMilesimos, 3);
    return PainelVidro(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            title: Text(linha.nome),
            subtitle: Text(
              [
                if (linha.marca.isNotEmpty) linha.marca,
                if (linha.embalagem.isNotEmpty) linha.embalagem,
                if (linha.quantidadeMilesimos == 0) 'Pendente',
                if (linha.precoCentavos == null)
                  'Não informado'
                else
                  'R\$ ${exibirDecimal(linha.precoCentavos!, 2, fixo: true)}',
              ].join(' · '),
            ),
            onTap: detalhes,
            trailing: IconButton(
              tooltip: 'Detalhes de $titulo',
              onPressed: detalhes,
              icon: const Icon(Icons.more_horiz),
            ),
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconButton(
                tooltip: 'Diminuir $titulo',
                onPressed: linha.quantidadeMilesimos == 0
                    ? null
                    : () => _ajustar(context, false),
                icon: const Icon(Icons.remove),
              ),
              TextButton(
                onPressed: () => _quantidade(context),
                child: Text(
                  '$qtd ${linha.unidade}',
                  semanticsLabel:
                      'Editar quantidade de $titulo, $qtd ${linha.unidade}',
                ),
              ),
              IconButton(
                tooltip: 'Aumentar $titulo',
                onPressed: () => _ajustar(context, true),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Detalhes extends StatefulWidget {
  const _Detalhes({
    required this.store,
    required this.compra,
    required this.corredor,
    this.linha,
    this.produto,
  });
  final ListasStore store;
  final int compra, corredor;
  final LinhaCompra? linha;
  final Produto? produto;
  @override
  State<_Detalhes> createState() => _DetalhesState();
}

class _DetalhesState extends State<_Detalhes> {
  final form = GlobalKey<FormState>();
  late String nome = widget.linha?.nome ?? widget.produto?.nome ?? '',
      marca = widget.linha?.marca ?? '',
      embalagem = widget.linha?.embalagem ?? '',
      unidade = widget.linha?.unidade ?? 'un',
      observacao = widget.linha?.observacao ?? '',
      qtd = exibirDecimal(widget.linha?.quantidadeMilesimos ?? 1000, 3),
      preco = widget.linha?.precoCentavos == null
          ? ''
          : exibirDecimal(widget.linha!.precoCentavos!, 2, fixo: true);
  Produto? escolhido;
  bool distinto = false;
  String? erro;
  bool get novo => widget.linha == null && widget.produto == null;

  void salvar() {
    if (!form.currentState!.validate()) return;
    final falha = _gravar(
      () => widget.store.salvarVariacao(
        widget.compra,
        widget.corredor,
        (
          marca: marca,
          embalagem: embalagem,
          observacao: observacao,
          unidade: unidade,
          quantidadeMilesimos: lerDecimalEscalado(qtd, 3)!,
          precoCentavos: lerDecimalEscalado(preco, 2),
        ),
        nome: escolhido?.nome ?? nome,
        produto: widget.produto?.id ?? escolhido?.id,
        linha: widget.linha?.id,
        criarDistinto: distinto,
      ),
    );
    if (falha != null) {
      setState(() => erro = falha);
      return;
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    List<Produto> sugestoes = [];
    final falhaNaConsulta = _gravar(() {
      if (novo && nome.trim().isNotEmpty) {
        sugestoes = widget.store.correspondencias(nome);
      }
    });
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          top: false,
          child: Form(
            key: form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  novo ? 'Adicionar produto' : nome,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (novo)
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Nome do produto',
                    ),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Informe o produto.' : null,
                    onChanged: (v) => setState(() {
                      nome = v;
                      escolhido = null;
                      distinto = false;
                      erro = null;
                    }),
                  ),
                if (falhaNaConsulta != null)
                  TextButton(
                    onPressed: () => setState(() {}),
                    child: const Text(
                      'Falha ao consultar o catálogo. Tentar novamente',
                    ),
                  ),
                if (sugestoes.isNotEmpty) ...[
                  for (final p in sugestoes)
                    ChoiceChip(
                      label: Text('${p.nome} · cadastro ${p.id}'),
                      selected: escolhido == p,
                      onSelected: (_) => setState(() {
                        escolhido = p;
                        distinto = false;
                        erro = null;
                      }),
                    ),
                  ChoiceChip(
                    label: const Text('Criar produto distinto'),
                    selected: distinto,
                    onSelected: (_) => setState(() {
                      escolhido = null;
                      distinto = true;
                      erro = null;
                    }),
                  ),
                ],
                TextFormField(
                  initialValue: qtd,
                  decoration: const InputDecoration(labelText: 'Quantidade'),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (v) => qtd = v,
                  validator: (v) => lerDecimalEscalado(v ?? '', 3) == null
                      ? 'Informe uma quantidade com até três casas decimais.'
                      : null,
                ),
                DropdownButtonFormField<String>(
                  initialValue: unidade,
                  decoration: const InputDecoration(labelText: 'Unidade'),
                  items: [
                    for (final u in {
                      'un',
                      'pacote',
                      'caixa',
                      'dúzia',
                      'g',
                      'kg',
                      'ml',
                      'L',
                      unidade,
                    })
                      DropdownMenuItem(value: u, child: Text(u)),
                  ],
                  onChanged: (v) {
                    if (v != null) unidade = v;
                  },
                ),
                TextFormField(
                  initialValue: marca,
                  decoration: const InputDecoration(labelText: 'Marca'),
                  onChanged: (v) => marca = v,
                ),
                TextFormField(
                  initialValue: embalagem,
                  decoration: const InputDecoration(labelText: 'Embalagem'),
                  onChanged: (v) => embalagem = v,
                ),
                TextFormField(
                  initialValue: preco,
                  decoration: const InputDecoration(
                    labelText: 'Preço unitário (R\$)',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (v) => preco = v,
                  validator: (v) =>
                      (v ?? '').trim().isNotEmpty &&
                          lerDecimalEscalado(v!, 2) == null
                      ? 'Informe um preço com até duas casas decimais.'
                      : null,
                ),
                TextFormField(
                  initialValue: observacao,
                  decoration: const InputDecoration(labelText: 'Observação'),
                  onChanged: (v) => observacao = v,
                ),
                if (erro != null)
                  Text(
                    erro!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                FilledButton(
                  onPressed: falhaNaConsulta == null ? salvar : null,
                  child: const Text('Salvar'),
                ),
                if (widget.linha != null) ...[
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Adicionar outra marca ou embalagem'),
                  ),
                  TextButton(
                    onPressed: () {
                      final falha = _gravar(
                        () => widget.store.removerVariacao(
                          widget.compra,
                          widget.corredor,
                          widget.linha!.id,
                        ),
                      );
                      if (falha == null) {
                        Navigator.pop(context);
                        return;
                      }
                      setState(() => erro = falha);
                    },
                    child: const Text('Remover esta variação'),
                  ),
                ],
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
