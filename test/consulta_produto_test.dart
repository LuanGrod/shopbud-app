import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'dart:io';

import 'package:sqlite3/sqlite3.dart';
import 'package:shopbud/listas/telas.dart';
import 'package:shopbud/listas/listas_store.dart';

void main() {
  testWidgets(
    'Busca por quatro campos, corrige catálogo e conserva o histórico',
    (tester) async {
      final pasta = Directory.systemTemp.createTempSync();
      addTearDown(() => pasta.deleteSync(recursive: true));
      final caminho = '${pasta.path}/teste.sqlite';
      final s = ListasStore.abrir(caminho);
      s.criarLista('Assaí');
      final loja = s.listas().single.id;
      s.adicionarCorredor(loja, 'Massas');
      final corredor = s.corredores(loja).single.id;
      s.criarProdutoNoCorredor(corredor, 'Macarrão');
      final id = s.produtosDoCorredor(corredor).single.id;
      s.criarProdutoNoCorredor(corredor, 'Macarrão');
      final homonimo = s.produtosDoCorredor(corredor).last.id;
      s.criarProdutoNoCorredor(corredor, 'Água 2 L');
      for (final marcas in [
        ['Nestlé', 'Outra marca'],
        ['Nestlé'],
      ]) {
        final compra = s.iniciarCompra(loja);
        final etapa = s.percursoDaCompra(compra).single.id;
        for (final marca in marcas) {
          s.salvarVariacao(
            compra,
            etapa,
            (
              marca: marca,
              quantidadeMilesimos: 1000,
              unidade: 'un',
              embalagem: '500 g',
              precoCentavos: 250,
              observacao: 'Edição   especial',
            ),
            nome: 'Macarrão',
            produto: id,
          );
        }
        s.confirmarCompra(
          s.revisarCaixa(compra)!,
          BigInt.from(250 * marcas.length),
        );
      }
      expect(s.buscarProdutos('assai').map((p) => p.id).toSet(), hasLength(3));
      expect(s.buscarProdutos('agua 2l').single.nome, 'Água 2 L');
      expect(s.buscarProdutos('EDICAO-esp').single.id, id);
      expect(s.buscarProdutos('nestle').single.id, id);
      expect(s.comprasDoProduto(homonimo), isEmpty);
      expect(s.comprasDoProduto(id).map((c) => c.itens.length), [1, 2]);
      s.excluirLista(loja);
      expect(s.buscarProdutos('assai').single.id, id);
      await tester.pumpWidget(MaterialApp(home: ListasPage(store: s)));
      await tester.tap(find.byTooltip('Produtos'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'macarrao');
      await tester.pumpAndSettle();
      expect(find.text('Cadastro $homonimo'), findsOneWidget);
      await tester.tap(find.text('Cadastro $id'));
      await tester.pumpAndSettle();
      expect(find.text('2 compras'), findsOneWidget);
      expect(find.text('Assaí'), findsWidgets);
      expect(find.text('Preço por un · R\$ 2,50'), findsWidgets);
      await tester.tap(find.byTooltip('Corrigir nome'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Massa parafuso');
      final concorrente = sqlite3.open(caminho);
      try {
        concorrente.execute('BEGIN IMMEDIATE');
        await tester.tap(find.text('Salvar'));
        await tester.pumpAndSettle();
        expect(find.text('Falha ao salvar. Tente novamente.'), findsOneWidget);
        expect(s.produtoPorId(id)?.nome, 'Macarrão');
      } finally {
        concorrente.close();
      }
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();
      expect(find.text('Massa parafuso'), findsOneWidget);
      expect(s.buscarProdutos('parafuso').single.id, id);
      expect(s.buscarProdutos('macarrao').map((p) => p.id).toSet(), {
        id,
        homonimo,
      });
      expect(s.comprasDoProduto(id).first.itens.single.linha.nome, 'Macarrão');
      expect(s.produtoPorId(homonimo)?.nome, 'Macarrão');
      await tester.pageBack();
      await tester.pumpAndSettle();
      final busca = tester.widget<EditableText>(find.byType(EditableText));
      expect(busca.controller.text, 'macarrao');
      expect(busca.focusNode.hasFocus, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
      s.dispose();
      final reaberto = ListasStore.abrir(caminho);
      addTearDown(reaberto.dispose);
      expect(reaberto.produtoPorId(id)?.nome, 'Massa parafuso');
      expect(
        reaberto.comprasDoProduto(id).first.itens.single.linha.nome,
        'Macarrão',
      );
    },
  );
}
