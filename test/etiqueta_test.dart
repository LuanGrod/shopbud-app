import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/etiqueta/preco_etiqueta.dart';

void main() {
  test('Extrai preço único, preserva centavos e rejeita ambiguidade', () {
    expect(precoUnico('Suco 1,50 L\nR\$ 8,90'), '8,90');
    expect(precoUnico('R\$ 1.200,99'), '1200,99');
    expect(precoUnico('R\$ 0,00'), '0,00');
    expect(precoUnico('8,90 ou 7,50 no clube'), isNull);
    expect(precoUnico('8,90\n4,45/kg'), isNull);
    expect(precoUnico('200 ml'), isNull);
  });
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
