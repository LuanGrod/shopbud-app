import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/compra/compra_page.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

void main() {
  test('Preserva unidade e embalagem de uma compra v6 e reabre a unidade cadastrada', () {
    final pasta = Directory.systemTemp.createTempSync();
    addTearDown(() => pasta.deleteSync(recursive: true));
    final caminho = '${pasta.path}/base';
    final anterior = sqlite3.open(caminho);
    anterior.execute(File('test/fixtures/v5.sql').readAsStringSync());
    anterior.execute(File('test/fixtures/v6_variacoes.sql').readAsStringSync());
    anterior.execute(
      "UPDATE linhas_compra SET unidade='Pç', embalagem='12 peças'",
    );
    anterior.execute(
      "INSERT INTO linhas_compra(corredor_id,produto_id,nome,posicao,unidade) VALUES(8,4,'Farinha',3,'Pc')",
    );
    anterior.close();

    final store = ListasStore.abrir(caminho);
    expect(store.unidades().map((u) => u.sigla), [
      'un',
      'pacote',
      'caixa',
      'dúzia',
      'g',
      'kg',
      'ml',
      'L',
      'Pc',
      'Pç',
    ]);
    final linha = store.lerCompraAtual(1)!.linhas.first;
    expect(
      (linha.unidade, linha.embalagem, linha.quantidadeMilesimos),
      ('Pç', '12 peças', 5000),
    );
    expect(store.cadastrarUnidade(' Bandeja ', ' Bdj '), (
      nome: 'Bandeja',
      sigla: 'Bdj',
    ));
    store.dispose();
    final reaberto = ListasStore.abrir(caminho);
    addTearDown(reaberto.dispose);
    expect(reaberto.unidades().last, (nome: 'Bandeja', sigla: 'Bdj'));
    expect(reaberto.lerCompraAtual(1)!.linhas.first, linha);
  });

  test('A migração v7 conserva o cadastro e recupera a grafia da linha', () {
    final pasta = Directory.systemTemp.createTempSync();
    addTearDown(() => pasta.deleteSync(recursive: true));
    final caminho = '${pasta.path}/base';
    final db = sqlite3.open(caminho);
    db.execute(File('test/fixtures/v5.sql').readAsStringSync());
    db.execute(File('test/fixtures/v6_variacoes.sql').readAsStringSync());
    db.execute("""
      CREATE TABLE unidades(id INTEGER PRIMARY KEY, chave TEXT NOT NULL UNIQUE, nome TEXT NOT NULL, sigla TEXT NOT NULL);
      INSERT INTO unidades(chave,nome,sigla) VALUES('mg','Miligrama','mg');
      UPDATE linhas_compra SET unidade='Mg';
      PRAGMA user_version=7;
    """);
    db.close();
    final store = ListasStore.abrir(caminho);
    addTearDown(store.dispose);
    expect(store.unidades(), [
      (nome: 'Miligrama', sigla: 'mg'),
      (nome: 'Mg', sigla: 'Mg'),
    ]);
    expect(store.lerCompraAtual(1)!.linhas.single.unidade, 'Mg');
  });

  test(
    'Rejeita campos vazios e colisões de sigla mantendo as unidades anteriores',
    () {
      final store = ListasStore.abrir(':memory:');
      addTearDown(store.dispose);
      final antes = store.unidades();
      for (final (n, s) in [
        ('   ', 'a'),
        ('Mão', '\t'),
        ('Outros litros', ' L '),
        ('Outro', ' dúzia '),
      ]) {
        expect(
          () => store.cadastrarUnidade(n, s),
          throwsA(isA<CondicaoDaCompra>()),
        );
      }
      expect(store.unidades(), antes);
      store.cadastrarUnidade('Miligrama', 'mg');
      store.cadastrarUnidade('Megagrama', 'Mg');
      expect(store.unidades().skip(antes.length).map((u) => u.sigla), [
        'mg',
        'Mg',
      ]);
    },
  );

  testWidgets(
    'Cadastra bandeja, seleciona no painel reaberto e conserva quantidade ao trocar embalagem',
    (t) async {
      final store = ListasStore.abrir(':memory:')
        ..criarLista('Loja')
        ..adicionarCorredor(1, 'Hortifruti');
      addTearDown(store.dispose);
      final compra = store.iniciarCompra(1);
      await t.pumpWidget(
        MaterialApp(
          home: CompraPage(store: store, compra: compra),
        ),
      );
      await t.pumpAndSettle();
      Future<void> tocar(String nome) async {
        final f = find.text(nome);
        await t.pumpAndSettle();
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      Future<void> preencher(Finder f, String texto) async {
        await t.ensureVisible(f);
        await t.enterText(f, texto);
      }

      await tocar('Adicionar produto');
      await tocar('Unidade');
      await tocar('Cadastrar unidade');
      await tocar('Cadastrar');
      expect(find.text('Informe o nome e a sigla.'), findsOneWidget);
      await preencher(
        find.widgetWithText(TextField, 'Nome da unidade'),
        'Bandeja',
      );
      await preencher(find.widgetWithText(TextField, 'Sigla'), 'bdj');
      await tocar('Cadastrar');
      await tocar('Cancelar');
      await tocar('Adicionar produto');
      await preencher(
        find.widgetWithText(TextFormField, 'Nome do produto'),
        'Morango',
      );
      await tocar('Unidade');
      await tocar('Bandeja · bdj');
      await preencher(find.widgetWithText(TextFormField, 'Quantidade'), '2');
      await preencher(find.widgetWithText(TextFormField, 'Embalagem'), '300 g');
      await tocar('Salvar');
      expect(find.text('2 bdj'), findsOneWidget);
      await tocar('Morango');
      await preencher(find.widgetWithText(TextFormField, 'Embalagem'), '450 g');
      await tocar('Salvar');
      final linha = store.lerCompraAtual(compra)!.linhas.single;
      expect(
        (linha.quantidadeMilesimos, linha.unidade, linha.embalagem),
        (2000, 'bdj', '450 g'),
      );
    },
  );
}
