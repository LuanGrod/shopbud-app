import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import 'listas_store.dart';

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

  Future<void> _mover(BuildContext context, Produto produto) async {
    final destinos = store.destinosDoVinculo(corredor.id, produto.id);
    final destino = await showDialog<Corredor>(
      context: context,
      builder: (dialog) => SimpleDialog(
        title: Text('Mover ${produto.nome}'),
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
    String acao,
  ) async {
    final mensagens = ScaffoldMessenger.of(context);
    try {
      if (acao == 'mover') {
        await _mover(context, produto);
      } else {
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
      title: Text(
        corredor.nome,
        semanticsLabel:
            '${corredor.nome}, ${lista.nome}, posição $posicao de $totalCorredores',
      ),
    ),
    body: ListenableBuilder(
      listenable: store,
      builder: (_, _) {
        final produtos = store.produtosDoCorredor(corredor.id);
        if (produtos.isEmpty) {
          return const Center(child: Text('Nenhum produto neste corredor.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: produtos.length,
          itemBuilder: (_, index) {
            final produto = produtos[index];
            return ListTile(
              title: Text(produto.nome),
              trailing: PopupMenuButton<String>(
                tooltip: 'Opções de ${produto.nome}',
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'mover',
                    child: Text('Mover para outro corredor'),
                  ),
                  PopupMenuItem(
                    value: 'remover',
                    child: Text('Remover deste corredor'),
                  ),
                ],
                onSelected: (acao) => _editar(context, produto, acao),
              ),
            );
          },
        );
      },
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
  String nome = '';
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
    return AlertDialog(
      scrollable: true,
      title: const Text('Adicionar produto'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Nome do produto',
              errorText: erro,
            ),
            onChanged: (valor) => setState(() {
              nome = valor;
              erro = null;
            }),
          ),
          if (sugestoes.isNotEmpty) ...[
            const Text('Usar um produto do catálogo'),
            for (final produto in sugestoes)
              ListTile(
                title: Text(produto.nome),
                subtitle: sugestoes.length > 1
                    ? Text('Cadastro ${produto.id}')
                    : null,
                onTap: () => salvar(produto),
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
