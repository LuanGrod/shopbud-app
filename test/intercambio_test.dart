import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:shopbud/listas/modelo_arquivo.dart';
import 'package:shopbud/listas/transferir_modelo.dart';

void main() {
  late ListasStore store;
  setUp(() => store = ListasStore.abrir(':memory:'));
  tearDown(() => store.dispose());

  final arquivo = ModeloArquivo(
    'Alabarce',
    ['Coca-Cola 2L', 'Coca Cola 2 L'],
    [
      (nome: 'Vazio', posicao: 0, vinculos: []),
      (nome: 'Bebidas', posicao: 2, vinculos: [(produto: 0, posicao: 3)]),
      (
        nome: 'Oferta',
        posicao: 7,
        vinculos: [(produto: 1, posicao: 1), (produto: 0, posicao: 2)],
      ),
    ],
  );
  test(
    'Exportação e reimportação preservam posições, identidade e independência',
    () {
      final original = store.importarModelo(arquivo, 'Alabarce', {});
      final bytes = store.exportarModelo(original).codificar();
      final importado = ModeloArquivo.ler(bytes);
      final id = store.correspondencias('Coca Cola 2L').first.id;
      final copia = store.importarModelo(importado, 'Alabarce', {
        0: (origem: OrigemProduto.catalogo, id: id),
        1: criarDistinto,
      });
      expect(store.listas().length, 2);
      expect(store.exportarModelo(copia).codificar(), bytes);
      expect(
        store.produtosDoCorredor(store.corredores(copia)[1].id).single.id,
        id,
      );
      store.renomearLista(copia, 'Assaí');
      store.moverCorredor(copia, 0, 2);
      expect(store.exportarModelo(original).codificar(), bytes);
    },
  );
  test('Rejeita versão, posição, vínculo e arquivo truncado', () {
    final json = jsonDecode(arquivo.codificar());
    expect(() => ModeloArquivo.ler('{'), throwsFormatException);
    json['versao'] = 2;
    expect(() => ModeloArquivo.ler(jsonEncode(json)), throwsFormatException);
    json['versao'] = 1;
    json['corredores'].last['posicao'] = 0;
    expect(() => ModeloArquivo.ler(jsonEncode(json)), throwsFormatException);
    json['corredores'].last['posicao'] = 7;
    json['corredores'].last['vinculos'].last['produto'] = 9;
    expect(() => ModeloArquivo.ler(jsonEncode(json)), throwsFormatException);
    expect(store.listas(), isEmpty);
  });
  test('Escolha conflitante no último corredor desfaz todas as escritas', () {
    expect(
      () => store.importarModelo(arquivo, 'Loja', {
        1: (origem: OrigemProduto.arquivo, id: 0),
      }),
      throwsFormatException,
    );
    expect(store.listas(), isEmpty);
    expect(store.correspondencias('Coca Cola 2L'), isEmpty);
  });
  test(
    'Reutiliza identidade de uma entrada anterior quando a pessoa confirma',
    () {
      final modelo = ModeloArquivo('Loja', arquivo.produtos, [
        arquivo.corredores[1],
        (nome: 'Oferta', posicao: 7, vinculos: [(produto: 1, posicao: 1)]),
      ]);
      final id = store.importarModelo(modelo, 'Loja', {
        1: (origem: OrigemProduto.arquivo, id: 0),
      });
      final compra = store.corredores(id);
      expect(
        store.produtosDoCorredor(compra.first.id),
        store.produtosDoCorredor(compra.last.id),
      );
      expect(store.correspondencias('Coca Cola 2L').length, 1);
    },
  );
  test('Mantém o percurso editável mesmo na posição máxima de SQLite', () {
    const ultima = 0x7fffffffffffffff;
    final antigo = ModeloArquivo(
      'Loja',
      ['Zebra'],
      [
        (
          nome: 'Primeiro',
          posicao: ultima,
          vinculos: [(produto: 0, posicao: ultima)],
        ),
      ],
    );
    final id = store.importarModelo(antigo, 'Loja', {});
    store.adicionarCorredor(id, 'Segundo');
    store.criarProdutoNoCorredor(store.corredores(id).first.id, 'Arroz');
    final exportado = store.exportarModelo(id);
    expect(exportado.produtos, ['Zebra', 'Arroz']);
    expect(exportado.corredores.map((c) => c.posicao), [0, 1]);
    expect(exportado.corredores.first.vinculos.map((v) => v.posicao), [0, 1]);
  });
  testWidgets('Prévia e corredor salvo mostram a mesma ordem alfabética', (
    t,
  ) async {
    final modelo = ModeloArquivo(
      'Mercado',
      ['Zebra', 'Arroz'],
      [
        (
          nome: 'Grãos',
          posicao: 0,
          vinculos: [(produto: 0, posicao: 0), (produto: 1, posicao: 1)],
        ),
      ],
    );
    await t.pumpWidget(
      MaterialApp(
        home: PreviaModelo(store: store, modelo: modelo),
      ),
    );
    expect(find.text('Arroz, Zebra'), findsOneWidget);
    await t.tap(find.text('Confirmar importação'));
    await t.pumpAndSettle();
    final corredor = store.corredores(store.listas().single.id).single;
    expect(store.produtosDoCorredor(corredor.id).map((p) => p.nome), [
      'Arroz',
      'Zebra',
    ]);
  });
  testWidgets('Prévia mostra corredores, exige decisão e admite cancelar', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => PreviaModelo(store: store, modelo: arquivo),
                ),
              ),
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Abrir'));
    await t.pumpAndSettle();
    expect(find.text('Corredor vazio'), findsOneWidget);
    await t.tap(find.text('Confirmar importação'));
    await t.pumpAndSettle();
    expect(
      find.text('Informe a loja e confirme as correspondências.'),
      findsOneWidget,
    );
    await t.tap(find.text('Cancelar'));
    await t.pumpAndSettle();
    expect(store.listas(), isEmpty);
  });
}
