import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/compra/compra_page.dart';
import 'package:shopbud/compra/precos.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

DetalhesVariacao dados(int qtd, int? preco, [String unidade = 'un']) => (
  quantidadeMilesimos: qtd,
  precoCentavos: preco,
  unidade: unidade,
  marca: '',
  embalagem: '',
  observacao: '',
);

void main() {
  test('Converte bases de peso e volume e arredonda por linha com precisão inteira', () {
    for (final unidade in ['g', 'ml']) {
      expect(
        subtotalLinha(
          quantidadeMilesimos: 630000,
          precoCentavos: 4500,
          unidade: unidade,
          modo: ModoPreco.porReferencia,
        ),
        BigInt.from(2835),
      );
      expect(
        subtotalLinha(
          quantidadeMilesimos: 700000,
          precoCentavos: 2835,
          unidade: unidade,
          modo: ModoPreco.total,
        ),
        BigInt.from(2835),
      );
      for (final (qtd, equiv) in [(630000, 4500), (700000, 4050)]) {
        expect(
          equivalenteCentavos(
            quantidadeMilesimos: qtd,
            precoCentavos: 2835,
            unidade: unidade,
            modo: ModoPreco.total,
          ),
          BigInt.from(equiv),
        );
      }
    }
    final subtotal = subtotalLinha(
      quantidadeMilesimos: 500,
      precoCentavos: 5,
      unidade: 'kg',
      modo: ModoPreco.unitario,
    );
    final duas = TotalCarrinho()
      ..incluir(subtotal)
      ..incluir(subtotal);
    expect(duas.centavos, BigInt.from(6));
    const limite = 9223372036854775807;
    expect(
      subtotalLinha(
        quantidadeMilesimos: limite,
        precoCentavos: limite,
        unidade: 'un',
        modo: ModoPreco.unitario,
      ),
      (BigInt.from(limite).pow(2) + BigInt.from(500)) ~/ BigInt.from(1000),
    );
  });

  test('Migração v8 conserva o preço por unidade e reabre o modo total com nova quantidade', () {
    final dir = Directory.systemTemp.createTempSync();
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = '${dir.path}/base';
    final db = sqlite3.open(path);
    db.execute(File('test/fixtures/v5.sql').readAsStringSync());
    db.execute(File('test/fixtures/v6_variacoes.sql').readAsStringSync());
    db.execute(
      "CREATE TABLE unidades(id INTEGER PRIMARY KEY, nome TEXT NOT NULL CHECK(trim(nome) <> ''), sigla TEXT NOT NULL UNIQUE CHECK(trim(sigla) <> '')); INSERT INTO unidades VALUES(1,'Grama','g'); PRAGMA user_version=8",
    );
    db.execute(
      "INSERT INTO linhas_compra(corredor_id,produto_id,nome,posicao,quantidade_milesimos,preco_centavos) VALUES(8,4,'Brinde',3,1000,0)",
    );
    db.close();
    final store = ListasStore.abrir(path);
    expect(store.lerCompraAtual(1)!.total.centavos, BigInt.from(6495));
    final herdado = store.lerCompraAtual(1)!.ausentes.single.linha;
    expect(herdado.zeroAConfirmar, isTrue);
    expect(
      () => store.salvarVariacao(
        1,
        8,
        dados(1000, 0),
        nome: herdado.nome,
        linha: herdado.id,
      ),
      throwsA(isA<CondicaoDaCompra>()),
    );
    store.salvarVariacao(
      1,
      8,
      dados(1000, 0),
      nome: herdado.nome,
      linha: herdado.id,
      zeroConfirmado: true,
    );
    expect(store.lerCompraAtual(1)!.ausentes, isEmpty);
    final antiga = store.linhasDoCorredor(8).first;
    expect(antiga.modo, ModoPreco.unitario);
    store.salvarVariacao(
      1,
      8,
      dados(630000, 2835, 'g'),
      nome: antiga.nome,
      linha: antiga.id,
      modo: ModoPreco.total,
    );
    store.definirQuantidade(1, 8, antiga.id, 700000);
    store.dispose();
    final novo = ListasStore.abrir(path);
    addTearDown(novo.dispose);
    expect(novo.lerCompraAtual(1)!.total.centavos, BigInt.from(2835));
    expect(novo.linhasDoCorredor(8).first.modo, ModoPreco.total);
  });

  testWidgets(
    'Rodapé acompanha o corredor e identifica as linhas sem preço da compra',
    (t) async {
      final store = ListasStore.abrir(':memory:')
        ..criarLista('Loja')
        ..adicionarCorredor(1, 'Bebidas')
        ..adicionarCorredor(1, 'Limpeza');
      addTearDown(store.dispose);
      final id = store.iniciarCompra(1), etapas = store.percursoDaCompra(1);
      final a = etapas.first.id, b = etapas.last.id;
      store.salvarVariacao(id, a, dados(1000, 1000), nome: 'Coca');
      store.salvarVariacao(id, b, dados(5000, 200), nome: 'Detergente');
      await t.pumpWidget(
        MaterialApp(
          home: CompraPage(store: store, compra: id),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Total: R\$ 20,00'), findsOneWidget);
      await t.tap(find.byTooltip('Próximo corredor'));
      await t.pumpAndSettle();
      expect(find.text('Subtotal do corredor: R\$ 10,00'), findsOneWidget);
      expect(find.text('Total: R\$ 20,00'), findsOneWidget);
      final coca = store.linhasDoCorredor(a).single;
      store.salvarVariacao(
        id,
        a,
        dados(1000, null),
        nome: 'Coca',
        linha: coca.id,
      );
      await t.pumpAndSettle();
      expect(find.text('Total parcial: R\$ 10,00'), findsOneWidget);
      await t.tap(find.text('Sem preço: 1'));
      await t.pumpAndSettle();
      await t.tap(find.text('Coca'));
      await t.pumpAndSettle();
      expect(find.text('Preço unitário (R\$)'), findsOneWidget);
      final preco = find.widgetWithText(TextFormField, 'Preço unitário (R\$)');
      await t.ensureVisible(preco);
      await t.enterText(preco, '0');
      final salvar = find.widgetWithText(FilledButton, 'Salvar');
      await t.ensureVisible(salvar);
      await t.tap(salvar);
      await t.pumpAndSettle();
      expect(find.text('Confirmar gratuidade'), findsOneWidget);
      expect(store.linhasDoCorredor(a).single.precoCentavos, isNull);
      await t.tap(find.text('Confirmar gratuidade'));
      await t.pumpAndSettle();
      expect(find.text('Total: R\$ 10,00'), findsOneWidget);
      expect(store.linhasDoCorredor(a).single.quantidadeMilesimos, 1000);
      expect(store.linhasDoCorredor(a).single.precoCentavos, 0);
      store.definirQuantidade(id, b, store.linhasDoCorredor(b).single.id, 0);
      store.salvarVariacao(
        id,
        a,
        dados(1000, null),
        nome: 'Coca',
        linha: coca.id,
      );
      await t.pumpAndSettle();
      expect(find.text('Total parcial: Aguardando preços'), findsOneWidget);
    },
  );
  testWidgets(
    'Conferência de dois pacotes no fluxo de pendências e correção do peso no modo total',
    (t) async {
      final store = ListasStore.abrir(':memory:')
        ..criarLista('Loja')
        ..adicionarCorredor(1, 'A')
        ..adicionarCorredor(1, 'B');
      addTearDown(store.dispose);
      final compra = store.iniciarCompra(1),
          percurso = store.percursoDaCompra(1);
      store.salvarVariacao(
        compra,
        percurso.first.id,
        dados(2000, null, 'pacote'),
        nome: 'Café',
      );
      store.salvarVariacao(
        compra,
        percurso.last.id,
        dados(1000, null, 'g'),
        nome: 'Batata',
      );
      await t.pumpWidget(
        MaterialApp(
          home: CompraPage(store: store, compra: compra),
        ),
      );
      await t.pumpAndSettle();
      Future<void> tocar(Finder f) async {
        await t.ensureVisible(f);
        await t.tap(f);
        await t.pumpAndSettle();
      }

      Future<void> preencher(String label, String valor) async {
        final campo = find.widgetWithText(TextFormField, label);
        await t.ensureVisible(campo);
        await t.enterText(campo, valor);
        await t.pumpAndSettle();
      }

      final salvar = find.widgetWithText(FilledButton, 'Salvar');
      await tocar(find.text('Sem preço: 2'));
      expect(find.text('Batata'), findsOneWidget);
      await tocar(find.text('Café').last);
      await preencher('Preço unitário (R\$)', '7,29');
      await tocar(salvar);
      expect(find.text('Total parcial: R\$ 14,58'), findsOneWidget);
      await tocar(find.text('Sem preço: 1'));
      await tocar(find.text('Batata').last);
      await preencher('Quantidade', '0');
      await tocar(salvar);
      expect(find.text('Total: R\$ 14,58'), findsOneWidget);
      await tocar(find.byTooltip('Corredor anterior'));
      await tocar(find.byTooltip('Diminuir Café'));
      await tocar(find.byTooltip('Diminuir Café'));
      expect(find.text('Total: R\$ 0,00'), findsOneWidget);
      await tocar(find.byTooltip('Próximo corredor'));
      await tocar(find.byTooltip('Detalhes de Batata'));
      await tocar(find.widgetWithText(ChoiceChip, 'Total da linha'));
      await preencher('Quantidade', '630');
      await preencher('Preço total (R\$)', '28,35');
      expect(find.text('Equivalente a R\$ 45,00/kg'), findsOneWidget);
      await tocar(salvar);
      await tocar(find.byTooltip('Detalhes de Batata'));
      await preencher('Quantidade', '700');
      expect(find.text('Equivalente a R\$ 40,50/kg'), findsOneWidget);
      await tocar(salvar);
      expect(find.text('Total: R\$ 28,35'), findsOneWidget);
    },
  );
}
