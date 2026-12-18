import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

class NomeDialog extends StatefulWidget {
  const NomeDialog({
    super.key,
    required this.titulo,
    required this.campo,
    this.inicial = '',
    required this.salvar,
  });
  final String titulo;
  final String campo;
  final String inicial;
  final ValueChanged<String> salvar;

  @override
  State<NomeDialog> createState() => _NomeDialogState();
}

class _NomeDialogState extends State<NomeDialog> {
  late final texto = TextEditingController(text: widget.inicial);
  String? erro;

  void confirmar() {
    final nome = texto.text.trim();
    if (nome.isEmpty) {
      setState(() => erro = 'Informe um nome.');
      return;
    }
    try {
      widget.salvar(nome);
      Navigator.pop(context);
    } on SqliteException {
      setState(() => erro = 'Falha ao salvar. Tente novamente.');
    }
  }

  @override
  void dispose() {
    texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.titulo),
    content: TextField(
      autofocus: true,
      controller: texto,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(labelText: widget.campo, errorText: erro),
      onSubmitted: (_) => confirmar(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: confirmar, child: const Text('Salvar')),
    ],
  );
}
