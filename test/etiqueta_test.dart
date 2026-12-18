import 'dart:async';

import 'package:camera_platform_interface/camera_platform_interface.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/etiqueta/preco_etiqueta.dart';
import 'package:shopbud/compra/compra_page.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:shopbud/etiqueta/camera_etiqueta.dart';

class _CameraRecusada extends CameraPlatform {
  @override
  Future<List<CameraDescription>> availableCameras() async =>
      throw CameraException('CameraAccessDenied', 'Recusada pelo usuário');
}

void main() {
  test('Extrai preço único, preserva centavos e rejeita ambiguidade', () {
    expect(precoUnico('Suco 1,50 L\nR\$ 8,90'), '8,90');
    expect(precoUnico('R\$ 1.200,99'), '1200,99');
    expect(precoUnico('R\$ 0,00'), '0,00');
    expect(precoUnico('8,90 ou 7,50 no clube'), isNull);
    expect(precoUnico('8,90\n4,45/kg'), isNull);
    expect(precoUnico('8,90/kg', unidadeDoPreco: 'kg'), '8,90');
    expect(precoUnico('8,90/kg', unidadeDoPreco: 'g'), isNull);
    expect(precoUnico('200 ml'), isNull);
    expect(precoUnico('10,90 cm com desconto 20,00%'), isNull);
  });
  testWidgets(
    'Câmera indisponível preserva a variação e permite digitar o preço',
    (t) async {
      final anterior = CameraPlatform.instance;
      CameraPlatform.instance = _CameraRecusada();
      addTearDown(() => CameraPlatform.instance = anterior);
      final store = ListasStore.abrir(':memory:')
        ..criarLista('Loja')
        ..adicionarCorredor(1, 'A');
      addTearDown(store.dispose);
      final compra = store.iniciarCompra(1);
      final corredor = store.percursoDaCompra(compra).single.id;
      store.salvarVariacao(compra, corredor, (
        quantidadeMilesimos: 2000,
        precoCentavos: 890,
        unidade: 'un',
        marca: '',
        embalagem: '',
        observacao: '',
      ), nome: 'Feijão');
      await t.pumpWidget(
        MaterialApp(
          home: CompraPage(store: store, compra: compra),
        ),
      );
      await t.pumpAndSettle();
      Future<void> tocar(Finder alvo) async {
        await t.ensureVisible(alvo);
        await t.tap(alvo);
        await t.pumpAndSettle();
      }

      await tocar(find.text('Feijão'));
      await tocar(find.byTooltip('Ler preço da etiqueta'));
      expect(
        find.text('A câmera precisa de permissão. Você pode digitar o preço.'),
        findsOneWidget,
      );
      await tocar(find.text('Voltar ao preço'));
      final campo = find.widgetWithText(TextFormField, 'Preço unitário (R\$)');
      expect(t.widget<TextFormField>(campo).controller!.text, '8,90');
      await t.enterText(campo, '8,99');
      await tocar(find.widgetWithText(FilledButton, 'Salvar'));
      expect(store.linhasDoCorredor(corredor).single.precoCentavos, 899);
      expect(store.linhasDoCorredor(corredor).single.quantidadeMilesimos, 2000);
    },
  );
  testWidgets('Revê o valor e só aplica após confirmação', (tester) async {
    var preco = '2,50';
    String? texto = 'R\$ 8,90';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BotaoEtiqueta(
            capturar: (_) async => texto,
            aplicar: (valor) => preco = valor,
          ),
        ),
      ),
    );
    Future<void> abrir() async {
      await tester.tap(find.byTooltip('Ler preço da etiqueta'));
      await tester.pumpAndSettle();
    }

    await abrir();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(preco, '2,50');
    texto = '8,90 ou 9,90';
    await abrir();
    expect(preco, '2,50');
    await tester.tap(find.text('Voltar ao preço'));
    await tester.pumpAndSettle();
    texto = null;
    await abrir();
    expect(preco, '2,50');
    texto = '8,90';
    await abrir();
    await tester.enterText(find.byType(TextFormField), '8,99');
    await tester.pump();
    await tester.tap(find.text('Aplicar preço'));
    await tester.pumpAndSettle();
    expect(preco, '8,99');
  });
  testWidgets('Voltar da câmera ignora OCR durante animação de saída', (
    tester,
  ) async {
    late BuildContext pagina;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<String>(
                  builder: (ctx) {
                    pagina = ctx;
                    return const Scaffold(body: Text('Prévia da câmera'));
                  },
                ),
              ),
              child: const Text('Abrir câmera'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir câmera'));
    await tester.pumpAndSettle();
    Navigator.pop(pagina);
    expect(pagina.mounted, isTrue);
    devolverTextoDaCamera(pagina, '8,90');
    await tester.pumpAndSettle();
    expect(find.text('Abrir câmera'), findsOneWidget);
  });
  testWidgets('Ignora captura repetida ou resultado tardio fora do campo', (
    tester,
  ) async {
    final captura = Completer<String?>();
    var chamadas = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BotaoEtiqueta(
            capturar: (_) {
              chamadas++;
              return captura.future;
            },
            aplicar: (_) => fail('leitura antiga aplicada'),
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Ler preço da etiqueta'));
    await tester.pump();
    await tester.tap(find.byTooltip('Ler preço da etiqueta'));
    expect(chamadas, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    captura.complete('8,90');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
