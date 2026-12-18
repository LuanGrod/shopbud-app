import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/compra/precos.dart';
import 'package:shopbud/compra/variacao_widgets.dart';
import 'package:shopbud/consultas/catalogo_page.dart';
import 'package:shopbud/consultas/referencias.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late ListasStore store;
  late int produto, loja;
  late String caminho;
  setUp(() {
    final pasta = Directory.systemTemp.createTempSync();
    caminho = '${pasta.path}/db';
    addTearDown(() => pasta.deleteSync(recursive: true));
    store = ListasStore.abrir(caminho)..criarLista('Mercado');
    addTearDown(store.dispose);
    loja = store.listas().single.id;
    store.adicionarCorredor(loja, 'Alimentos');
    final corredor = store.corredores(loja).single.id;
    store.criarProdutoNoCorredor(corredor, 'Feijão');
    produto = store.produtosDoCorredor(corredor).single.id;
  });
  ({int compra, int etapa, LinhaCompra linha}) preparar(
    int? valor, {
    String marca = 'Marca',
    String embalagem = '1 kg',
    String unidade = 'pacote',
    int qtd = 2000,
    ModoPreco modo = ModoPreco.unitario,
  }) {
    final compra = store.iniciarCompra(loja);
    final etapa = store.percursoDaCompra(compra).single.id;
    final l = store.linhasDoCorredor(etapa).single;
    store.salvarVariacao(
      compra,
      etapa,
      (
        marca: marca,
        embalagem: embalagem,
        unidade: unidade,
        quantidadeMilesimos: qtd,
        precoCentavos: valor,
        observacao: '',
      ),
      nome: l.nome,
      linha: l.id,
      modo: modo,
      zeroConfirmado: valor == 0,
    );
    return (
      compra: compra,
      etapa: etapa,
      linha: store.linhasDoCorredor(etapa).single,
    );
  }

  void confirmar(int compra) {
    final revisao = store.revisarCaixa(compra)!;
    store.confirmarCompra(revisao, revisao.soma);
  }

  test('Escolhe mínimo exato, empate mais recente e último comparável', () {
    confirmar(preparar(649).compra);
    store.renomearLista(loja, 'Filial B');
    confirmar(preparar(649).compra);
    store.renomearLista(loja, 'Filial C');
    confirmar(preparar(729).compra);
    confirmar(preparar(0, marca: '', embalagem: '500 g').compra);
    confirmar(
      preparar(
        2001,
        marca: 'Peso',
        embalagem: '',
        unidade: 'g',
        qtd: 4000000,
        modo: ModoPreco.total,
      ).compra,
    );
    confirmar(
      preparar(
        1501,
        marca: 'Peso',
        embalagem: '',
        unidade: 'kg',
        qtd: 3000,
        modo: ModoPreco.total,
      ).compra,
    );
    final db = sqlite3.open(caminho);
    for (final (filial, dia) in [
      ('Mercado', 3),
      ('Filial B', 8),
      ('Filial C', 11),
    ]) {
      db.execute('UPDATE compras SET confirmado_em=? WHERE loja=?', [
        DateTime(2026, 9, dia).millisecondsSinceEpoch,
        filial,
      ]);
    }
    db.close();
    final refs = referenciasPorApresentacao(store.comprasDoProduto(produto));
    expect(refs, hasLength(3));
    expect(
      apresentacao('', 'a granel', 'g'),
      isNot(apresentacao('', 'a granel', 'kg')),
    );
    final r = refs[apresentacao('MARCA', '1 kg', 'pacote')]!;
    expect(r.menor.loja, 'Filial B');
    expect(r.ultimo.loja, 'Filial C');
    expect(r.menor.data, DateTime(2026, 9, 8));
    expect(r.ultimo.data, DateTime(2026, 9, 11));
    expect(r.menor.preco.centavos, BigInt.from(649));
    expect(
      refs[apresentacao('', '500 g', 'pacote')]!.menor.preco.centavos,
      BigInt.zero,
    );
    final peso = refs[apresentacao('Peso', '', 'kg')]!;
    expect(peso.menor.preco.compareTo(peso.ultimo.preco), lessThan(0));
    expect(refs[apresentacao('', '500 g', 'Pacote')], isNull);
  });
  testWidgets(
    'Consulta pelo preço sem preencher a compra e atualiza após finalizar',
    (tester) async {
      confirmar(preparar(649).compra);
      final atual = preparar(null);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VariacaoTile(
              store: store,
              compra: atual.compra,
              corredor: atual.etapa,
              linha: atual.linha,
            ),
          ),
        ),
      );
      await tester.tap(find.textContaining('Não informado'));
      await tester.pumpAndSettle();
      final campo = find.widgetWithText(TextFormField, 'Preço unitário (R\$)');
      expect(tester.widget<TextFormField>(campo).initialValue, isEmpty);
      expect(
        find.textContaining('Menor preço · R\$ 6,49/pacote · Mercado'),
        findsOneWidget,
      );
      final embalagem = find.widgetWithText(TextFormField, 'Embalagem');
      await tester.enterText(embalagem, '500 g');
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Ainda sem histórico de preço'),
        findsOneWidget,
      );
      await tester.enterText(embalagem, '1 kg');
      tester.view.viewInsets = const FakeViewPadding(bottom: 480);
      addTearDown(tester.view.resetViewInsets);
      await tester.enterText(campo, '7,29');
      await tester.pumpAndSettle();
      expect(find.textContaining('R\$ 0,80 acima'), findsOneWidget);
      final rodape = find.textContaining('Subtotal · R\$ 14,58');
      expect(rodape, findsOneWidget);
      expect(
        tester.getBottomLeft(rodape).dy,
        lessThanOrEqualTo(
          (tester.view.physicalSize.height - 480) /
              tester.view.devicePixelRatio,
        ),
      );
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.enterText(campo, '5,00');
      await tester.pumpAndSettle();
      expect(find.textContaining('abaixo do menor preço'), findsOneWidget);
      final cancelar = find.text('Cancelar');
      await tester.ensureVisible(cancelar);
      await tester.tap(cancelar);
      await tester.pumpAndSettle();
      expect(store.linhasDoCorredor(atual.etapa).single.precoCentavos, isNull);
      expect(store.comprasDoProduto(produto), hasLength(1));
      store.descartarCompra(atual.compra);
      confirmar(preparar(500).compra);
      await tester.pumpWidget(
        MaterialApp(
          home: DetalheProdutoPage(store: store, produto: produto),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Menor preço · R\$ 5,00'), findsOneWidget);
      expect(find.textContaining('Último preço · R\$ 5,00'), findsOneWidget);
    },
  );
  testWidgets('Permite informar preço manual se a consulta histórica falhar', (
    tester,
  ) async {
    final atual = preparar(null);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VariacaoTile(
            store: store,
            compra: atual.compra,
            corredor: atual.etapa,
            linha: atual.linha,
          ),
        ),
      ),
    );
    final bloqueio = sqlite3.open(caminho);
    try {
      bloqueio.execute('BEGIN EXCLUSIVE');
      await tester.tap(find.textContaining('Não informado'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Referência de preço indisponível'),
        findsOneWidget,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Preço unitário (R\$)'),
        '6,49',
      );
    } finally {
      bloqueio.close();
    }
    final salvar = find.text('Salvar');
    await tester.ensureVisible(salvar);
    await tester.tap(salvar);
    await tester.pumpAndSettle();
    expect(store.linhasDoCorredor(atual.etapa).single.precoCentavos, 649);
  });
  testWidgets(
    'Preserva pago e subtotal parcial de histórico compatível sem preço',
    (tester) async {
      final c = preparar(649);
      confirmar(c.compra);
      final db = sqlite3.open(caminho);
      db.execute(
        'UPDATE linhas_compra SET preco_centavos=NULL, subtotal_centavos=NULL WHERE id=?',
        [c.linha.id],
      );
      db.close();
      expect(store.registroConfirmado(c.compra)!.pago, BigInt.from(1298));
      expect(store.corredoresHistoricos(c.compra).single.parcial, isTrue);
      expect(
        referenciasPorApresentacao(store.comprasDoProduto(produto)),
        isEmpty,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: DetalheProdutoPage(store: store, produto: produto),
        ),
      );
      expect(
        find.textContaining('Valor pago na compra · R\$ 12,98'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Subtotal parcial do produto'),
        findsOneWidget,
      );
      expect(find.textContaining('Não informado'), findsOneWidget);
      final nova = preparar(null);
      expect(store.revisarCaixa(nova.compra)!.completa, isFalse);
    },
  );
}
