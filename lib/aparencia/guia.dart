import 'package:material_ui/material_ui.dart';

import 'capa.dart';
import 'tema.dart';

const _passos = [
  (
    'Suas listas',
    'Organize uma lista para cada loja ou filial que você visita.',
  ),
  (
    'O percurso',
    'Adicione corredores e coloque-os na ordem em que costuma percorrer a loja.',
  ),
  (
    'Quantidades',
    'Durante a compra, aumente a quantidade do que colocou no carrinho. Zero mantém o produto pendente.',
  ),
  (
    'Os preços',
    'Informe o preço da unidade ou o total da linha. Confira o subtotal do corredor e o total do carrinho.',
  ),
  (
    'No caixa',
    'Revise quantidades e preços antes de confirmar. A compra finalizada fica disponível no histórico.',
  ),
];

class Guia extends StatefulWidget {
  const Guia({super.key, required this.concluir, this.revisao = false});
  final VoidCallback concluir;
  final bool revisao;
  @override
  State<Guia> createState() => _GuiaState();
}

class _GuiaState extends State<Guia> {
  int passo = 0;
  @override
  Widget build(BuildContext context) {
    final ultimo = passo == _passos.length - 1;
    final (titulo, descricao) = _passos[passo];
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const CabecalhoVidro(),
        title: const Text('Guia do Shopbud'),
        actions: [
          if (!widget.revisao)
            TextButton(onPressed: widget.concluir, child: const Text('Pular')),
        ],
      ),
      body: FundoVidro(
        child: SafeArea(
          child: SingleChildScrollView(
            key: ValueKey(passo),
            padding: const EdgeInsets.only(top: 14, bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Capa(
                  titulo: titulo,
                  detalhe: 'Passo ${passo + 1} de ${_passos.length}',
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 26,
                    vertical: 18,
                  ),
                  child: Text(
                    descricao,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(height: 1.35),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      if (passo > 0)
                        OutlinedButton(
                          onPressed: () => setState(() => passo--),
                          child: const Text('Anterior'),
                        ),
                      FilledButton(
                        onPressed: ultimo
                            ? widget.concluir
                            : () => setState(() => passo++),
                        child: Text(ultimo ? 'Concluir' : 'Próximo'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
