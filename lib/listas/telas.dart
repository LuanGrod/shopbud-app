import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../aparencia/configuracoes.dart';
import '../compra/compra_page.dart';
import '../consultas/historico_page.dart';
import '../consultas/catalogo_page.dart';
import '../aparencia/tema.dart';
import '../aparencia/capa.dart';
import 'listas_store.dart';
import 'nome_dialog.dart';
import 'produtos_page.dart';
import 'transferir_modelo.dart';

class ListasPage extends StatelessWidget {
  const ListasPage({super.key, required this.store});
  final ListasStore store;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      flexibleSpace: const CabecalhoVidro(),
      title: const Text(
        'Shopbud',
        style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -1),
      ),
      actions: [
        IconButton(
          tooltip: 'Produtos',
          icon: const Icon(Icons.inventory_2_outlined),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => CatalogoPage(store: store)),
          ),
        ),
        IconButton(
          tooltip: 'Consultas',
          icon: const Icon(Icons.insights_outlined),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => ConsultasPage(store: store),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Configurações',
          icon: const Icon(Icons.tune_rounded),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => Configuracoes(store: store),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Importar modelo',
          icon: const Icon(Icons.file_open_outlined),
          onPressed: () => importarArquivo(context, store),
        ),
      ],
    ),
    body: ListenableBuilder(
      listenable: store,
      builder: (_, _) {
        final listas = store.listas();
        final ativa = store.compraAtiva();
        return FundoVidro(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: listas.length + (ativa == null ? 1 : 2),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Capa(
                  titulo: 'Minhas listas',
                  detalhe: listas.isEmpty
                      ? 'Crie sua primeira lista de compras.'
                      : (listas.length == 1
                            ? '1 loja no seu percurso'
                            : '${listas.length} lojas no seu percurso'),
                );
              }
              if (ativa != null && index == 1) {
                return ResumoAtiva(store: store, ativa: ativa);
              }
              final lista = listas[index - (ativa == null ? 1 : 2)];
              return PainelVidro(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.secondary
                        .withValues(alpha: .13),
                    foregroundColor: Theme.of(context).colorScheme.secondary,
                    child: const Icon(Icons.store_outlined),
                  ),
                  title: Text(lista.nome),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          PercursoPage(store: store, listaId: lista.id),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => showDialog<void>(
        context: context,
        builder: (_) => NomeDialog(
          titulo: 'Criar lista',
          campo: 'Loja ou filial',
          salvar: store.criarLista,
        ),
      ),
      icon: const Icon(Icons.add),
      label: const Text('Nova lista'),
    ),
  );
}

class PercursoPage extends StatelessWidget {
  const PercursoPage({super.key, required this.store, required this.listaId});
  final ListasStore store;
  final int listaId;

  Future<void> _duplicar(BuildContext context) async {
    int? copia;
    await showDialog<void>(
      context: context,
      builder: (_) => NomeDialog(
        titulo: 'Duplicar lista',
        campo: 'Nome da nova loja ou filial',
        salvar: (nome) => copia = store.duplicarLista(listaId, nome),
      ),
    );
    final id = copia;
    if (!context.mounted) return;
    if (id == null && store.listaPorId(listaId) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A lista de origem foi excluída.')),
      );
      Navigator.pop(context);
    } else if (id != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (_) => PercursoPage(store: store, listaId: id),
        ),
      );
    }
  }

  Future<void> _excluir(BuildContext context, String nome) async {
    final apagar = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Excluir lista?'),
        content: Text('Excluir a lista de $nome e seus corredores?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (apagar != true || !context.mounted) return;
    try {
      store.excluirLista(listaId);
      Navigator.pop(context);
    } on SqliteException {
      _falha(context);
    }
  }

  void _falha(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Falha ao salvar. Tente novamente.')),
    );
  }

  void _mover(BuildContext context, int de, int para) {
    try {
      store.moverCorredor(listaId, de, para);
    } on SqliteException {
      _falha(context);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (_, _) {
      final lista = store.listaPorId(listaId);
      if (lista == null) return const SizedBox.shrink();
      final corredores = store.corredores(listaId);
      return Scaffold(
        appBar: AppBar(
          flexibleSpace: const CabecalhoVidro(),
          title: Text(lista.nome),
          actions: [
            IconButton(
              tooltip: 'Iniciar compra',
              icon: const Icon(Icons.shopping_cart_checkout),
              onPressed: () => iniciarPelaLista(context, store, listaId),
            ),
            PopupMenuButton<String>(
              tooltip: 'Opções da lista',
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'renomear', child: Text('Renomear lista')),
                PopupMenuItem(value: 'duplicar', child: Text('Duplicar lista')),
                PopupMenuItem(
                  value: 'exportar',
                  child: Text('Exportar modelo'),
                ),
                PopupMenuItem(value: 'excluir', child: Text('Excluir lista')),
              ],
              onSelected: (acao) {
                if (acao == 'exportar') {
                  exportarArquivo(context, store, listaId);
                } else if (acao == 'excluir') {
                  _excluir(context, lista.nome);
                } else if (acao == 'duplicar') {
                  _duplicar(context);
                } else {
                  showDialog<void>(
                    context: context,
                    builder: (_) => NomeDialog(
                      titulo: 'Renomear lista',
                      campo: 'Loja ou filial',
                      inicial: lista.nome,
                      salvar: (nome) => store.renomearLista(listaId, nome),
                    ),
                  );
                }
              },
            ),
          ],
        ),
        body: FundoVidro(
          child: SizedBox.expand(
            child: corredores.isEmpty
                ? const Center(child: Text('Nenhum corredor nesta lista.'))
                : ReorderableListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: corredores.length,
                    onReorderItem: (de, para) => _mover(context, de, para),
                    itemBuilder: (context, index) {
                      final corredor = corredores[index];
                      return PainelVidro(
                        key: ValueKey(corredor.id),
                        child: ListTile(
                          title: Text(corredor.nome),
                          leading: Semantics(
                            label:
                                'Posição ${index + 1} de ${corredores.length}',
                            excludeSemantics: true,
                            child: Text('${index + 1}'),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Subir ${corredor.nome}',
                                onPressed: index == 0
                                    ? null
                                    : () => _mover(context, index, index - 1),
                                icon: const Icon(Icons.arrow_upward),
                              ),
                              IconButton(
                                tooltip: 'Descer ${corredor.nome}',
                                onPressed: index + 1 == corredores.length
                                    ? null
                                    : () => _mover(context, index, index + 1),
                                icon: const Icon(Icons.arrow_downward),
                              ),
                            ],
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => ProdutosPage(
                                store: store,
                                lista: lista,
                                corredor: corredor,
                                posicao: index + 1,
                                totalCorredores: corredores.length,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => NomeDialog(
              titulo: 'Adicionar corredor',
              campo: 'Nome do corredor',
              permiteDitado: true,
              salvar: (nome) => store.adicionarCorredor(listaId, nome),
            ),
          ),
          icon: const Icon(Icons.add),
          label: const Text('Novo corredor'),
        ),
      );
    },
  );
}
