import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/consultas/periodo.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:shopbud/main.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  testWidgets(
    'Do modelo ao caixa: reabre, consulta a compra e soma o pago no dashboard',
    (t) async {
      final dir = Directory.systemTemp.createTempSync('shopbud-jornada');
      addTearDown(() => dir.deleteSync(recursive: true));
      final arquivo = '${dir.path}/shopbud.sqlite';
      Future<void> abrir() async {
        await t.pumpWidget(
          MainApp(
            abrir: () async => ListasStore.abrir(arquivo)..concluirTutorial(),
          ),
        );
        await t.pumpAndSettle();
      }

      Future<void> tocar(Finder alvo) async {
        await t.ensureVisible(alvo);
        await t.tap(alvo);
        await t.pumpAndSettle();
      }

      Future<void> cadastrar(String acao, String nome, String confirmar) async {
        await tocar(find.text(acao));
        await t.enterText(find.byType(TextField), nome);
        await t.pumpAndSettle();
        await tocar(find.text(confirmar));
      }

      await abrir();
      await cadastrar('Nova lista', 'Mercado do ensaio', 'Salvar');
      await tocar(find.text('Mercado do ensaio'));
      await cadastrar('Novo corredor', 'Bebidas', 'Salvar');
      await tocar(find.text('Bebidas'));
      await cadastrar('Adicionar produto', 'Suco', 'Adicionar');
      await tocar(find.byType(BackButton));
      await tocar(find.byTooltip('Iniciar compra'));
      await tocar(find.byTooltip('Aumentar Suco'));
      await tocar(find.byTooltip('Detalhes de Suco'));
      final preco = find.widgetWithText(TextFormField, 'Preço unitário (R\$)');
      await t.ensureVisible(preco);
      await t.enterText(preco, '20,00');
      await tocar(find.text('Salvar'));
      await tocar(find.byTooltip('Revisar no caixa'));
      await t.enterText(find.byType(TextField), '19,00');
      await t.pumpAndSettle();
      await tocar(find.text('Finalizar compra'));
      await tocar(find.text('Confirmar valor pago e compra'));
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpAndSettle();
      await abrir();
      await tocar(find.byTooltip('Consultas'));
      await tocar(find.text('Histórico de compras'));
      await tocar(find.text('Mercado do ensaio'));
      expect(find.text('Soma dos itens · R\$ 20,00'), findsOneWidget);
      expect(find.text('Valor pago · R\$ 19,00'), findsOneWidget);
      await tocar(find.byType(BackButton));
      await tocar(find.byType(BackButton));
      await tocar(find.text('Dashboard de gastos'));
      expect(find.text('R\$ 19,00'), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpAndSettle();
    },
  );

  test(
    'Atualiza SQLite v12 preservando modelos, compra ativa e gasto confirmado',
    () {
      final dir = Directory.systemTemp.createTempSync('shopbud-upgrade');
      addTearDown(() => dir.deleteSync(recursive: true));
      final arquivo = '${dir.path}/shopbud.sqlite';
      final anterior = sqlite3.open(arquivo);
      anterior.execute(
        File('test/fixtures/compra_ativa_e_historico_v12.sql')
            .readAsStringSync(),
      );
      expect(anterior.userVersion, 12);
      anterior.close();
      final s = ListasStore.abrir(arquivo);
      addTearDown(s.dispose);
      final lista = s.listas().single;
      expect(lista.nome, 'Filial ensaio');
      final corredores = s.corredores(lista.id);
      expect(corredores.map((v) => v.nome), ['Bebidas', 'Padaria']);
      expect(s.produtosDoCorredor(corredores.first.id).map((p) => p.nome), [
        'Suco',
      ]);
      expect(s.produtosDoCorredor(corredores.last.id), isEmpty);
      final ativa = s.compraAtiva()!;
      final percurso = s.percursoDaCompra(ativa.id);
      expect(percurso[ativa.posicaoAtual].nome, 'Padaria');
      final linha = s.linhasDoCorredor(percurso.first.id).single;
      expect(
        (
          linha.nome,
          linha.marca,
          linha.quantidadeMilesimos,
          linha.precoCentavos,
        ),
        ('Suco', 'B', 3000, 500),
      );
      final registro = s.comprasFinalizadas().single;
      expect(registro.loja, lista.nome);
      expect(registro.soma, BigInt.from(2000));
      expect(registro.pago, BigInt.from(1900));
      expect(
        s.corredoresHistoricos(registro.id).first.itens.single.linha.marca,
        'A',
      );
      expect(
        s.gastosNoPeriodo(FiltroGastos.completo, DateTime(2026, 12, 18)).total,
        BigInt.from(1900),
      );
      final atual = sqlite3.open(arquivo);
      expect(atual.userVersion, greaterThan(12));
      expect(atual.select('PRAGMA foreign_key_check'), isEmpty);
      atual.close();
    },
  );
}
