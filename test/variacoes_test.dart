import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/compra/compra_page.dart';
import 'package:shopbud/compra/decimal.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

void main() {
  test(
    'Migra a quantidade inteira da compra v5 para milésimos sem trocar a linha',
    () {
      final pasta = Directory.systemTemp.createTempSync();
      addTearDown(() => pasta.deleteSync(recursive: true));
      final arquivo = '${pasta.path}/base';
      final db = sqlite3.open(arquivo);
      db.execute("""CREATE TABLE preferencias(id INTEGER PRIMARY KEY,tema TEXT,tutorial_visto INTEGER); INSERT INTO preferencias VALUES(1,'sistema',1);
    CREATE TABLE percurso_compra(id INTEGER PRIMARY KEY); INSERT INTO percurso_compra VALUES(8);
    CREATE TABLE linhas_compra(id INTEGER PRIMARY KEY,corredor_id INTEGER,produto_id INTEGER,nome TEXT,posicao INTEGER,quantidade INTEGER,preco_centavos INTEGER);
    INSERT INTO linhas_compra VALUES (17,8,4,'Farinha',2,5,1299);
    PRAGMA user_version=5;""");
      db.close();
      final store = ListasStore.abrir(arquivo);
      addTearDown(store.dispose);
      final linha = store.linhasDoCorredor(8).single;
      expect(
        (
          linha.id,
          linha.quantidadeMilesimos,
          linha.precoCentavos,
          linha.unidade,
        ),
        (17, 5000, 1299, 'un'),
      );
    },
  );

  test(
    'Reabre duas marcas independentes no corredor atual e remove uma só',
    () {
      final pasta = Directory.systemTemp.createTempSync();
      addTearDown(() => pasta.deleteSync(recursive: true));
      final base = '${pasta.path}/base';
      final store = ListasStore.abrir(base)
        ..criarLista('Loja')
        ..adicionarCorredor(1, 'Entrada')
        ..adicionarCorredor(1, 'Massas');
      final compra = store.iniciarCompra(1);
      final etapa = store.percursoDaCompra(compra).last.id;
      store.visitarCorredor(compra, etapa);
      DetalhesVariacao dados(String marca, int qtd, int? preco) => (
        marca: marca,
        unidade: 'kg',
        embalagem: 'Pacote de 1 kg',
        quantidadeMilesimos: qtd,
        precoCentavos: preco,
        observacao: 'Sem glúten',
      );
      store.salvarVariacao(
        compra,
        etapa,
        dados('Renata', 630, 2835),
        nome: 'Macarrão',
      );
      final idProduto = store.linhasDoCorredor(etapa).single.produtoId;
      store.salvarVariacao(
        compra,
        etapa,
        dados('Dona Benta', 0, null),
        nome: 'Macarrão',
        produto: idProduto,
      );
      store.dispose();
      final reaberto = ListasStore.abrir(base);
      addTearDown(reaberto.dispose);
      expect(reaberto.compraAtiva()?.posicaoAtual, 1);
      final linhas = reaberto.lerCompraAtual(compra)!.linhas;
      expect(linhas.map((l) => l.marca), ['Renata', 'Dona Benta']);
      expect(linhas.first.quantidadeMilesimos, 630);
      expect(linhas.first.unidade, 'kg');
      expect(linhas.first.embalagem, 'Pacote de 1 kg');
      expect(linhas.first.observacao, 'Sem glúten');
      expect(linhas.first.precoCentavos, 2835);
      reaberto.removerVariacao(compra, etapa, linhas.first.id);
      expect(reaberto.linhasDoCorredor(etapa).single, linhas.last);
      expect(
        reaberto.produtosDoCorredor(reaberto.corredores(1).last.id),
        isEmpty,
      );
      final nova = reaberto.iniciarCompra(1, substituir: compra);
      expect(
        () => reaberto.removerVariacao(compra, etapa, linhas.last.id),
        throwsA(isA<CondicaoDaCompra>()),
      );
      expect(reaberto.compraAtiva()?.id, nova);
    },
  );

  testWidgets('Controla quantidade e abre detalhes pelo nome e reticências', (
    t,
  ) async {
    final s = ListasStore.abrir(':memory:')
      ..criarLista('Mercado')
      ..adicionarCorredor(1, 'Massas');
    addTearDown(s.dispose);
    s.criarProdutoNoCorredor(s.corredores(1).single.id, 'Macarrão');
    final compra = s.iniciarCompra(1);
    await t.pumpWidget(
      MaterialApp(
        home: CompraPage(store: s, compra: compra),
      ),
    );
    await t.pumpAndSettle();
    Future<void> tocar(Finder f) async {
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tocar(find.byTooltip('Aumentar Macarrão'));
    await tocar(find.byTooltip('Aumentar Macarrão'));
    await tocar(find.text('2 un'));
    await t.enterText(find.byType(TextFormField), '-1');
    await tocar(find.text('Salvar'));
    expect(s.lerCompraAtual(compra)!.linhas.single.quantidadeMilesimos, 2000);
    await t.enterText(find.byType(TextFormField), '5');
    await tocar(find.text('Salvar'));
    await tocar(find.text('5 un'));
    await t.enterText(find.byType(TextFormField), '0');
    await tocar(find.text('Salvar'));
    await tocar(find.text('Macarrão'));
    expect(find.text('Embalagem'), findsOneWidget);
    await tocar(find.text('Cancelar'));
    await tocar(find.byTooltip('Detalhes de Macarrão'));
    await tocar(find.text('Adicionar outra marca ou embalagem'));
    await tocar(find.text('Salvar'));
    final linhas = s.lerCompraAtual(compra)!.linhas;
    expect(linhas.map((l) => l.quantidadeMilesimos), [0, 1000]);
    expect(linhas.first.produtoId, linhas.last.produtoId);
  });

  test('Lê quantidade fracionada e dinheiro com precisão decimal', () {
    expect(lerDecimalEscalado('0,630', 3), 630);
    expect(lerDecimalEscalado('28,35', 2), 2835);
    for (final v in [
      '-1',
      '1e6',
      '0,1234',
      '',
      '1..2',
      '9999999999999999999999',
    ]) {
      expect(lerDecimalEscalado(v, 3), isNull);
    }
    expect(exibirDecimal(630, 3), '0,63');
  });
}
