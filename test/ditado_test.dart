import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:record/record.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:shopbud/main.dart';

class _Microfone extends RecordPlatform {
  bool permitido = true;
  var cancelamentos = 0;
  late StreamController<Uint8List> entrada;
  @override
  Future<void> create(String recorderId) async {}
  @override
  Future<void> dispose(String recorderId) async {}

  @override
  Future<void> cancel(String recorderId) async {
    cancelamentos++;
  }

  @override
  Future<bool> hasPermission(String recorderId, {bool request = true}) async =>
      permitido;
  @override
  Future<bool> isRecording(String recorderId) async => false;
  @override
  Future<String?> stop(String recorderId) async {
    await entrada.close();
    return null;
  }

  @override
  Stream<RecordState> onStateChanged(String recorderId) => const Stream.empty();
  @override
  Future<Stream<Uint8List>> startStream(
    String recorderId,
    RecordConfig config,
  ) async {
    expect(config.sampleRate, 16000);
    expect(config.numChannels, 1);
    expect(config.encoder, AudioEncoder.pcm16bits);
    entrada = StreamController<Uint8List>();
    return entrada.stream;
  }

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
      mensagens.setMockMethodCallHandler(canal, (call) async {
        expect(call.method, 'transcrever');
        expect(call.arguments, [0, 0, 12, 0]);
        return transcricao;
      });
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
        microfone.entrada.add(Uint8List.fromList([0, 0, 12, 0]));
        await tester.pump();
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
      await tocar(find.byTooltip('Ditar nome'));
      await microfone.entrada.close();
      await tester.pumpAndSettle();
      expect(find.textContaining('captura foi interrompida'), findsOneWidget);
      await tocar(find.text('Digitar'));
      await tocar(find.byTooltip('Ditar nome'));
      final antes = microfone.cancelamentos;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.idle();
      expect(microfone.cancelamentos, antes + 1);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      microfone.permitido = false;
      await tocar(find.byTooltip('Ditar nome'));
      await tocar(find.text('Digitar'));
      expect(find.text('feijao'), findsOneWidget);
      await tocar(find.text('Feijão'));
      expect(store.produtosDoCorredor(corredor).single.id, id);
    },
  );
}
