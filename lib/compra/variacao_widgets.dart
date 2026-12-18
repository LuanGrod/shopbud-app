import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../aparencia/tema.dart';
import '../etiqueta/preco_etiqueta.dart';
import '../listas/listas_store.dart';
import '../consultas/referencias.dart';
import '../consultas/rotulo_preco.dart';
import 'decimal.dart';
import 'precos.dart';
import 'seletor_unidade.dart';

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
  bool focarPreco = false,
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
      focarPreco: focarPreco,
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
            subtitle: InkWell(
              onTap: () => abrirDetalhes(
                context,
                store,
                compra,
                corredor,
                linha: linha,
                focarPreco: true,
              ),
              child: Text(
                [
                  if (linha.marca.isNotEmpty) linha.marca,
                  if (linha.embalagem.isNotEmpty) linha.embalagem,
                  if (linha.quantidadeMilesimos == 0) 'Pendente',
                  if (linha.precoCentavos == null)
                    linha.zeroAConfirmar
                        ? 'Não informado · confirme o preço zero'
                        : 'Não informado'
                  else
                    switch (linha.modo) {
                      ModoPreco.total =>
                        '${moeda(BigInt.from(linha.precoCentavos!))} pela linha',
                      ModoPreco.unitario =>
                        '${moeda(BigInt.from(linha.precoCentavos!))}/${linha.unidade}',
                      ModoPreco.porReferencia =>
                        '${moeda(BigInt.from(linha.precoCentavos!))}/${unidadeReferencia(linha.unidade)}',
                    },
                ].join(' · '),
              ),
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
    this.focarPreco = false,
  });
  final ListasStore store;
  final int compra, corredor;
  final LinhaCompra? linha;
  final Produto? produto;
  final bool focarPreco;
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
      preco = widget.linha?.zeroAConfirmar == true
          ? '0,00'
          : widget.linha?.precoCentavos == null
          ? ''
          : exibirDecimal(widget.linha!.precoCentavos!, 2, fixo: true);
  Produto? escolhido;
  bool distinto = false;
  String? erro;
  bool get novo => widget.linha == null && widget.produto == null;

  late ModoPreco modo = widget.linha?.modo ?? ModoPreco.unitario;

  Future<void> salvar() async {
    if (!form.currentState!.validate()) return;
    final valor = lerDecimalEscalado(preco, 2);
    if (valor == 0) {
      final confirmou = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Confirmar item gratuito?'),
          content: const Text(
            'O preço de R\$ 0,00 será considerado informado.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Voltar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirmar gratuidade'),
            ),
          ],
        ),
      );
      if (confirmou != true || !mounted) return;
    }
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
        modo: modo,
        zeroConfirmado: valor == 0,
      ),
    );
    if (falha != null) {
      setState(() => erro = falha);
      return;
    }
    Navigator.pop(context);
  }

  int? produtoConsultado;
  Map<Apresentacao, Referencias> referencias = {};
  bool falhouReferencia = false;
  String get referenciaDoCampo {
    final id = widget.linha?.produtoId ?? widget.produto?.id ?? escolhido?.id;
    if (id != produtoConsultado) {
      try {
        referencias = id == null
            ? {}
            : referenciasPorApresentacao(widget.store.comprasDoProduto(id));
        falhouReferencia = false;
      } on SqliteException {
        referencias = {};
        falhouReferencia = true;
      }
      produtoConsultado = id;
    }
    final chave = apresentacao(marca, embalagem, unidade);
    final registro = referencias[chave]?.menor;
    final quantidade = lerDecimalEscalado(qtd, 3) ?? 0;
    final centavos = lerDecimalEscalado(preco, 2);
    final base = unidadeReferencia(unidade);
    final atual = precoReferenciaExato(
      quantidadeMilesimos: quantidade,
      precoCentavos: centavos,
      unidade: unidade,
      modo: modo,
    );
    final subtotal = subtotalLinha(
      quantidadeMilesimos: quantidade,
      precoCentavos: centavos,
      unidade: unidade,
      modo: modo,
    );
    return [
      if (registro != null)
        rotuloHistorico('Menor preço', registro, base)
      else if (falhouReferencia)
        'Referência de preço indisponível'
      else
        'Ainda sem histórico de preço',
      if (registro != null && atual != null)
        compararComMenor(atual, registro.preco, base),
      if (quantidade > 0 && subtotal != null) 'Subtotal · ${moeda(subtotal)}',
    ].join('\n');
  }

  late final campoPreco = TextEditingController(text: preco);
  late final focoPreco = FocusNode()..addListener(_atualizarFoco);
  void _atualizarFoco() => setState(() {});
  @override
  void dispose() {
    focoPreco.removeListener(_atualizarFoco);
    campoPreco.dispose();
    focoPreco.dispose();
    super.dispose();
  }

  List<Produto> sugestoes = [];
  String? falhaNaConsulta;

  void consultarNome() {
    sugestoes = [];
    falhaNaConsulta = _gravar(() {
      if (novo && nome.trim().isNotEmpty) {
        sugestoes = widget.store.correspondencias(nome);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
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
                          validator: (v) => (v ?? '').trim().isEmpty
                              ? 'Informe o produto.'
                              : null,
                          onChanged: (v) => setState(() {
                            nome = v;
                            consultarNome();
                            escolhido = null;
                            distinto = false;
                            erro = null;
                          }),
                        ),
                      if (falhaNaConsulta != null)
                        TextButton(
                          onPressed: () => setState(consultarNome),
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
                        decoration: const InputDecoration(
                          labelText: 'Quantidade',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (v) => setState(() => qtd = v),
                        validator: (v) => lerDecimalEscalado(v ?? '', 3) == null
                            ? 'Informe uma quantidade com até três casas decimais.'
                            : null,
                      ),
                      SeletorUnidade(
                        store: widget.store,
                        sigla: unidade,
                        aoEscolher: (v) => setState(() {
                          unidade = v;
                          if (modo == ModoPreco.porReferencia &&
                              unidadeReferencia(v) == v) {
                            modo = ModoPreco.unitario;
                          }
                        }),
                      ),
                      TextFormField(
                        initialValue: marca,
                        decoration: const InputDecoration(labelText: 'Marca'),
                        onChanged: (v) => setState(() => marca = v),
                      ),
                      TextFormField(
                        initialValue: embalagem,
                        decoration: const InputDecoration(
                          labelText: 'Embalagem',
                        ),
                        onChanged: (v) => setState(() => embalagem = v),
                      ),
                      Wrap(
                        spacing: 6,
                        children: [
                          for (final opcao in ModoPreco.values)
                            if (opcao != ModoPreco.porReferencia ||
                                unidadeReferencia(unidade) != unidade)
                              ChoiceChip(
                                label: Text(switch (opcao) {
                                  ModoPreco.unitario => 'Por $unidade',
                                  ModoPreco.porReferencia =>
                                    'Por ${unidadeReferencia(unidade)}',
                                  ModoPreco.total => 'Total da linha',
                                }),
                                selected: modo == opcao,
                                onSelected: (_) => setState(() => modo = opcao),
                              ),
                        ],
                      ),
                      TextFormField(
                        controller: campoPreco,
                        autofocus: widget.focarPreco,
                        focusNode: focoPreco,
                        decoration: InputDecoration(
                          helperText: focoPreco.hasFocus
                              ? null
                              : referenciaDoCampo,
                          helperMaxLines: 8,
                          suffixIcon: BotaoEtiqueta(
                            unidadeDoPreco: switch (modo) {
                              ModoPreco.total => null,
                              ModoPreco.unitario => unidade,
                              ModoPreco.porReferencia => unidadeReferencia(
                                unidade,
                              ),
                            },
                            aplicar: (valor) {
                              campoPreco.text = valor;
                              setState(() => preco = valor);
                            },
                          ),
                          labelText: modo == ModoPreco.total
                              ? 'Preço total (R\$)'
                              : 'Preço unitário (R\$)',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (v) => setState(() => preco = v),
                        validator: (v) =>
                            (v ?? '').trim().isNotEmpty &&
                                lerDecimalEscalado(v!, 2) == null
                            ? 'Informe um preço com até duas casas decimais.'
                            : null,
                      ),
                      if (equivalenteCentavos(
                            quantidadeMilesimos:
                                lerDecimalEscalado(qtd, 3) ?? 0,
                            precoCentavos: lerDecimalEscalado(preco, 2),
                            unidade: unidade,
                            modo: modo,
                          )
                          case final equivalente?)
                        Text(
                          'Equivalente a ${moeda(equivalente)}/${unidadeReferencia(unidade)}',
                        ),
                      TextFormField(
                        initialValue: observacao,
                        decoration: const InputDecoration(
                          labelText: 'Observação',
                        ),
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
                          child: const Text(
                            'Adicionar outra marca ou embalagem',
                          ),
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
          ),
          if (focoPreco.hasFocus)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight:
                    (MediaQuery.sizeOf(context).height -
                        MediaQuery.viewInsetsOf(context).bottom) *
                    .35,
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text(referenciaDoCampo),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
