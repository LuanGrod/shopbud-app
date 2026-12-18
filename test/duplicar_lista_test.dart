import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:shopbud/main.dart';

void main() {
  test('Duplica o percurso e mantém as identidades globais dos produtos', () {
    final pasta = Directory.systemTemp.createTempSync('shopbud-copia-');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final caminho = '${pasta.path}/listas.sqlite';
    var store = ListasStore.abrir(caminho)..criarLista('Alabarce');
    addTearDown(() => store.dispose());
    final origem = store.listas().single.id;
    for (final nome in ['Padaria', 'Bebidas', 'Bebidas']) {
      store.adicionarCorredor(origem, nome);
    }
    final original = store.corredores(origem);
    store.criarProdutoNoCorredor(original[1].id, 'Água');
    store.criarProdutoNoCorredor(original[1].id, 'Água');
    final produtos = store.produtosDoCorredor(original[1].id);
    final id = store.duplicarLista(origem, 'Assaí')!;
    final copia = store.corredores(id);
    expect(copia.map((c) => c.nome), original.map((c) => c.nome));
    expect(
      copia
          .map((c) => c.id)
          .toSet()
          .intersection(original.map((c) => c.id).toSet()),
      isEmpty,
    );
    expect(store.produtosDoCorredor(copia[1].id), produtos);
    expect(store.produtosDoCorredor(copia[2].id), isEmpty);
    store.moverCorredor(id, 1, 0);
    store.moverVinculo(copia[1].id, copia[0].id, produtos.first.id);
    store.dispose();
    store = ListasStore.abrir(caminho);
    expect(store.corredores(id), [copia[1], copia[0], copia[2]]);
    expect(store.corredores(origem), original);
    expect(store.produtosDoCorredor(original[1].id), produtos);
    expect(store.produtosDoCorredor(original[0].id), isEmpty);
    expect(store.produtosDoCorredor(copia[0].id), [produtos.first]);
    expect(store.produtosDoCorredor(copia[1].id), [produtos.last]);
  });

  testWidgets('Exige um nome e abre o novo percurso após duplicar', (
    tester,
  ) async {
    final store = ListasStore.abrir(':memory:')..criarLista('Alabarce');
    await tester.pumpWidget(
      MainApp(abrir: () async => store..concluirTutorial()),
    );
    await tester.pumpAndSettle();
    Future<void> tocar(Finder item) async {
      await tester.tap(item);
      await tester.pumpAndSettle();
    }

    await tocar(find.text('Alabarce'));
    await tocar(find.byTooltip('Opções da lista'));
    await tocar(find.text('Duplicar lista'));
    await tocar(find.text('Salvar'));
    expect(find.text('Informe um nome.'), findsOneWidget);
    expect(store.listas(), hasLength(1));
    await tester.enterText(find.byType(TextField), 'Assaí');
    await tocar(find.text('Salvar'));
    expect(find.text('Assaí'), findsOneWidget);
    expect(find.text('Nenhum corredor nesta lista.'), findsOneWidget);
    await tocar(find.byType(BackButton));
    expect(find.text('Alabarce'), findsOneWidget);
    expect(find.text('Assaí'), findsOneWidget);
  });
  testWidgets('Volta às listas se a origem desaparecer durante a duplicação', (
    tester,
  ) async {
    final store = ListasStore.abrir(':memory:')..criarLista('Alabarce');
    await tester.pumpWidget(
      MainApp(abrir: () async => store..concluirTutorial()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alabarce'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Opções da lista'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duplicar lista'));
    await tester.pumpAndSettle();
    store.excluirLista(store.listas().single.id);
    await tester.enterText(find.byType(TextField), 'Assaí');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('A lista de origem foi excluída.'), findsOneWidget);
    expect(find.text('Minhas listas'), findsOneWidget);
    expect(store.listas(), isEmpty);
  });
}
