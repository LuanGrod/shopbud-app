import 'package:material_ui/material_ui.dart';

import '../compra/decimal.dart';
import 'camera_etiqueta.dart';

/// Uma etiqueta pode trazer preço promocional, preço normal e preço por kg.
/// Diante de mais de um valor o operador digita o preço diretamente.
String? precoUnico(String texto) {
  final valores = <String>{};
  final monetario = RegExp(
    r'(?<![\d.,-])(?:\d{1,3}(?:\.\d{3})+|\d+)[,.]\d{2}(?![\d.,])',
  );
  for (final linha in texto.toLowerCase().split('\n')) {
    for (final m in monetario.allMatches(linha)) {
      final sufixo = linha.substring(m.end).trimLeft();
      if (RegExp(r'^(?:kg|g|l|ml|un)\b').hasMatch(sufixo)) continue;
      // O preço por unidade de referência pode competir com o da embalagem.
      if (RegExp(r'^(?:/|por\s+)\s*(?:kg|g|l|ml|un)\b').hasMatch(sufixo))
        return null;
      final inteiro = m[0]!.substring(0, m[0]!.length - 3).replaceAll('.', '');
      valores.add('$inteiro,${m[0]!.substring(m[0]!.length - 2)}');
    }
  }
  return valores.length == 1 ? valores.single : null;
}

class BotaoEtiqueta extends StatefulWidget {
  const BotaoEtiqueta({
    super.key,
    required this.aplicar,
    this.capturar = fotografarEtiqueta,
  });
  final ValueChanged<String> aplicar;
  final Future<String?> Function(BuildContext) capturar;
  @override
  State<BotaoEtiqueta> createState() => _BotaoEtiquetaState();
}

class _BotaoEtiquetaState extends State<BotaoEtiqueta> {
  bool ocupado = false;
  Future<void> ler() async {
    if (ocupado) return;
    setState(() => ocupado = true);
    try {
      final texto = await widget.capturar(context);
      if (!mounted || texto == null) return;
      final valor = precoUnico(texto);
      if (valor == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Preço ilegível ou ambíguo. Confira a etiqueta e digite o valor.',
            ),
          ),
        );
        return;
      }
      final confirmado = await showDialog<String>(
        context: context,
        builder: (context) => _Revisao(valor),
      );
      if (mounted && confirmado != null) widget.aplicar(confirmado);
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: ocupado ? null : ler,
    tooltip: 'Ler preço da etiqueta',
    icon: const Icon(Icons.photo_camera_outlined),
  );
}

class _Revisao extends StatefulWidget {
  const _Revisao(this.valor);
  final String valor;
  @override
  State<_Revisao> createState() => _RevisaoState();
}

class _RevisaoState extends State<_Revisao> {
  late String texto = widget.valor;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Conferir preço lido'),
    scrollable: true,
    content: TextFormField(
      initialValue: texto,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: const InputDecoration(labelText: 'Preço da etiqueta (R\$)'),
      onChanged: (v) => setState(() => texto = v),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: lerDecimalEscalado(texto, 2) == null
            ? null
            : () => Navigator.pop(context, texto),
        child: const Text('Aplicar preço'),
      ),
    ],
  );
}
