import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../listas/listas_store.dart';
import 'tema.dart';
import 'guia.dart';

class Configuracoes extends StatelessWidget {
  const Configuracoes({super.key, required this.store});
  final ListasStore store;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      flexibleSpace: const CabecalhoVidro(),
      title: const Text('Configurações'),
    ),
    body: FundoVidro(
      child: ListenableBuilder(
        listenable: store.preferencias,
        builder: (context, _) {
          final atual = store.tema;
          return ListView(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 24, 20, 8),
                child: Text(
                  'Aparência',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              PainelVidro(
                child: Column(
                  children: [
                    for (final (valor, titulo, icone) in [
                      (
                        TemaApp.sistema,
                        'Sistema',
                        Icons.brightness_auto_outlined,
                      ),
                      (TemaApp.claro, 'Claro', Icons.light_mode_outlined),
                      (TemaApp.escuro, 'Escuro', Icons.dark_mode_outlined),
                    ])
                      Semantics(
                        selected: valor == atual,
                        child: ListTile(
                          leading: Icon(icone),
                          title: Text(titulo),
                          trailing: Icon(
                            valor == atual
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                          ),
                          onTap: () {
                            try {
                              store.alterarTema(valor);
                            } on SqliteException {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Falha ao salvar o tema. Tente novamente.',
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 24, 20, 8),
                child: Text(
                  'Tutoriais',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              PainelVidro(
                child: ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: const Text('Guia do Shopbud'),
                  subtitle: const Text('Da lista ao caixa, em 5 passos'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (rota) => Guia(
                        revisao: true,
                        concluir: () => Navigator.pop(rota),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}
