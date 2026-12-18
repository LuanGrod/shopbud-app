import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import 'avisos/aviso_compra.dart';
import 'listas/listas_store.dart';
import 'listas/telas.dart';
import 'aparencia/tema.dart';
import 'aparencia/guia.dart';

import 'package:sqlite3/sqlite3.dart' show SqliteException;

void main() => runApp(const MainApp());

Future<ListasStore> abrirListas() async {
  final diretorio = await getApplicationSupportDirectory();
  return ListasStore.abrir(path.join(diretorio.path, 'shopbud.sqlite'));
}

class MainApp extends StatefulWidget {
  const MainApp({super.key, this.abrir = abrirListas});
  final Future<ListasStore> Function() abrir;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  final navigator = GlobalKey<NavigatorState>();
  late Future<ListasStore> abertura = widget.abrir();

  @override
  void dispose() {
    abertura.then((store) => store.dispose(), onError: (Object _) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<ListasStore>(
    future: abertura,
    builder: (context, snapshot) {
      final store = snapshot.data;
      if (store == null) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          darkTheme: temaShopbud(Brightness.dark),
          theme: temaShopbud(Brightness.light),
          home: Scaffold(
            body: Center(
              child: snapshot.hasError
                  ? TextButton(
                      onPressed: () =>
                          setState(() => abertura = widget.abrir()),
                      child: const Text(
                        'Falha ao abrir as listas. Tentar novamente',
                      ),
                    )
                  : const CircularProgressIndicator(),
            ),
          ),
        );
      }
      return AvisosDaCompra(
        store: store,
        navigator: navigator,
        child: ListenableBuilder(
          listenable: store.preferencias,
          builder: (context, _) => MaterialApp(
            navigatorKey: navigator,
            title: 'Shopbud',
            debugShowCheckedModeBanner: false,
            locale: const Locale('pt', 'BR'),
            supportedLocales: const [Locale('pt', 'BR')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: temaShopbud(Brightness.light),
            darkTheme: temaShopbud(Brightness.dark),
            themeMode: switch (store.tema) {
              TemaApp.sistema => ThemeMode.system,
              TemaApp.claro => ThemeMode.light,
              TemaApp.escuro => ThemeMode.dark,
            },
            home: store.tutorialVisto
                ? ListasPage(store: store)
                : Builder(
                    builder: (context) => Guia(
                      concluir: () {
                        try {
                          store.concluirTutorial();
                        } on SqliteException {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Falha ao salvar. Tente novamente.',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
          ),
        ),
      );
    },
  );
}
