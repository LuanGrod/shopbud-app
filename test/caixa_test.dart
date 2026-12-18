import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/compra/compra_page.dart';
import 'package:shopbud/compra/decimal.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:sqlite3/sqlite3.dart';

({int compra, int etapa, int lista}) preparar(ListasStore s) {
  s.criarLista('Filial Centro');
  final lista = s.listas().single.id;
  s.adicionarCorredor(lista, 'Massas');
  s.criarProdutoNoCorredor(s.corredores(lista).single.id, 'Macarrão');
  final compra = s.iniciarCompra(lista),
      etapa = s.percursoDaCompra(compra).single.id;
  return (compra: compra, etapa: etapa, lista: lista);
}

DetalhesVariacao dados(String marca, int? preco) => (
  marca: marca,
  precoCentavos: preco,
  quantidadeMilesimos: 1000,
  unidade: 'un',
  embalagem: '500 g',
  observacao: 'Teste',
);

void main() {
  test(
    'Fecha uma vez em duas conexões; falha restaura a ativa e as pendências',
    () {
      final dir = Directory.systemTemp.createTempSync();
      addTearDown(() => dir.deleteSync(recursive: true));
      final path = '${dir.path}/base';
      final s = ListasStore.abrir(path);
      addTearDown(s.dispose);
      final outro = ListasStore.abrir(path);
      addTearDown(outro.dispose);
      final f = preparar(s);
      RevisaoCaixa revisar() => s.revisarCaixa(f.compra)!;
      final base = revisar().itens.single.linha;
      expect(
        () => s.confirmarCompra(revisar(), BigInt.zero),
        throwsA(isA<CondicaoDaCompra>()),
      );
      for (final (marca, preco) in [('Renata', 1000), ('Dona Benta', null)]) {
        s.salvarVariacao(
          f.compra,
          f.etapa,
          dados(marca, preco),
          nome: base.nome,
          produto: base.produtoId,
        );
      }
      expect(revisar().ausentes, 1);
      expect(
        () => s.confirmarCompra(revisar(), BigInt.from(1000)),
        throwsA(isA<CondicaoDaCompra>()),
      );
      final ultima = revisar().itens.last.linha;
      s.salvarVariacao(
        f.compra,
        f.etapa,
        dados(ultima.marca, 1000),
        nome: base.nome,
        linha: ultima.id,
      );
      final vista = revisar(), concorrente = outro.revisarCaixa(f.compra)!;
      expect(
        () => s.confirmarCompra(vista, BigInt.from(1900)),
        throwsA(isA<CondicaoDaCompra>()),
      );
      final db = sqlite3.open(path);
      addTearDown(db.close);
      db.execute(
        "CREATE TRIGGER falhar BEFORE UPDATE OF estado ON compras BEGIN SELECT RAISE(ABORT,'falha teste'); END",
      );
      expect(
        () => s.confirmarCompra(vista, BigInt.from(2000)),
        throwsA(isA<SqliteException>()),
      );
      expect(revisar().itens.length, 3);
      expect(
        db.select(
          'SELECT subtotal_centavos FROM linhas_compra WHERE subtotal_centavos IS NOT NULL',
        ),
        isEmpty,
      );
      db.execute('DROP TRIGGER falhar');
      final registro = s.confirmarCompra(
        vista,
        BigInt.from(1900),
        diferencaConfirmada: true,
      );
      expect(registro.soma, BigInt.from(2000));
      expect(registro.pago, BigInt.from(1900));
      expect(outro.confirmarCompra(concorrente, BigInt.from(2000)), registro);
      expect(s.compraAtiva(), isNull);
      expect(s.linhasDoCorredor(f.etapa).map((l) => l.marca), [
        'Renata',
        'Dona Benta',
      ]);
      final nova = s.iniciarCompra(f.lista);
      final zerada = s.lerCompraAtual(nova)!.linhas.single;
      expect(zerada.quantidadeMilesimos, 0);
      expect(zerada.precoCentavos, isNull);
      s.descartarCompra(nova);
      s.excluirLista(f.lista);
      expect(s.registroConfirmado(f.compra), registro);
      expect(
        () => s.descartarCompra(f.compra),
        throwsA(isA<CondicaoDaCompra>()),
      );
      expect(
        () => s.definirQuantidade(f.compra, f.etapa, ultima.id, 0),
        throwsA(isA<CondicaoDaCompra>()),
      );
      final reaberto = ListasStore.abrir(path);
      addTearDown(reaberto.dispose);
      expect(reaberto.registroConfirmado(f.compra), registro);
      expect(
        db.select("SELECT id FROM compras WHERE estado='finalizada'"),
        hasLength(1),
      );
    },
  );

  test(
    'Não confirma dados alterados após ler a revisão, mesmo com soma igual',
    () {
      final s = ListasStore.abrir(':memory:');
      addTearDown(s.dispose);
      final f = preparar(s);
      final linha = s.linhasDoCorredor(f.etapa).single;
      void salvar(String marca) => s.salvarVariacao(
        f.compra,
        f.etapa,
        dados(marca, 100),
        nome: linha.nome,
        linha: linha.id,
      );
      salvar('Renata');
      final antiga = s.revisarCaixa(f.compra)!;
      salvar('Outra');
      expect(
        () => s.confirmarCompra(antiga, BigInt.from(100)),
        throwsA(isA<CondicaoDaCompra>()),
      );
      expect(s.compraAtiva()?.id, f.compra);
    },
  );

  test('Lê o valor pago além da faixa de um preço individual', () {
    expect(
      lerTotalEmCentavos('99999999999999999,99'),
      BigInt.parse('9999999999999999999'),
    );
    expect(lerTotalEmCentavos('0,123'), isNull);
  });

  testWidgets(
    'Revisão bloqueia falta de preço e confirma explicitamente soma e pago',
    (t) async {
      final s = ListasStore.abrir(':memory:');
      addTearDown(s.dispose);
      final f = preparar(s);
      final linha = s.linhasDoCorredor(f.etapa).single;
      s.definirQuantidade(f.compra, f.etapa, linha.id, 1000);
      await t.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (ctx) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push(
                  ctx,
                  MaterialPageRoute<void>(
                    builder: (_) => CompraPage(store: s, compra: f.compra),
                  ),
                ),
                child: const Text('Retomar ensaio'),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Retomar ensaio'));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Revisar no caixa'));
      await t.pumpAndSettle();
      expect(find.textContaining('Não informado'), findsOneWidget);
      expect(
        t
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Finalizar compra'),
            )
            .onPressed,
        isNull,
      );
      await t.enterText(find.byType(TextField), '19,00');
      await t.pumpAndSettle();
      await t.tap(find.text('Macarrão'));
      await t.pumpAndSettle();
      final campo = find.widgetWithText(TextFormField, 'Preço unitário (R\$)');
      await t.ensureVisible(campo);
      await t.enterText(campo, '20,00');
      await t.ensureVisible(find.text('Salvar'));
      await t.tap(find.text('Salvar'));
      await t.pumpAndSettle();
      expect(
        t.widget<TextField>(find.byType(TextField)).controller?.text,
        '19,00',
      );
      expect(
        find.bySemanticsLabel('Soma dos itens: 20 reais e 0 centavos'),
        findsOneWidget,
      );
      await t.tap(find.text('Finalizar compra'));
      await t.pumpAndSettle();
      expect(find.textContaining('O valor pago difere'), findsOneWidget);
      await t.tap(find.text('Confirmar valor pago e compra'));
      await t.pumpAndSettle();
      expect(find.text('Retomar ensaio'), findsOneWidget);
      expect(s.registroConfirmado(f.compra)?.pago, BigInt.from(1900));
    },
  );
}
