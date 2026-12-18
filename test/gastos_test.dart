import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/consultas/historico_page.dart';
import 'package:shopbud/consultas/periodo.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test(
    'Todos os filtros usam dias civis inclusivos, inclusive em ano bissexto',
    () {
      final hoje = DateTime(2024, 5, 31, 19);
      final especial = PeriodoGastos(
        DateTime(2022, 1, 2),
        DateTime(2023, 7, 1),
      );
      final inicios = {
        FiltroGastos.mesAtual: DateTime(2024, 5),
        FiltroGastos.trintaDias: DateTime(2024, 5, 2),
        FiltroGastos.tresMeses: DateTime(2024, 3),
        FiltroGastos.seisMeses: DateTime(2023, 12),
        FiltroGastos.anoAtual: DateTime(2024),
        FiltroGastos.anoAnterior: DateTime(2023),
        FiltroGastos.completo: especial.inicio,
        FiltroGastos.personalizado: especial.inicio,
      };
      for (final filtro in FiltroGastos.values) {
        final p = PeriodoGastos.resolver(
          filtro,
          hoje,
          historico: especial,
          personalizado: especial,
        );
        expect(p.inicio, inicios[filtro], reason: filtro.rotulo);
        expect(p.fim, switch (filtro) {
          FiltroGastos.completo || FiltroGastos.personalizado => especial.fim,
          FiltroGastos.anoAnterior => DateTime(2023, 12, 31),
          _ => DateTime(2024, 5, 31),
        });
        final pontos = p.pontos.toList();
        expect(pontos.first.inicio, p.inicio);
        expect(pontos.last.fim, p.fim);
        for (var i = 1; i < pontos.length; i++) {
          expect(pontos[i - 1].limiteExclusivo, pontos[i].inicio);
        }
      }
      expect(
        () => PeriodoGastos(DateTime(2026, 3), DateTime(2026, 2)),
        throwsArgumentError,
      );
    },
  );

  testWidgets(
    'Dashboard soma apenas o pago e permite corrigir um intervalo invertido',
    (tester) async {
      final dir = Directory.systemTemp.createTempSync('shopbud-gastos');
      addTearDown(() => dir.deleteSync(recursive: true));
      final path = '${dir.path}/test.sqlite';
      final store = ListasStore.abrir(path);
      addTearDown(store.dispose);
      final db = sqlite3.open(path);
      addTearDown(db.close);
      void compra(DateTime data, String pago, {String estado = 'finalizada'}) {
        db.execute(
          "INSERT INTO compras(loja,estado,posicao_atual,confirmado_em,pago_centavos,soma_centavos) VALUES ('Filial',?,0,?,?,'999999')",
          [estado, data.millisecondsSinceEpoch, pago],
        );
      }

      compra(DateTime(2025, 5, 1), '1000');
      compra(DateTime(2025, 5, 3, 23, 59, 59, 999), '2000');
      compra(DateTime(2025, 5, 2), '5000', estado: 'ativa');
      compra(DateTime(2025, 5, 4), '900000000000000000012345');
      final p = PeriodoGastos(DateTime(2025, 5, 1), DateTime(2025, 5, 3));
      final dados = store.gastosNoPeriodo(
        FiltroGastos.personalizado,
        DateTime(2026),
        personalizado: p,
      );
      expect(dados.pontos.map((p) => p.pago), [
        BigInt.from(1000),
        BigInt.zero,
        BigInt.from(2000),
      ]);
      expect(dados.total, BigInt.from(3000));
      expect(
        store.gastosNoPeriodo(FiltroGastos.completo, DateTime(2026)).total,
        BigInt.parse('900000000000000000015345'),
      );
      expect(
        store.gastosNoPeriodo(FiltroGastos.mesAtual, DateTime(2026)).total,
        BigInt.zero,
      );

      compra(DateTime(2025, 1, 1), '5');
      compra(DateTime(2025, 12, 31, 23, 59, 59, 999), '7');
      compra(DateTime(2026, 1, 1), '100');
      final anterior = store.gastosNoPeriodo(
        FiltroGastos.anoAnterior,
        DateTime(2026, 12, 18),
      );
      expect(anterior.total, BigInt.parse('900000000000000000015357'));
      expect(
        anterior.pontos.fold(BigInt.zero, (soma, p) => soma + p.pago),
        anterior.total,
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: ConsultasPage(store: store),
        ),
      );
      await tester.tap(find.text('Dashboard de gastos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mês atual'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(
          CheckedPopupMenuItem<FiltroGastos>,
          'Personalizado',
        ),
      );
      await tester.pumpAndSettle();
      final campos = find.byType(TextField);
      await tester.enterText(campos.first, '03/05/2025');
      await tester.enterText(campos.last, '01/05/2025');
      final ok = find.widgetWithText(TextButton, 'Aplicar período');
      await tester.tap(ok);
      await tester.pumpAndSettle();
      expect(
        find.text('A data final deve ser igual ou posterior à inicial.'),
        findsOneWidget,
      );
      await tester.enterText(campos.first, '01/05/2025');
      await tester.enterText(campos.last, '03/05/2025');
      await tester.tap(ok);
      await tester.pumpAndSettle();
      expect(find.text('R\$ 30,00'), findsOneWidget);
      await tester.tap(find.text('Valores por data'));
      await tester.pumpAndSettle();
      expect(find.text('R\$ 0,00'), findsOneWidget);
      Future<void> editarPeriodo() async {
        await tester.tap(find.text('Personalizado'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(CheckedPopupMenuItem<FiltroGastos>).last);
        await tester.pumpAndSettle();
      }

      await editarPeriodo();
      await tester.enterText(campos.first, '01/01/0999');
      await tester.enterText(campos.last, '01/01/0999');
      await tester.tap(ok);
      await tester.pumpAndSettle();
      await editarPeriodo();
      expect(
        tester.widget<TextField>(campos.first).controller!.text,
        '01/01/0999',
      );
      await tester.tap(ok);
      await tester.pumpAndSettle();
      expect(campos, findsNothing);
    },
  );
}
