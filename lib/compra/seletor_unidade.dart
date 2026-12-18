import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../aparencia/tema.dart';
import '../listas/listas_store.dart';

class SeletorUnidade extends StatelessWidget {
  const SeletorUnidade({
    super.key,
    required this.store,
    required this.sigla,
    required this.aoEscolher,
  });

  final ListasStore store;
  final String sigla;
  final ValueChanged<String> aoEscolher;

  @override
  Widget build(BuildContext context) => PainelVidro(
    child: ListTile(
      title: const Text('Unidade'),
      subtitle: Text(sigla),
      trailing: const Icon(Icons.arrow_drop_down),
      onTap: () async {
        final List<Unidade> unidades;
        try {
          unidades = store.unidades();
        } on SqliteException {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Falha ao ler as unidades. Tente novamente.'),
            ),
          );
          return;
        }
        final selecionada = await showDialog<Unidade>(
          context: context,
          builder: (dialog) => SimpleDialog(
            title: const Text('Escolher unidade'),
            children: [
              SimpleDialogOption(
                onPressed: () async {
                  final nova = await showDialog<Unidade>(
                    context: dialog,
                    builder: (_) => _CadastrarUnidade(store: store),
                  );
                  if (nova != null && dialog.mounted) {
                    Navigator.pop(dialog, nova);
                  }
                },
                child: const Text('Cadastrar unidade'),
              ),
              for (final u in unidades)
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(dialog, u),
                  child: Text('${u.nome} · ${u.sigla}'),
                ),
            ],
          ),
        );
        if (selecionada != null && context.mounted) {
          aoEscolher(selecionada.sigla);
        }
      },
    ),
  );
}

class _CadastrarUnidade extends StatefulWidget {
  const _CadastrarUnidade({required this.store});
  final ListasStore store;
  @override
  State<_CadastrarUnidade> createState() => _CadastrarUnidadeState();
}

class _CadastrarUnidadeState extends State<_CadastrarUnidade> {
  String nome = '', sigla = '';
  String? erro;

  void salvar() {
    try {
      final nova = widget.store.cadastrarUnidade(nome, sigla);
      Navigator.pop(context, nova);
    } on CondicaoDaCompra catch (e) {
      setState(() => erro = e.mensagem);
    } on SqliteException {
      setState(() => erro = 'Falha ao salvar. Tente novamente.');
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Cadastrar unidade'),
    scrollable: true,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nome da unidade'),
          onChanged: (v) => nome = v,
        ),
        TextField(
          decoration: const InputDecoration(labelText: 'Sigla'),
          onChanged: (v) => sigla = v,
          onSubmitted: (_) => salvar(),
        ),
        if (erro != null)
          Semantics(
            liveRegion: true,
            child: Text(
              erro!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: salvar, child: const Text('Cadastrar')),
    ],
  );
}
