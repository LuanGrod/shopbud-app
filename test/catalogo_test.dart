import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:shopbud/main.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

void main() {
  test('Migra um percurso v1 com corredores vazios e mantém os produtos ao reabrir', () {
    final pasta = Directory.systemTemp.createTempSync('shopbud-migracao-');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final arquivo = '${pasta.path}/listas.sqlite';
    final anterior = sqlite3.open(arquivo);
    anterior.execute('''
      CREATE TABLE listas(id INTEGER PRIMARY KEY, nome TEXT NOT NULL CHECK(trim(nome) <> ''));
      CREATE TABLE corredores(id INTEGER PRIMARY KEY, lista_id INTEGER NOT NULL REFERENCES listas(id) ON DELETE CASCADE,
        nome TEXT NOT NULL CHECK(trim(nome) <> ''), posicao INTEGER NOT NULL, UNIQUE(lista_id, posicao));
      INSERT INTO listas VALUES(6, 'Filial');
      INSERT INTO corredores VALUES(13, 6, 'Limpeza', 1), (28, 6, 'Padaria', 0);
      PRAGMA user_version = 1;
    ''');
    anterior.close();
    final migrado = ListasStore.abrir(arquivo);
    expect(migrado.corredores(6).map((c) => c.id), [28, 13]);
    expect(migrado.produtosDoCorredor(28), isEmpty);
    migrado.criarProdutoNoCorredor(13, 'Sabão');
    migrado.dispose();
    final reaberto = ListasStore.abrir(arquivo);
    addTearDown(reaberto.dispose);
    expect(reaberto.listaPorId(6)?.nome, 'Filial');
    expect(reaberto.produtosDoCorredor(13).single.nome, 'Sabão');
    expect(reaberto.produtosDoCorredor(28), isEmpty);
  });

  test(
    'Mover e remover alteram somente o vínculo local e preservam a identidade',
    () {
      final store = ListasStore.abrir(':memory:');
      addTearDown(store.dispose);
      store.criarLista('Filial A');
      store.criarLista('Filial B');
      final filialA = store.listas().first.id;
      final filialB = store.listas().last.id;
      store.adicionarCorredor(filialA, 'Entrada');
      store.adicionarCorredor(filialA, 'Bebidas');
      store.adicionarCorredor(filialB, 'Águas');
      final entrada = store.corredores(filialA).first.id;
      final bebidas = store.corredores(filialA).last.id;
      final outraFilial = store.corredores(filialB).single.id;
      store.criarProdutoNoCorredor(entrada, 'Sabão');
      store.criarProdutoNoCorredor(entrada, 'Água');
      expect(store.produtosDoCorredor(entrada).map((p) => p.nome), [
        'Água',
        'Sabão',
      ]);
      final agua = store.correspondencias('a\u0301gua').single;
      store.vincularProduto(outraFilial, agua.id);
      expect(store.destinosDoVinculo(entrada, agua.id).single.id, bebidas);
      store.moverVinculo(entrada, bebidas, agua.id);
      expect(store.produtosDoCorredor(entrada).single.nome, 'Sabão');
      expect(store.produtosDoCorredor(bebidas).single, agua);
      store.removerVinculo(bebidas, agua.id);
      expect(store.produtosDoCorredor(bebidas), isEmpty);
      expect(store.produtosDoCorredor(outraFilial).single, agua);
      store.excluirLista(filialB);
      expect(store.correspondencias('AGUA').single, agua);
    },
  );

  testWidgets(
    'Só vincula correspondências escolhidas e aceita nomes semelhantes distintos',
    (tester) async {
      final store = ListasStore.abrir(':memory:')..criarLista('Alabarce');
      final filial = store.listas().single;
      store.adicionarCorredor(filial.id, 'Bebidas');
      final corredor = store.corredores(filial.id).single;

      Future<void> tocar(Finder alvo) async {
        await tester.tap(alvo);
        await tester.pumpAndSettle();
      }

      Future<void> digitar(String nome) async {
        await tocar(find.text('Adicionar produto'));
        await tester.enterText(find.byType(TextField), nome);
        await tester.pumpAndSettle();
      }

      await tester.pumpWidget(MainApp(abrir: () async => store));
      await tester.pumpAndSettle();
      await tocar(find.text(filial.nome));
      await tocar(find.text(corredor.nome));
      await digitar('Coca-Cola 2L');
      await tocar(find.text('Adicionar'));
      final original = store.produtosDoCorredor(corredor.id).single;
      store.removerVinculo(corredor.id, original.id);
      await tester.pumpAndSettle();

      await digitar('coca  cola 2 L');
      await tocar(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Coca-Cola 2L'),
        ),
      );
      expect(store.produtosDoCorredor(corredor.id).single, original);
      await digitar('Coca Cola 2 L');
      await tocar(find.text('Criar produto distinto'));
      expect(store.correspondencias(original.nome), hasLength(2));
      expect(store.produtosDoCorredor(corredor.id).map((p) => p.nome), [
        'Coca-Cola 2L',
        'Coca Cola 2 L',
      ]);
      for (final outro in [
        'Coca-Cola 3L',
        'Coca-Cola Zero 2 L',
        'Coca-Cola tradicional 2L',
      ]) {
        await digitar(outro);
        expect(find.text('Usar um produto do catálogo'), findsNothing);
        await tocar(find.text('Cancelar'));
      }
      store.adicionarCorredor(filial.id, 'Entrada');
      await tester.pumpAndSettle();
      await tocar(find.byTooltip('Opções de Coca-Cola 2L'));
      await tocar(find.text('Mover para outro corredor'));
      await tocar(find.text('Entrada'));
      final destino = store.corredores(filial.id).last;
      expect(store.produtosDoCorredor(destino.id).single, original);
      await tocar(find.byTooltip('Opções de Coca Cola 2 L'));
      await tocar(find.text('Remover deste corredor'));
      expect(store.produtosDoCorredor(corredor.id), isEmpty);
      expect(store.correspondencias(original.nome), hasLength(2));
    },
  );
}
