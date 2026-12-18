import 'package:material_ui/material_ui.dart';

import '../aparencia/tema.dart';
import '../compra/precos.dart';
import '../listas/listas_store.dart';
import 'periodo.dart';

String _data(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year.toString().padLeft(4, '0')}';
String _rotulo(PeriodoGastos p) => p.inicio == p.fim
    ? _data(p.inicio)
    : '${_data(p.inicio)} a ${_data(p.fim)}';

class GastosPage extends StatefulWidget {
  const GastosPage({super.key, required this.store});
  final ListasStore store;
  @override
  State<GastosPage> createState() => _GastosPageState();
}

class _GastosPageState extends State<GastosPage> {
  FiltroGastos filtro = FiltroGastos.mesAtual;
  PeriodoGastos? personalizado;

  late GastosPeriodo dados = carregar();
  late final AppLifecycleListener ciclo;
  GastosPeriodo carregar() => widget.store.gastosNoPeriodo(
    filtro,
    DateTime.now(),
    personalizado: personalizado,
  );
  void atualizar() => setState(() => dados = carregar());

  @override
  void initState() {
    super.initState();
    ciclo = AppLifecycleListener(onResume: atualizar);
    widget.store.addListener(atualizar);
  }

  @override
  void didUpdateWidget(GastosPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.store != oldWidget.store) {
      oldWidget.store.removeListener(atualizar);
      widget.store.addListener(atualizar);
      dados = carregar();
    }
  }

  @override
  void dispose() {
    ciclo.dispose();
    widget.store.removeListener(atualizar);
    super.dispose();
  }

  Future<void> selecionar(FiltroGastos proximo) async {
    if (proximo == FiltroGastos.personalizado) {
      final datas = await showDialog<PeriodoGastos>(
        context: context,
        builder: (_) => _IntervaloDialog(anterior: personalizado),
      );
      if (!mounted || datas == null) return;
      personalizado = datas;
    }
    filtro = proximo;
    atualizar();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard de gastos'),
        flexibleSpace: const CabecalhoVidro(),
      ),
      body: FundoVidro(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            PainelVidro(
              child: PopupMenuButton<FiltroGastos>(
                tooltip: 'Escolher período',
                onSelected: selecionar,
                itemBuilder: (_) => [
                  for (final item in FiltroGastos.values)
                    CheckedPopupMenuItem(
                      value: item,
                      checked: filtro == item,
                      child: Text(item.rotulo),
                    ),
                ],
                child: ListTile(
                  leading: const Icon(Icons.date_range),
                  title: Text(filtro.rotulo),
                  subtitle: Text(_rotulo(dados.periodo)),
                  trailing: const Icon(Icons.expand_more),
                ),
              ),
            ),
            PainelVidro(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Total pago', style: tema.textTheme.titleMedium),
                    Text(
                      moeda(dados.total),
                      style: tema.textTheme.headlineMedium?.copyWith(
                        color: tema.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Semantics(
                      label: 'Gráfico de linha dos gastos. Valores por data na lista seguinte.',
                      child: SizedBox(
                        height: 140,
                        child: CustomPaint(
                          painter: _Linha(
                            dados.pontos,
                            tema.colorScheme.primary,
                            tema.dividerColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 10,
                      children: [
                        Text(_data(dados.periodo.inicio)),
                        if (dados.periodo.inicio != dados.periodo.fim)
                          Text(_data(dados.periodo.fim)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            PainelVidro(
              child: ExpansionTile(
                title: const Text('Valores por data'),
                children: [
                  for (final ponto in dados.pontos)
                    ListTile(
                      title: Text(_rotulo(ponto.intervalo)),
                      subtitle: Text(moeda(ponto.pago)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Linha extends CustomPainter {
  _Linha(this.pontos, this.cor, this.grade);
  final List<PontoGastos> pontos;
  final Color cor, grade;
  @override
  void paint(Canvas canvas, Size size) {
    const margem = 5.0;
    final altura = size.height - 2 * margem, largura = size.width - 2 * margem;
    final pico = pontos.fold(
      BigInt.one,
      (maior, p) => p.pago > maior ? p.pago : maior,
    );
    final tinta = Paint()
      ..color = grade
      ..strokeWidth = 1;
    for (final nivel in [0, .5, 1]) {
      final y = margem + altura * nivel;
      canvas.drawLine(Offset(margem, y), Offset(size.width - margem, y), tinta);
    }
    tinta
      ..color = cor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final linha = Path();
    for (var i = 0; i < pontos.length; i++) {
      final x = pontos.length == 1
          ? size.width / 2
          : margem + largura * i / (pontos.length - 1);
      final proporcao =
          (pontos[i].pago * BigInt.from(1000000) ~/ pico).toInt() / 1000000;
      final y = margem + altura * (1 - proporcao);
      if (i == 0) {
        linha.moveTo(x, y);
      } else {
        linha.lineTo(x, y);
      }
      if (pontos.length == 1) {
        canvas.drawCircle(Offset(x, y), 3, Paint()..color = cor);
      }
    }
    canvas.drawPath(linha, tinta);
  }

  @override
  bool shouldRepaint(_Linha old) =>
      old.pontos != pontos || old.cor != cor || old.grade != grade;
}

class _IntervaloDialog extends StatefulWidget {
  const _IntervaloDialog({required this.anterior});
  final PeriodoGastos? anterior;
  @override
  State<_IntervaloDialog> createState() => _IntervaloDialogState();
}

class _IntervaloDialogState extends State<_IntervaloDialog> {
  final form = GlobalKey<FormState>();
  late String inicio = widget.anterior == null
      ? ''
      : _data(widget.anterior!.inicio);
  late String fim = widget.anterior == null ? '' : _data(widget.anterior!.fim);

  DateTime? ler(String texto) {
    final m = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$').firstMatch(texto.trim());
    if (m == null) return null;
    final d = int.parse(m[1]!), mes = int.parse(m[2]!), ano = int.parse(m[3]!);
    final data = DateTime(ano, mes, d);
    return ano > 0 && data.day == d && data.month == mes ? data : null;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Período personalizado'),
    content: Form(
      key: form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            initialValue: inicio,
            decoration: const InputDecoration(
              labelText: 'Data inicial',
              hintText: 'dd/mm/aaaa',
            ),
            onChanged: (v) => inicio = v,
            validator: (v) => ler(v ?? '') == null
                ? 'Informe uma data válida (dd/mm/aaaa).'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: fim,
            decoration: const InputDecoration(
              labelText: 'Data final',
              hintText: 'dd/mm/aaaa',
            ),
            onChanged: (v) => fim = v,
            validator: (v) {
              final ultima = ler(v ?? '');
              if (ultima == null) {
                return 'Informe uma data válida (dd/mm/aaaa).';
              }
              final primeira = ler(inicio);
              if (primeira != null && ultima.isBefore(primeira)) {
                return 'A data final deve ser igual ou posterior à inicial.';
              }
              return null;
            },
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      TextButton(
        onPressed: () {
          if (form.currentState!.validate()) {
            Navigator.pop(context, PeriodoGastos(ler(inicio)!, ler(fim)!));
          }
        },
        child: const Text('Aplicar período'),
      ),
    ],
  );
}
