import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import 'listas/listas_store.dart';
import 'listas/telas.dart';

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
  late Future<ListasStore> abertura = widget.abrir();

  @override
  void dispose() {
    abertura.then((store) => store.dispose(), onError: (Object _) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Shopbud',
    debugShowCheckedModeBanner: false,
    locale: const Locale('pt', 'BR'),
    supportedLocales: const [Locale('pt', 'BR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(colorSchemeSeed: const Color(0xff38634e)),
    home: FutureBuilder<ListasStore>(
      future: abertura,
      builder: (context, snapshot) {
        if (snapshot.hasData) return ListasPage(store: snapshot.requireData);
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => setState(() => abertura = widget.abrir()),
                child: const Text('Falha ao abrir as listas. Tentar novamente'),
              ),
            ),
          );
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    ),
  );
}
