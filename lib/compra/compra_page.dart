import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../aparencia/tema.dart';
import '../caixa/revisao_page.dart';
import '../listas/listas_store.dart';
import 'variacao_widgets.dart';
import 'rodape_precos.dart';

void _executar(BuildContext context, VoidCallback acao) {
  String erro;
  try {
    acao();
    return;
  } on CondicaoDaCompra catch (e) {
    erro = e.mensagem;
  } on SqliteException {
    erro = 'Falha ao salvar a compra. Tente novamente.';
  }
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro)));
}

void _abrir(BuildContext context, ListasStore store, int id) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => CompraPage(store: store, compra: id),
    ),
  );
}

Future<bool> _confirmarDescarte(
  BuildContext context,
  CompraAtiva ativa,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Descartar compra?'),
        content: Text(
          'A compra em andamento em ${ativa.loja} será descartada. Sua lista será preservada.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Descartar'),
          ),
        ],
      ),
    ) ??
    false;

Future<void> iniciarPelaLista(
  BuildContext context,
  ListasStore store,
  int lista,
) async {
  final CompraAtiva? ativa;
  try {
    ativa = store.compraAtiva();
  } on SqliteException {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Falha ao ler a compra. Tente novamente.')),
    );
    return;
  }
  if (ativa case final existente?) {
    final trocar = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Compra em andamento'),
        content: Text(existente.loja),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Descartar e iniciar outra'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Retomar'),
          ),
        ],
      ),
    );
    if (trocar == null || !context.mounted) return;
    if (!trocar) {
      _abrir(context, store, ativa.id);
      return;
    }
    if (!await _confirmarDescarte(context, ativa) || !context.mounted) return;
  }
  _executar(
    context,
    () => _abrir(
      context,
      store,
      store.iniciarCompra(lista, substituir: ativa?.id),
    ),
  );
}

class ResumoAtiva extends StatelessWidget {
  const ResumoAtiva({super.key, required this.store, required this.ativa});
  final ListasStore store;
  final CompraAtiva ativa;
  @override
  Widget build(BuildContext context) => PainelVidro(
    child: ListTile(
      title: const Text('Retomar compra'),
      subtitle: Text(ativa.loja),
      leading: const Icon(Icons.shopping_cart_outlined),
      onTap: () => _abrir(context, store, ativa.id),
      trailing: IconButton(
        tooltip: 'Descartar compra',
        icon: const Icon(Icons.close),
        onPressed: () async {
          if (await _confirmarDescarte(context, ativa) && context.mounted) {
            _executar(context, () => store.descartarCompra(ativa.id));
          }
        },
      ),
    ),
  );
}

class CompraPage extends StatelessWidget {
  const CompraPage({super.key, required this.store, required this.compra});
  final ListasStore store;
  final int compra;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (_, _) {
      final dados = store.lerCompraAtual(compra);
      if (dados == null) {
        return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('Esta compra foi encerrada.')),
        );
      }
      final ativa = dados.ativa,
          percurso = dados.percurso,
          index = dados.index,
          linhas = dados.linhas;
      final etapa = percurso[index];
      void visitar(int id) =>
          _executar(context, () => store.visitarCorredor(compra, id));
      return Scaffold(
        appBar: AppBar(
          flexibleSpace: const CabecalhoVidro(),
          title: Text(ativa.loja),
          actions: [
            IconButton(
              tooltip: 'Revisar no caixa',
              icon: const Icon(Icons.receipt_long_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => RevisaoPage(store: store, compra: compra),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: RodapePrecos(
          subtotal: dados.subtotal,
          total: dados.total,
          ausentes: dados.ausentes,
          aoCorrigir: (pendente) => _executar(context, () {
            store.visitarCorredor(compra, pendente.etapa.id);
            abrirDetalhes(
              context,
              store,
              compra,
              pendente.etapa.id,
              linha: pendente.linha,
            );
          }),
        ),
        body: FundoVidro(
          child: Column(
            children: [
              PainelVidro(
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Corredor anterior',
                      onPressed: index == 0
                          ? null
                          : () => visitar(percurso[index - 1].id),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: DropdownButton<int>(
                        value: etapa.id,
                        isExpanded: true,
                        items: [
                          for (final (i, e) in percurso.indexed)
                            DropdownMenuItem(
                              value: e.id,
                              child: Text(
                                '${i + 1}. ${e.nome}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (id) {
                          if (id != null) visitar(id);
                        },
                      ),
                    ),
                    IconButton(
                      tooltip: 'Próximo corredor',
                      onPressed: index + 1 == percurso.length
                          ? null
                          : () => visitar(percurso[index + 1].id),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: linhas.length + 1,
                  itemBuilder: (_, i) {
                    if (i == linhas.length) {
                      return Column(
                        children: [
                          if (linhas.isEmpty) const Text('Corredor vazio.'),
                          TextButton.icon(
                            onPressed: () =>
                                abrirDetalhes(context, store, compra, etapa.id),
                            icon: const Icon(Icons.add),
                            label: const Text('Adicionar produto'),
                          ),
                        ],
                      );
                    }
                    return VariacaoTile(
                      key: ValueKey(linhas[i].id),
                      store: store,
                      compra: compra,
                      corredor: etapa.id,
                      linha: linhas[i],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
