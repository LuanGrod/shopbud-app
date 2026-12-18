import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:shopbud/main.dart';

void main() {
  test('Duplica o percurso e mantém as identidades globais dos produtos', () {
    final store = ListasStore.abrir(':memory:')..criarLista('Alabarce');
    addTearDown(store.dispose);
    final origem = store.listas().single.id;
    for (final nome in ['Padaria', 'Bebidas', 'Bebidas']) {
      store.adicionarCorredor(origem, nome);
    }
    final original = store.corredores(origem);
    store.criarProdutoNoCorredor(original[1].id, 'Água');
    store.criarProdutoNoCorredor(original[1].id, 'Água');
    final produtos = store.produtosDoCorredor(original[1].id);
    final id = store.duplicarLista(origem, 'Assaí');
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
    await tester.pumpWidget(MainApp(abrir: () async => store));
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
}
