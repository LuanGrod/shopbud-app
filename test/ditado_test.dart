import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:record/record.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:shopbud/main.dart';

class _Microfone extends RecordPlatform {
  bool permitido = true;
  @override
  Future<void> create(String recorderId) async {}
  @override
  Future<void> dispose(String recorderId) async {}
  @override
  Future<bool> hasPermission(String recorderId, {bool request = true}) async =>
      permitido;
  @override
  Future<bool> isRecording(String recorderId) async => false;
  @override
  Future<String?> stop(String recorderId) async => null;
  @override
  Stream<RecordState> onStateChanged(String recorderId) => const Stream.empty();
  @override
  Future<Stream<Uint8List>> startStream(
    String recorderId,
    RecordConfig config,
  ) async => Stream.value(Uint8List.fromList([0, 0, 12, 0]));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'Ditado só preenche os nomes de corredor e produto para revisão',
    (tester) async {
      final microfone = _Microfone();
      final anterior = RecordPlatform.instance;
      RecordPlatform.instance = microfone;
      addTearDown(() => RecordPlatform.instance = anterior);
      const canal = MethodChannel('shopbud/ditado');
      final mensagens = tester.binding.defaultBinaryMessenger;
      var transcricao = 'Bebidas';
      mensagens.setMockMethodCallHandler(canal, (call) async => transcricao);
      addTearDown(() => mensagens.setMockMethodCallHandler(canal, null));

      final store = ListasStore.abrir(':memory:')
        ..concluirTutorial()
        ..criarLista('Filial');
      final filial = store.listas().single.id;
      Future<void> tocar(Finder alvo) async {
        await tester.tap(alvo);
        await tester.pumpAndSettle();
      }

      Future<void> ditar() async {
        await tocar(find.byTooltip('Ditar nome'));
        await tocar(find.text('Concluir'));
      }

      await tester.pumpWidget(MainApp(abrir: () async => store));
      await tester.pumpAndSettle();
      await tocar(find.text('Nova lista'));
      expect(find.byTooltip('Ditar nome'), findsNothing);
      await tocar(find.text('Cancelar').last);
      await tocar(find.text('Filial'));
      await tocar(find.text('Novo corredor'));
      await ditar();
      expect(store.corredores(filial), isEmpty);
      expect(find.text('Bebidas'), findsOneWidget);
      await tocar(find.text('Salvar'));
      final corredor = store.corredores(filial).single.id;
      store.criarProdutoNoCorredor(corredor, 'Feijão');
      final id = store.produtosDoCorredor(corredor).single.id;
      store.removerVinculo(corredor, id);
      await tocar(find.text('Bebidas'));
      await tocar(find.text('Adicionar produto'));
      transcricao = 'Adiciona feijão';
      await ditar();
      expect(store.produtosDoCorredor(corredor), isEmpty);
      expect(find.text('Adiciona feijão'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'feijao');
      await tester.pumpAndSettle();
      await tocar(find.byTooltip('Ditar nome'));
      await tocar(find.text('Cancelar').last);
      microfone.permitido = false;
      await tocar(find.byTooltip('Ditar nome'));
      await tocar(find.text('Digitar'));
      expect(find.text('feijao'), findsOneWidget);
      await tocar(find.text('Feijão'));
      expect(store.produtosDoCorredor(corredor).single.id, id);
    },
  );
}
