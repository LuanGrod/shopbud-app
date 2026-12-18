import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../aparencia/tema.dart';
import '../compra/decimal.dart';
import '../compra/precos.dart';
import '../compra/variacao_widgets.dart';
import '../listas/listas_store.dart';

class RevisaoPage extends StatefulWidget {
  const RevisaoPage({super.key, required this.store, required this.compra});
  final ListasStore store;
  final int compra;

  @override
  State<RevisaoPage> createState() => _RevisaoPageState();
}

class _RevisaoPageState extends State<RevisaoPage> {
  String digitado = '';
  String? erro;
  bool confirmando = false;

  BigInt? _valorPago(BigInt soma) {
    if (digitado.trim().isEmpty) return soma;
    final valor = lerDecimalEscalado(digitado, 2);
    return valor == null ? null : BigInt.from(valor);
  }

  Future<void> _confirmar(RevisaoCaixa revisao, BigInt pago) async {
    if (confirmando) return;
    setState(() => confirmando = true);
    try {
      final diferente = pago != revisao.soma;
      final confirmado = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Finalizar compra definitivamente?'),
          content: Text(
            'A compra de ${revisao.loja} ficará disponível apenas para consulta.\n\n'
            'Soma dos itens: ${moeda(revisao.soma)}. Valor pago: ${moeda(pago)}.'
            '${diferente ? '\nO valor pago difere da soma. Confirma esse pagamento?' : ''}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Voltar e corrigir'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(
                diferente
                    ? 'Confirmar valor pago e compra'
                    : 'Confirmar compra',
              ),
            ),
          ],
        ),
      );
      if (confirmado != true || !mounted) return;
      widget.store.confirmarCompra(
        revisao,
        pago,
        diferencaConfirmada: diferente,
      );
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Compra confirmada.')));
      Navigator.of(context).popUntil((r) => r.isFirst);
    } on CondicaoDaCompra catch (e) {
      erro = e.mensagem;
    } on SqliteException {
      erro = 'Falha ao gravar. Sua compra continua disponível para revisão.';
    } finally {
      if (mounted) setState(() => confirmando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Revisão no caixa'),
      flexibleSpace: const CabecalhoVidro(),
    ),
    body: ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final revisao = widget.store.revisarCaixa(widget.compra);
        if (revisao == null) {
          return const Center(child: Text('Compra encerrada.'));
        }
        final soma = revisao.soma, pago = _valorPago(soma);
        return FundoVidro(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Text(
                revisao.loja,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              for (final etapa in revisao.percurso) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 4),
                  child: Text(
                    etapa.nome,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                for (final item in revisao.itens.where((i) => i.etapa == etapa))
                  PainelVidro(
                    child: ListTile(
                      title: Text(
                        [
                          item.linha.nome,
                          item.linha.marca,
                          item.linha.embalagem,
                        ].where((s) => s.isNotEmpty).join(' · '),
                      ),
                      subtitle: Text(
                        item.linha.quantidadeMilesimos == 0
                            ? 'Pendente · quantidade zero'
                            : '${exibirDecimal(item.linha.quantidadeMilesimos, 3)} ${item.linha.unidade} · ${item.subtotal == null ? 'Não informado' : moeda(item.subtotal!)}',
                      ),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => abrirDetalhes(
                        context,
                        widget.store,
                        widget.compra,
                        etapa.id,
                        linha: item.linha,
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 20),
              Text(
                '${revisao.ausentes == 0 ? 'Soma dos itens' : 'Soma parcial'}: ${moeda(soma)}',
              ),
              if (!revisao.completa)
                Text(
                  revisao.positivos.isEmpty
                      ? 'Inclua um produto com quantidade positiva para finalizar.'
                      : 'Variações sem preço: ${revisao.ausentes}. Toque na variação para corrigir.',
                ),
              TextField(
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Valor pago (R\$)',
                  hintText: moeda(soma).substring(3),
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  errorText: pago == null
                      ? 'Informe um valor válido em reais.'
                      : null,
                ),
                onChanged: (valor) => setState(() {
                  digitado = valor;
                  erro = null;
                }),
              ),
              if (erro != null) Semantics(liveRegion: true, child: Text(erro!)),
              FilledButton(
                onPressed: !revisao.completa || pago == null || confirmando
                    ? null
                    : () => _confirmar(revisao, pago),
                child: const Text('Finalizar compra'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Voltar e corrigir'),
              ),
            ],
          ),
        );
      },
    ),
  );
}
