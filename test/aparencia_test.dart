import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/main.dart';
import 'package:shopbud/listas/listas_store.dart';

void main() {
  testWidgets(
    'Percorre cinco passos, persiste tema e volta ao guia pela central',
    (t) async {
      final pasta = Directory.systemTemp.createTempSync('shopbud-aparencia');
      addTearDown(() => pasta.deleteSync(recursive: true));
      Future<void> abrir() async {
        await t.pumpWidget(
          MainApp(
            abrir: () async => ListasStore.abrir('${pasta.path}/app.sqlite'),
          ),
        );
        await t.pumpAndSettle();
      }

      Future<void> tocar(Finder finder) async {
        await t.ensureVisible(finder);
        await t.tap(finder);
        await t.pumpAndSettle();
      }

      await abrir();
      for (var i = 1; i <= 5; i++) {
        expect(find.text('Passo $i de 5'), findsOneWidget);
        await tocar(find.text(i == 5 ? 'Concluir' : 'Próximo'));
      }
      await tocar(find.byTooltip('Configurações'));
      await tocar(find.text('Escuro'));
      expect(
        t.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );
      await tocar(find.text('Guia do Shopbud'));
      expect(find.text('Passo 1 de 5'), findsOneWidget);
      await tocar(find.byType(BackButton));
      expect(find.text('Configurações'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      await abrir();
      expect(find.text('Minhas listas'), findsOneWidget);
      expect(
        t.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );
      await tocar(find.byTooltip('Configurações'));
      await tocar(find.text('Claro'));
      expect(
        t.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.light,
      );
      await tocar(find.text('Sistema'));
      expect(
        t.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.system,
      );
    },
  );
  testWidgets('Percorre o tutorial com texto ampliado em tela estreita', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 560);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(
      MainApp(abrir: () async => ListasStore.abrir(':memory:')),
    );
    await t.pumpAndSettle();
    for (var i = 1; i <= 5; i++) {
      final botao = find.text(i == 5 ? 'Concluir' : 'Próximo');
      expect(find.text('Passo $i de 5'), findsOneWidget);
      await Scrollable.ensureVisible(t.element(botao), alignment: .5);
      await t.pumpAndSettle();
      await t.tap(botao);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    }
    expect(find.text('Minhas listas'), findsOneWidget);
  });
  testWidgets(
    'Listas e produtos acompanham o brilho do sistema e as cores escolhidas',
    (t) async {
      final store = ListasStore.abrir(':memory:')
        ..concluirTutorial()
        ..criarLista('Feira');
      final lista = store.listas().single.id;
      store.adicionarCorredor(lista, 'Frutas');
      store.criarProdutoNoCorredor(
        store.corredores(lista).single.id,
        'Laranja',
      );
      t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
      await t.pumpWidget(MainApp(abrir: () async => store));
      await t.pumpAndSettle();
      Color fundo(String texto) =>
          Theme.of(t.element(find.text(texto))).colorScheme.surface;
      expect(fundo('Minhas listas'), const Color(0xff10281f));
      await t.tap(find.text('Feira'));
      await t.pumpAndSettle();
      await t.tap(find.text('Frutas'));
      await t.pumpAndSettle();
      expect(fundo('Laranja'), const Color(0xff10281f));
      t.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await t.pumpAndSettle();
      expect(fundo('Laranja'), const Color(0xffedfaf1));
      store.alterarTema(TemaApp.escuro);
      await t.pumpAndSettle();
      expect(fundo('Laranja'), const Color(0xff10281f));
      store.alterarTema(TemaApp.claro);
      await t.pumpAndSettle();
      expect(fundo('Laranja'), const Color(0xffedfaf1));
    },
  );
}
