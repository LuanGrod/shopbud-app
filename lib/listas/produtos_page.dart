import '../ditado/ditar_nome.dart';

import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../aparencia/tema.dart';
import 'listas_store.dart';

enum _AcaoProduto { mover, remover }

Set<String> _nomesRepetidos(List<Produto> produtos) {
  final encontrados = <String>{};
  return {
    for (final produto in produtos)
      if (!encontrados.add(produto.nome)) produto.nome,
  };
}

class ProdutosPage extends StatelessWidget {
  const ProdutosPage({
    super.key,
    required this.store,
    required this.lista,
    required this.corredor,
    required this.posicao,
    required this.totalCorredores,
  });
  final ListasStore store;
  final Lista lista;
  final Corredor corredor;
  final int posicao, totalCorredores;

  Future<void> _mover(
    BuildContext context,
    Produto produto,
    String rotulo,
  ) async {
    final destinos = store.destinosDoVinculo(corredor.id, produto.id);
    final destino = await showDialog<Corredor>(
      context: context,
      builder: (dialog) => SimpleDialog(
        title: Text('Mover $rotulo'),
        children: [
          if (destinos.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Nenhum outro corredor disponível para este produto.',
              ),
            ),
          for (final outro in destinos)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialog, outro),
              child: Text(outro.nome),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
    if (destino != null) {
      store.moverVinculo(corredor.id, destino.id, produto.id);
    }
  }

  Future<void> _editar(
    BuildContext context,
    Produto produto,
    _AcaoProduto acao,
    String rotulo,
  ) async {
    final mensagens = ScaffoldMessenger.of(context);
    try {
      switch (acao) {
        case _AcaoProduto.mover:
          await _mover(context, produto, rotulo);
        case _AcaoProduto.remover:
          store.removerVinculo(corredor.id, produto.id);
      }
    } on StateError {
      mensagens.showSnackBar(
        const SnackBar(
          content: Text(
            'O vínculo mudou. Confira o corredor e tente novamente.',
          ),
        ),
      );
    } on SqliteException {
      mensagens.showSnackBar(
        const SnackBar(content: Text('Falha ao salvar. Tente novamente.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      flexibleSpace: const CabecalhoVidro(),
      title: Text(
        corredor.nome,
        semanticsLabel:
            '${corredor.nome}, ${lista.nome}, posição $posicao de $totalCorredores',
      ),
    ),
    body: FundoVidro(
      child: SizedBox.expand(
        child: ListenableBuilder(
          listenable: store,
          builder: (_, _) {
            final produtos = store.produtosDoCorredor(corredor.id);
            if (produtos.isEmpty) {
              return const Center(
                child: Text('Nenhum produto neste corredor.'),
              );
            }
            final repetidos = _nomesRepetidos(produtos);
            return ListView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: produtos.length,
              itemBuilder: (_, index) {
                final produto = produtos[index];
                final cadastro = repetidos.contains(produto.nome)
                    ? 'Cadastro ${produto.id}'
                    : null;
                final rotulo = cadastro == null
                    ? produto.nome
                    : '${produto.nome}, $cadastro';
                return PainelVidro(
                  child: ListTile(
                    title: Text(produto.nome),
                    subtitle: cadastro == null ? null : Text(cadastro),
                    trailing: PopupMenuButton<_AcaoProduto>(
                      tooltip: 'Opções de $rotulo',
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: _AcaoProduto.mover,
                          child: Text('Mover para outro corredor'),
                        ),
                        PopupMenuItem(
                          value: _AcaoProduto.remover,
                          child: Text('Remover deste corredor'),
                        ),
                      ],
                      onSelected: (acao) =>
                          _editar(context, produto, acao, rotulo),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => showDialog<void>(
        context: context,
        builder: (_) => _AdicionarProduto(store: store, corredor: corredor.id),
      ),
      icon: const Icon(Icons.add),
      label: const Text('Adicionar produto'),
    ),
  );
}

class _AdicionarProduto extends StatefulWidget {
  const _AdicionarProduto({required this.store, required this.corredor});
  final ListasStore store;
  final int corredor;
  @override
  State<_AdicionarProduto> createState() => _AdicionarProdutoState();
}

class _AdicionarProdutoState extends State<_AdicionarProduto> {
  late final vinculados = widget.store
      .produtosDoCorredor(widget.corredor)
      .map((p) => p.id)
      .toSet();
  final texto = TextEditingController();
  String get nome => texto.text;
  @override
  void dispose() {
    texto.dispose();
    super.dispose();
  }

  String? erro;
  void salvar([Produto? existente]) {
    try {
      if (existente == null) {
        widget.store.criarProdutoNoCorredor(widget.corredor, nome);
      } else {
        widget.store.vincularProduto(widget.corredor, existente.id);
      }
      Navigator.pop(context);
    } on SqliteException {
      setState(() => erro = 'Falha ao salvar. Tente novamente.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final sugestoes = nome.trim().isEmpty
        ? <Produto>[]
        : widget.store.correspondencias(nome);
    final repetidos = _nomesRepetidos(sugestoes);
    return AlertDialog(
      scrollable: true,
      title: const Text('Adicionar produto'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: texto,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Nome do produto',
              suffixIcon: BotaoDitarNome(
                aplicar: (valor) {
                  texto.value = TextEditingValue(
                    text: valor,
                    selection: TextSelection.collapsed(offset: valor.length),
                  );
                  setState(() => erro = null);
                },
              ),
              errorText: erro,
            ),
            onChanged: (valor) => setState(() {
              erro = null;
            }),
          ),
          if (sugestoes.isNotEmpty) ...[
            const Text('Usar um produto do catálogo'),
            for (final produto in sugestoes)
              ListTile(
                title: Text(produto.nome),
                subtitle: repetidos.contains(produto.nome)
                    ? Text('Cadastro ${produto.id}')
                    : null,
                trailing: vinculados.contains(produto.id)
                    ? const Tooltip(
                        message: 'Já neste corredor',
                        child: Icon(Icons.check),
                      )
                    : null,
                enabled: !vinculados.contains(produto.id),
                onTap: vinculados.contains(produto.id)
                    ? null
                    : () => salvar(produto),
              ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: nome.trim().isEmpty ? null : () => salvar(),
          child: Text(
            sugestoes.isEmpty ? 'Adicionar' : 'Criar produto distinto',
          ),
        ),
      ],
    );
  }
}
