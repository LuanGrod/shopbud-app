import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/main.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

void main() {
  testWidgets('Oferece criar a primeira lista quando não há filiais', (
    tester,
  ) async {
    await tester.pumpWidget(
      MainApp(
        abrir: () async => ListasStore.abrir(':memory:')..concluirTutorial(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nova lista'), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });

  testWidgets(
    'Persiste a filial, o percurso escolhido e seus corredores vazios',
    (tester) async {
      final pasta = Directory.systemTemp.createTempSync('shopbud-listas-');
      addTearDown(() => pasta.deleteSync(recursive: true));

      Future<void> abrirAplicativo() async {
        await tester.pumpWidget(
          MainApp(
            abrir: () async =>
                ListasStore.abrir('${pasta.path}/ensaio.sqlite')
                  ..concluirTutorial(),
          ),
        );
        await tester.pumpAndSettle();
      }

      Future<void> tocar(String texto) async {
        await tester.tap(find.text(texto));
        await tester.pumpAndSettle();
      }

      Future<void> salvarNome(String acao, String nome) async {
        await tocar(acao);
        await tester.enterText(find.byType(TextField), nome);
        await tocar('Salvar');
      }

      await abrirAplicativo();
      await salvarNome('Nova lista', 'Alabarce');
      await tocar('Alabarce');
      await tester.tap(find.byTooltip('Opções da lista'));
      await tester.pumpAndSettle();
      await salvarNome('Renomear lista', 'Alabarce Centro');
      for (final nome in ['Bebidas', 'Limpeza', 'Padaria']) {
        await salvarNome('Novo corredor', nome);
      }
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byTooltip('Subir Padaria'));
        await tester.pumpAndSettle();
      }

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await abrirAplicativo();
      await tocar('Alabarce Centro');
      final primeira = tester.getCenter(find.text('Padaria')).dy;
      final segunda = tester.getCenter(find.text('Bebidas')).dy;
      final terceira = tester.getCenter(find.text('Limpeza')).dy;
      expect(primeira, lessThan(segunda));
      expect(segunda, lessThan(terceira));

      await tocar('Padaria');
      expect(
        find.bySemanticsLabel('Padaria, Alabarce Centro, posição 1 de 3'),
        findsOneWidget,
      );
      expect(find.text('Nenhum produto neste corredor.'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Opções da lista'));
      await tester.pumpAndSettle();
      await tocar('Excluir lista');
      await tocar('Cancelar');
      expect(find.text('Padaria'), findsOneWidget);
      await tester.tap(find.byTooltip('Opções da lista'));
      await tester.pumpAndSettle();
      await tocar('Excluir lista');
      await tocar('Excluir');
      expect(find.text('Crie sua primeira lista de compras.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets('Mantém o nome digitado e permite salvar após falha de escrita', (
    tester,
  ) async {
    final pasta = Directory.systemTemp.createTempSync('shopbud-falha-');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final caminho = '${pasta.path}/ensaio.sqlite';
    final store = ListasStore.abrir(caminho)..criarLista('Filial Centro');
    await tester.pumpWidget(
      MainApp(abrir: () async => store..concluirTutorial()),
    );
    await tester.pumpAndSettle();

    Future<void> tocar(Finder alvo) async {
      await tester.tap(alvo);
      await tester.pumpAndSettle();
    }

    await tocar(find.text('Filial Centro'));
    await tocar(find.byTooltip('Opções da lista'));
    await tocar(find.text('Renomear lista'));
    await tester.enterText(find.byType(TextField), 'Filial Norte');
    final concorrente = sqlite3.open(caminho);
    try {
      concorrente.execute('BEGIN IMMEDIATE');
      await tocar(find.text('Salvar'));
      expect(find.text('Falha ao salvar. Tente novamente.'), findsOneWidget);
      expect(find.text('Filial Norte'), findsOneWidget);
      expect(find.text('Filial Centro'), findsOneWidget);
    } finally {
      concorrente.close();
    }

    await tocar(find.text('Salvar'));
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Filial Norte'), findsOneWidget);
    expect(find.text('Filial Centro'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
