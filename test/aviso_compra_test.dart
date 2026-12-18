import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopbud/compra/compra_page.dart';
import 'package:shopbud/listas/listas_store.dart';
import 'package:shopbud/main.dart';

void main() {
  const canal = MethodChannel('shopbud/aviso');
  late ListasStore store;
  late List<int?> sincronizacoes;
  int? toque;
  bool negar = false;
  final mensagens =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  setUp(() {
    sincronizacoes = [];
    toque = null;
    negar = false;
    store = ListasStore.abrir(':memory:')
      ..concluirTutorial()
      ..criarLista('Filial');
    store.adicionarCorredor(1, 'Entrada');
    store.adicionarCorredor(1, 'Padaria');
    mensagens.setMockMethodCallHandler(canal, (call) async {
      if (call.method == 'sincronizar') {
        sincronizacoes.add(call.arguments['id'] as int?);
        if (negar) throw PlatformException(code: 'negado');
        return null;
      }
      final resposta = toque;
      toque = null;
      return resposta;
    });
  });
  tearDown(() => mensagens.setMockMethodCallHandler(canal, null));

  Future<void> evento(WidgetTester t) async {
    await mensagens.handlePlatformMessage(
      canal.name,
      canal.codec.encodeMethodCall(const MethodCall('verificarToque')),
      (_) {},
    );
    await t.pumpAndSettle();
  }

  testWidgets(
    'Inicialização por toque retoma o corredor persistido e descartar remove o aviso',
    (t) async {
      final compra = store.iniciarCompra(1);
      store.visitarCorredor(compra, store.percursoDaCompra(compra).last.id);
      toque = compra;
      await t.pumpWidget(MainApp(abrir: () async => store));
      await t.pumpAndSettle();
      expect(find.byType(CompraPage), findsOneWidget);
      expect(find.text('2. Padaria'), findsOneWidget);
      expect(sincronizacoes, [compra]);
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      store.descartarCompra(compra);
      await t.pumpAndSettle();
      expect(sincronizacoes.last, isNull);
      final nova = store.iniciarCompra(1);
      toque = compra;
      await evento(t);
      expect(find.byType(CompraPage), findsNothing);
      toque = nova;
      await evento(t);
      expect(find.byType(CompraPage), findsOneWidget);
    },
  );

  testWidgets(
    'Sem aviso, a home retoma a ativa e o caixa encerra o aviso uma vez',
    (t) async {
      negar = true;
      await t.pumpWidget(MainApp(abrir: () async => store));
      await t.pumpAndSettle();
      final compra = store.iniciarCompra(1);
      final corredor = store.percursoDaCompra(compra).first.id;
      store.salvarVariacao(compra, corredor, (
        marca: '',
        precoCentavos: 100,
        quantidadeMilesimos: 1000,
        unidade: 'un',
        embalagem: '',
        observacao: '',
      ), nome: 'Pão');
      await t.pumpAndSettle();
      await t.tap(find.text('Retomar compra'));
      await t.pumpAndSettle();
      expect(find.byType(CompraPage), findsOneWidget);
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      store.confirmarCompra(store.revisarCaixa(compra)!, BigInt.from(100));
      await t.pumpAndSettle();
      expect(sincronizacoes, [null, compra, null]);
      toque = compra;
      await evento(t);
      expect(find.byType(CompraPage), findsNothing);
      expect(store.compraAtiva(), isNull);
    },
  );
  testWidgets(
    'Retornar ao primeiro plano reconcilia a sessão persistida sem abrir compra por conta própria',
    (t) async {
      await t.pumpWidget(MainApp(abrir: () async => store));
      await t.pumpAndSettle();
      final compra = store.iniciarCompra(1);
      await t.pumpAndSettle();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(sincronizacoes, [null, compra, compra]);
      expect(find.byType(CompraPage), findsNothing);
      expect(find.text('Retomar compra'), findsOneWidget);
    },
  );
}
