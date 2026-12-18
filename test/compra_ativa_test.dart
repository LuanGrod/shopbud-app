import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:shopbud/main.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3, SqliteException;

void main() {
  test(
    'Início exige lista com corredor; cópia e posição sobrevivem sem a origem',
    () {
      final pasta = Directory.systemTemp.createTempSync();
      addTearDown(() => pasta.deleteSync(recursive: true));
      final arquivo = '${pasta.path}/loja';
      final store = ListasStore.abrir(arquivo);
      expect(() => store.iniciarCompra(1), throwsA(isA<CondicaoDaCompra>()));
      store.criarLista('Filial');
      final lista = store.listas().single.id;
      expect(
        () => store.iniciarCompra(lista),
        throwsA(isA<CondicaoDaCompra>()),
      );
      store.adicionarCorredor(lista, 'Bebidas');
      store.adicionarCorredor(lista, 'Padaria');
      store.criarProdutoNoCorredor(store.corredores(lista).first.id, 'Suco');
      final produto = store.correspondencias('Suco').single.id;
      final compra = store.iniciarCompra(lista);
      final percurso = store.percursoDaCompra(compra);
      store.visitarCorredor(compra, percurso.last.id);
      store.renomearLista(lista, 'Outra loja');
      store.excluirLista(lista);
      store.dispose();
      final reaberto = ListasStore.abrir(arquivo);
      addTearDown(reaberto.dispose);
      expect(reaberto.compraAtiva(), (
        id: compra,
        loja: 'Filial',
        posicaoAtual: 1,
      ));
      expect(reaberto.percursoDaCompra(compra).map((c) => c.nome), [
        'Bebidas',
        'Padaria',
      ]);
      final linha = reaberto.linhasDoCorredor(percurso.first.id).single;
      expect(linha.nome, 'Suco');
      expect(linha.produtoId, produto);
      expect(linha.quantidadeMilesimos, 0);
      expect(linha.precoCentavos, isNull);
      expect(reaberto.linhasDoCorredor(percurso.last.id), isEmpty);
    },
  );

  test(
    'Duas conexões preservam exclusividade e só substituem a sessão confirmada',
    () {
      final pasta = Directory.systemTemp.createTempSync();
      addTearDown(() => pasta.deleteSync(recursive: true));
      final arquivo = '${pasta.path}/loja';
      final a = ListasStore.abrir(arquivo), b = ListasStore.abrir(arquivo);
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      a.criarLista('A');
      a.adicionarCorredor(1, 'Frutas');
      a.criarProdutoNoCorredor(a.corredores(1).single.id, 'Laranja');
      final anterior = a.iniciarCompra(1);
      expect(() => b.iniciarCompra(1), throwsA(isA<CondicaoDaCompra>()));
      final db = sqlite3.open(arquivo);
      addTearDown(db.close);
      db.execute(
        """CREATE TRIGGER falha BEFORE INSERT ON linhas_compra BEGIN SELECT RAISE(ABORT,'Falha na cópia'); END""",
      );
      expect(
        () => b.iniciarCompra(1, substituir: anterior),
        throwsA(isA<SqliteException>()),
      );
      expect(a.compraAtiva()?.id, anterior);
      db.execute('DROP TRIGGER falha');
      final nova = b.iniciarCompra(1, substituir: anterior);
      expect(nova, isNot(anterior));
      expect(a.lerCompraAtual(anterior), isNull);
      expect(a.lerCompraAtual(nova)?.linhas.single.nome, "Laranja");
      expect(
        () => a.descartarCompra(anterior),
        throwsA(isA<CondicaoDaCompra>()),
      );
      expect(a.compraAtiva()?.id, nova);
      a.descartarCompra(nova);
      expect(a.listas().single.nome, 'A');
      expect(a.correspondencias('Laranja'), hasLength(1));
    },
  );

  testWidgets(
    'Retoma, visita corredor vazio e confirma descarte antes de trocar de filial',
    (t) async {
      final store = ListasStore.abrir(':memory:')
        ..concluirTutorial()
        ..criarLista('Filial A')
        ..criarLista('Filial B');
      store.adicionarCorredor(1, 'Entrada');
      store.adicionarCorredor(1, 'Padaria');
      store.adicionarCorredor(2, 'Bebidas');
      store.criarProdutoNoCorredor(store.corredores(1).first.id, 'Arroz');
      await t.pumpWidget(MainApp(abrir: () async => store));
      await t.pumpAndSettle();
      Future<void> tocar(Finder f) async {
        await t.tap(f);
        await t.pumpAndSettle();
      }

      Future<void> voltar() async {
        await t.tap(find.byType(BackButton));
        await t.pumpAndSettle();
      }

      await tocar(find.text('Filial A'));
      await tocar(find.byTooltip('Iniciar compra'));
      await tocar(find.byTooltip('Próximo corredor'));
      expect(find.text('Corredor vazio.'), findsOneWidget);
      await voltar();
      await voltar();
      await tocar(find.text('Retomar compra'));
      expect(store.compraAtiva()?.posicaoAtual, 1);
      await tocar(find.byType(DropdownButton<int>));
      await tocar(find.text('1. Entrada').last);
      expect(store.compraAtiva()?.posicaoAtual, 0);
      await voltar();
      await tocar(find.byTooltip('Descartar compra'));
      await tocar(find.text('Cancelar'));
      expect(store.compraAtiva()?.loja, 'Filial A');
      await tocar(find.text('Filial B'));
      await tocar(find.byTooltip('Iniciar compra'));
      await tocar(find.text('Descartar e iniciar outra'));
      await tocar(find.text('Cancelar'));
      expect(store.compraAtiva()?.loja, 'Filial A');
      await tocar(find.byTooltip('Iniciar compra'));
      await tocar(find.text('Retomar'));
      expect(find.text('Arroz'), findsOneWidget);
      await voltar();
      await tocar(find.byTooltip('Iniciar compra'));
      await tocar(find.text('Descartar e iniciar outra'));
      await tocar(find.text('Descartar'));
      expect(store.compraAtiva()?.loja, 'Filial B');
      expect(find.text('Corredor vazio.'), findsOneWidget);
      await voltar();
      await voltar();
      await tocar(find.byTooltip('Descartar compra'));
      await tocar(find.text('Descartar'));
      expect(find.text('Retomar compra'), findsNothing);
      await tocar(find.text('Filial A'));
      await tocar(find.byTooltip('Iniciar compra'));
      expect(find.text('Arroz'), findsOneWidget);
    },
  );
}
