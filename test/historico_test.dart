import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/consultas/historico_page.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  testWidgets(
    'Reabre compras em ordem cronológica e lê o retrato original de cada corredor',
    (tester) async {
      final dir = Directory.systemTemp.createTempSync();
      addTearDown(() => dir.deleteSync(recursive: true));
      final path = '${dir.path}/compras';
      final s = ListasStore.abrir(path);
      s.criarLista('Alabarce');
      final origem = s.listas().single.id;
      s.adicionarCorredor(origem, 'Massas');
      s.adicionarCorredor(origem, 'Padaria');
      s.criarProdutoNoCorredor(s.corredores(origem).first.id, 'Parafuso');
      final antiga = s.iniciarCompra(origem);
      final etapa = s.percursoDaCompra(antiga).first.id;
      final base = s.linhasDoCorredor(etapa).single;
      for (final marca in ['Renata', 'Dona Benta']) {
        s.salvarVariacao(
          antiga,
          etapa,
          (
            marca: marca,
            quantidadeMilesimos: 1000,
            unidade: 'un',
            embalagem: '500 g',
            precoCentavos: 1000,
            observacao: 'Integral',
          ),
          nome: base.nome,
          produto: base.produtoId,
        );
      }
      s.confirmarCompra(
        s.revisarCaixa(antiga)!,
        BigInt.from(1900),
        diferencaConfirmada: true,
      );
      expect(
        () => s.definirQuantidade(
          antiga,
          etapa,
          s.linhasDoCorredor(etapa).first.id,
          0,
        ),
        throwsA(isA<CondicaoDaCompra>()),
      );
      expect(() => s.descartarCompra(antiga), throwsA(isA<CondicaoDaCompra>()));

      final copia = s.duplicarLista(origem, 'Assaí')!;
      final nova = s.iniciarCompra(copia);
      final etapaNova = s.percursoDaCompra(nova).first.id;
      final linha = s.linhasDoCorredor(etapaNova).single;
      expect(linha.quantidadeMilesimos, 0);
      expect(linha.precoCentavos, isNull);
      expect(s.comprasFinalizadas().map((c) => c.loja), ['Alabarce']);
      expect(s.corredoresHistoricos(nova), isEmpty);
      s.salvarVariacao(
        nova,
        etapaNova,
        (
          marca: 'Renata',
          quantidadeMilesimos: 1000,
          unidade: 'un',
          embalagem: '500 g',
          precoCentavos: 800,
          observacao: '',
        ),
        nome: linha.nome,
        linha: linha.id,
      );
      s.confirmarCompra(s.revisarCaixa(nova)!, BigInt.from(800));
      s.renomearLista(origem, 'Loja renomeada');
      s.excluirLista(origem);
      s.dispose();

      // Preparar duas datas distintas e uma correção posterior do catálogo.
      final fixture = sqlite3.open(path);
      fixture.execute('UPDATE compras SET confirmado_em=? WHERE id=?', [
        DateTime(2026, 2, 3, 10).millisecondsSinceEpoch,
        antiga,
      ]);
      fixture.execute('UPDATE compras SET confirmado_em=? WHERE id=?', [
        DateTime(2026, 2, 2, 10).millisecondsSinceEpoch,
        nova,
      ]);
      fixture.execute(
        "UPDATE produtos SET nome='Massa nova',chave='massa nova' WHERE id=?",
        [base.produtoId],
      );
      fixture.close();

      final reaberto = ListasStore.abrir(path);
      addTearDown(reaberto.dispose);
      await tester.pumpWidget(
        MaterialApp(home: ConsultasPage(store: reaberto)),
      );
      await tester.tap(find.text('Histórico de compras'));
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.text('Alabarce')).dy,
        lessThan(tester.getCenter(find.text('Assaí')).dy),
      );
      await tester.tap(find.text('Alabarce'));
      await tester.pumpAndSettle();
      expect(find.text('03/02/2026 às 10:00'), findsOneWidget);
      expect(find.text('Valor pago · R\$ 19,00'), findsOneWidget);
      expect(find.text('Soma dos itens · R\$ 20,00'), findsOneWidget);
      expect(find.text('Subtotal · R\$ 20,00'), findsOneWidget);
      expect(find.text('Subtotal · R\$ 0,00'), findsOneWidget);
      expect(
        tester.getCenter(find.text('Massas')).dy,
        lessThan(tester.getCenter(find.text('Padaria')).dy),
      );
      await tester.tap(find.text('Massas'));
      await tester.pumpAndSettle();
      expect(find.text('Parafuso'), findsNWidgets(2));
      expect(find.text('Marca · Renata'), findsOneWidget);
      expect(find.text('Marca · Dona Benta'), findsOneWidget);
      expect(
        tester.getCenter(find.text('Marca · Renata')).dy,
        lessThan(tester.getCenter(find.text('Marca · Dona Benta')).dy),
      );
      expect(find.text('Embalagem · 500 g'), findsNWidgets(2));
      expect(find.text('Quantidade · 1 un'), findsNWidgets(2));
      expect(find.text('Preço por un · R\$ 10,00'), findsNWidgets(2));
      expect(find.text('Observação · Integral'), findsNWidgets(2));
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(PopupMenuButton<String>), findsNothing);
    },
  );
}
