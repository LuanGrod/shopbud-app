import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../aparencia/tema.dart';
import '../compra/decimal.dart';
import '../compra/precos.dart';
import '../compra/variacao_widgets.dart';
import '../listas/listas_store.dart';
import 'destino_modelo.dart';

class RevisaoPage extends StatefulWidget {
  const RevisaoPage({super.key, required this.store, required this.compra});
  final ListasStore store;
  final int compra;

  @override
  State<RevisaoPage> createState() => _RevisaoPageState();
}

class _RevisaoPageState extends State<RevisaoPage> {
  final campoPago = TextEditingController();
  RevisaoCaixa? atual;
  @override
  void initState() {
    super.initState();
    atual = widget.store.revisarCaixa(widget.compra);
    widget.store.addListener(_reler);
  }

  void _reler() => setState(() {
    final revisao = widget.store.revisarCaixa(widget.compra);
    atual = revisao;
    if (revisao != null && modelo.destino == DestinoDoModelo.incorporar) {
      final validos = revisao.novos.map((n) => n.chave).toSet();
      modelo = (
        destino: modelo.destino,
        selecionados: modelo.selecionados.intersection(validos),
        loja: '',
      );
    }
  });
  @override
  void dispose() {
    widget.store.removeListener(_reler);
    campoPago.dispose();
    super.dispose();
  }

  String? erro;
  bool confirmando = false;
  EscolhaDeModelo modelo = manterModelo;

  BigInt? _valorPago(BigInt soma) {
    if (campoPago.text.trim().isEmpty) return soma;
    return lerTotalEmCentavos(campoPago.text);
  }

  Future<void> _confirmar(RevisaoCaixa revisao, BigInt pago) async {
    if (confirmando) return;
    setState(() => confirmando = true);
    try {
      final diferente = pago != revisao.soma;
      final escolha = modelo;
      final resumo = switch (escolha.destino) {
        DestinoDoModelo.manter => 'Nenhuma lista será alterada.',
        DestinoDoModelo.incorporar =>
          'Vínculos a incorporar na origem: ${escolha.selecionados.length}.',
        DestinoDoModelo.criar => 'Nova lista: ${escolha.loja.trim()}.',
      };
      final confirmado = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Finalizar compra definitivamente?'),
          content: Text(
            'A compra de ${revisao.loja} ficará disponível apenas para consulta. $resumo\n\n'
            'Soma dos itens: ${moeda(revisao.soma)}. Valor pago: ${moeda(pago)}.'
            '${diferente ? '\nO valor pago difere da soma. Confirma esse pagamento?' : ''}',
            semanticsLabel:
                'A compra de ${revisao.loja} ficará disponível apenas para consulta. $resumo Soma dos itens: ${moedaFalada(revisao.soma)}. Valor pago: ${moedaFalada(pago)}. ${diferente ? 'O valor pago difere da soma. Confirma esse pagamento?' : ''}',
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
        modelo: escolha,
      );
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Compra confirmada.')));
      Navigator.of(context).popUntil((r) => r.isFirst);
    } on CondicaoDaCompra catch (e) {
      _reler();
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
    body: Builder(
      builder: (context) {
        final revisao = atual;
        if (revisao == null) {
          return const Center(child: Text('Compra encerrada.'));
        }
        final soma = revisao.soma, pago = _valorPago(soma);
        final rotuloSoma = revisao.ausentes == 0
            ? 'Soma dos itens'
            : 'Soma parcial';
        final grupos = <int, List<ItemDeCaixa>>{};
        for (final item in revisao.itens) {
          (grupos[item.etapa.id] ??= []).add(item);
        }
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
                for (final item in grupos[etapa.id] ?? const <ItemDeCaixa>[])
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
                '$rotuloSoma: ${moeda(soma)}',
                semanticsLabel: '$rotuloSoma: ${moedaFalada(soma)}',
              ),
              if (!revisao.completa)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    revisao.positivos.isEmpty
                        ? 'Inclua um produto com quantidade positiva para finalizar.'
                        : 'Variações sem preço: ${revisao.ausentes}. Toque na variação para corrigir.',
                  ),
                ),
              TextField(
                controller: campoPago,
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
                onChanged: (_) => setState(() {
                  erro = null;
                }),
              ),
              DestinoModelo(
                revisao: revisao,
                escolha: modelo,
                alterar: (nova) => setState(() {
                  modelo = nova;
                  erro = null;
                }),
              ),
              if (erro != null) Semantics(liveRegion: true, child: Text(erro!)),
              FilledButton(
                onPressed:
                    !revisao.completa ||
                        pago == null ||
                        confirmando ||
                        (modelo.destino == DestinoDoModelo.incorporar &&
                            modelo.selecionados.isEmpty) ||
                        (modelo.destino == DestinoDoModelo.criar &&
                            modelo.loja.trim().isEmpty)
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
