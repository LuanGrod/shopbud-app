import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/caixa/revisao_page.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:sqlite3/sqlite3.dart';

import 'caixa_test.dart' show preparar, dados;

void main() {
  test('Incorpora apenas a seleção na filial e corredor de origem mesmo após reordenação', () {
    final s = ListasStore.abrir(':memory:');
    addTearDown(s.dispose);
    final f = preparar(s);
    final anterior = s.corredores(f.lista).single;
    s.adicionarCorredor(f.lista, 'Massas');
    s.moverCorredor(f.lista, 0, 1);
    s.renomearLista(f.lista, 'Outra grafia');
    for (final nome in ['Molho', 'Queijo']) {
      s.salvarVariacao(f.compra, f.etapa, dados('A', 100), nome: nome);
    }
    final rev = s.revisarCaixa(f.compra)!;
    final chave = rev.novos.firstWhere((n) => n.nome == 'Queijo').chave;
    final resultado = s.confirmarCompra(
      rev,
      rev.soma,
      modelo: (
        destino: DestinoDoModelo.incorporar,
        selecionados: {chave},
        loja: '',
      ),
    );
    expect(s.confirmarCompra(rev, rev.soma), resultado);
    expect(resultado.loja, 'Filial Centro');
    expect(s.produtosDoCorredor(anterior.id).map((p) => p.nome), [
      'Macarrão',
      'Queijo',
    ]);
    expect(s.produtosDoCorredor(s.corredores(f.lista).first.id), isEmpty);
  });

  test('Origem excluída permite criar modelo dos positivos, sem duplicar marcas ou herdar quantidades', () {
    final s = ListasStore.abrir(':memory:');
    addTearDown(s.dispose);
    final f = preparar(s);
    s.salvarVariacao(f.compra, f.etapa, dados('A', 100), nome: 'Molho');
    final p = s.correspondencias('Molho').single;
    s.salvarVariacao(
      f.compra,
      f.etapa,
      dados('B', 200),
      nome: 'Molho',
      produto: p.id,
    );
    s.excluirLista(f.lista);
    s.criarLista('Filial Centro');
    final rev = s.revisarCaixa(f.compra)!;
    expect(rev.novos, isEmpty);
    const escolha = (
      destino: DestinoDoModelo.criar,
      selecionados: <ChaveDeVinculo>{},
      loja: 'Nova filial',
    );
    final reg = s.confirmarCompra(rev, rev.soma, modelo: escolha);
    expect(s.confirmarCompra(rev, rev.soma, modelo: escolha), reg);
    expect(s.listas().map((l) => l.nome), ['Filial Centro', 'Nova filial']);
    expect(s.corredores(s.listas().first.id), isEmpty);
    final nova = s.listas().last.id;
    expect(s.produtosDoCorredor(s.corredores(nova).single.id), [p]);
    final compra = s.iniciarCompra(nova);
    final linha = s
        .linhasDoCorredor(s.percursoDaCompra(compra).single.id)
        .single;
    expect(linha.quantidadeMilesimos, 0);
    expect(linha.precoCentavos, isNull);
    expect(linha.marca, isEmpty);
  });
  test('Falha ao confirmar desfaz a nova lista, permite retomar e preservar a origem', () {
    final pasta = Directory.systemTemp.createTempSync();
    addTearDown(() => pasta.deleteSync(recursive: true));
    final path = '${pasta.path}/base';
    final s = ListasStore.abrir(path);
    addTearDown(s.dispose);
    final f = preparar(s);
    s.salvarVariacao(f.compra, f.etapa, dados('A', 100), nome: 'Molho');
    final rev = s.revisarCaixa(f.compra)!;
    final db = sqlite3.open(path);
    addTearDown(db.close);
    db.execute(
      "CREATE TRIGGER falhar BEFORE UPDATE OF estado ON compras BEGIN SELECT RAISE(ABORT,'falha'); END;",
    );
    expect(
      () => s.confirmarCompra(
        rev,
        rev.soma,
        modelo: (
          destino: DestinoDoModelo.criar,
          selecionados: {},
          loja: 'Nova',
        ),
      ),
      throwsA(isA<SqliteException>()),
    );
    expect(s.listas(), hasLength(1));
    expect(s.compraAtiva()?.id, f.compra);
    db.execute('DROP TRIGGER falhar');
    s.excluirLista(f.lista);
    s.confirmarCompra(s.revisarCaixa(f.compra)!, rev.soma);
    expect(s.listas(), isEmpty);
  });
  testWidgets('Escolhe a nova loja pela revisão e confirma o modelo', (
    t,
  ) async {
    final s = ListasStore.abrir(':memory:');
    addTearDown(s.dispose);
    final f = preparar(s);
    s.salvarVariacao(f.compra, f.etapa, dados('A', 100), nome: 'Molho');
    await t.pumpWidget(
      MaterialApp(
        home: RevisaoPage(store: s, compra: f.compra),
      ),
    );
    Future<void> tocar(String label) async {
      final alvo = find.text(label);
      await t.ensureVisible(alvo);
      await t.pumpAndSettle();
      await t.tap(alvo);
      await t.pumpAndSettle();
    }

    await tocar('Reaproveitar lista');
    await tocar('Criar outra lista');
    final nome = find.widgetWithText(TextFormField, 'Loja da nova lista');
    await t.ensureVisible(nome);
    await t.enterText(nome, 'Loja B');
    await tocar('Finalizar compra');
    await tocar('Confirmar compra');
    expect(s.listas().map((l) => l.nome), contains('Loja B'));
  });

  testWidgets(
    'Atualiza a seleção visível sem perder a outra identidade homônima',
    (t) async {
      final s = ListasStore.abrir(':memory:');
      addTearDown(s.dispose);
      final f = preparar(s);
      for (final marca in ['A', 'B']) {
        s.salvarVariacao(
          f.compra,
          f.etapa,
          dados(marca, 100),
          nome: 'Molho',
          criarDistinto: true,
        );
      }
      final novos = s.revisarCaixa(f.compra)!.novos;
      await t.pumpWidget(
        MaterialApp(
          home: RevisaoPage(store: s, compra: f.compra),
        ),
      );
      Future<void> tocar(Finder alvo) async {
        await t.ensureVisible(alvo);
        await t.pumpAndSettle();
        await t.tap(alvo);
        await t.pumpAndSettle();
      }

      await tocar(find.text('Reaproveitar lista'));
      await tocar(find.text('Escolher produtos novos'));
      for (final novo in novos) {
        await tocar(find.textContaining('Cadastro ${novo.chave.produto}'));
      }
      final linha = s
          .linhasDoCorredor(f.etapa)
          .firstWhere((l) => l.produtoId == novos.first.chave.produto);
      s.definirQuantidade(f.compra, f.etapa, linha.id, 0);
      await t.pumpAndSettle();
      await tocar(find.text('Finalizar compra'));
      await tocar(find.text('Confirmar compra'));
      final vinculos = s.produtosDoCorredor(s.corredores(f.lista).single.id);
      expect(vinculos.map((p) => p.id), contains(novos.last.chave.produto));
      expect(
        vinculos.map((p) => p.id),
        isNot(contains(novos.first.chave.produto)),
      );
    },
  );
  test('Ativa v11 conserva as linhas e permite reaproveitar sem inferir o corredor original', () {
    final pasta = Directory.systemTemp.createTempSync();
    addTearDown(() => pasta.deleteSync(recursive: true));
    final path = '${pasta.path}/v11';
    final inicial = ListasStore.abrir(path);
    final f = preparar(inicial);
    inicial.salvarVariacao(f.compra, f.etapa, dados('A', 105), nome: 'Molho');
    inicial.dispose();
    final antiga = sqlite3.open(path);
    antiga.execute(
      'DROP TABLE origem_etapa; DROP TABLE produtos_iniciais; PRAGMA user_version=11;',
    );
    antiga.close();
    final s = ListasStore.abrir(path);
    addTearDown(s.dispose);
    final rev = s.revisarCaixa(f.compra)!;
    expect(rev.temOrigemVinculada, isFalse);
    expect(rev.novos, isEmpty);
    expect(rev.soma, BigInt.from(105));
    s.confirmarCompra(
      rev,
      rev.soma,
      modelo: (destino: DestinoDoModelo.criar, selecionados: {}, loja: 'Outra'),
    );
    expect(s.listas().length, 2);
    expect(
      s.produtosDoCorredor(s.corredores(f.lista).single.id).map((p) => p.nome),
      ['Macarrão'],
    );
  });
}
