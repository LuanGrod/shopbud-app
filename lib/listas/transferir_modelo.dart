import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import 'listas_store.dart';
import '../aparencia/tema.dart';
import 'modelo_arquivo.dart';
import 'nome_produto.dart';

Future<void> exportarArquivo(
  BuildContext context,
  ListasStore store,
  int lista,
) async {
  final mensagens = ScaffoldMessenger.of(context);
  try {
    final modelo = store.exportarModelo(lista);
    final salvo = await FilePicker.saveFile(
      fileName: 'shopbud-lista.json',
      bytes: utf8.encode(modelo.codificar()),
      mimeType: 'application/json',
    );
    if (salvo != null && mensagens.mounted) {
      mensagens.showSnackBar(
        const SnackBar(content: Text('Modelo exportado.')),
      );
    }
  } on Exception {
    if (mensagens.mounted) {
      mensagens.showSnackBar(
        const SnackBar(
          content: Text('Falha ao exportar o modelo. Tente novamente.'),
        ),
      );
    }
  } on StateError {
    if (mensagens.mounted) {
      mensagens.showSnackBar(
        const SnackBar(content: Text('A lista de origem foi excluída.')),
      );
    }
  }
}

Future<void> importarArquivo(BuildContext context, ListasStore store) async {
  final mensagens = ScaffoldMessenger.of(context);
  try {
    final arquivo = await FilePicker.pickFile();
    if (arquivo == null) return;
    final modelo = ModeloArquivo.ler(utf8.decode(await arquivo.readAsBytes()));
    if (!context.mounted) return;
    final importada = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PreviaModelo(store: store, modelo: modelo),
      ),
    );
    if (importada == true && mensagens.mounted) {
      mensagens.showSnackBar(const SnackBar(content: Text('Lista importada.')));
    }
  } on FormatException {
    if (mensagens.mounted) {
      mensagens.showSnackBar(
        const SnackBar(
          content: Text('Arquivo de modelo inválido ou incompatível.'),
        ),
      );
    }
  } on PlatformException {
    if (mensagens.mounted) {
      mensagens.showSnackBar(
        const SnackBar(content: Text('Falha ao abrir o arquivo.')),
      );
    }
  } on IOException {
    if (mensagens.mounted) {
      mensagens.showSnackBar(
        const SnackBar(content: Text('Falha ao ler o arquivo.')),
      );
    }
  }
}

class PreviaModelo extends StatefulWidget {
  const PreviaModelo({super.key, required this.store, required this.modelo});
  final ListasStore store;
  final ModeloArquivo modelo;
  @override
  State<PreviaModelo> createState() => _PreviaModeloState();
}

class _PreviaModeloState extends State<PreviaModelo> {
  late final nome = TextEditingController(text: widget.modelo.loja);
  final opcoes = <Map<EscolhaProduto, String>>[];
  final escolhas = <int, EscolhaProduto>{};
  String? erro;
  @override
  void initState() {
    super.initState();
    final anteriores = <String, List<int>>{};
    for (final (ref, nome) in widget.modelo.produtos.indexed) {
      final chave = normalizarNomeProduto(nome);
      final grupo = anteriores.putIfAbsent(chave, () => []);
      final op = <EscolhaProduto, String>{
        criarDistinto: 'Criar produto distinto',
        for (final p in widget.store.correspondencias(nome))
          (origem: OrigemProduto.catalogo, id: p.id):
              'Catálogo · ${p.nome} (cadastro ${p.id})',
        for (final anterior in grupo)
          (
            origem: OrigemProduto.arquivo,
            id: anterior,
          ): 'Arquivo · ${widget.modelo.produtos[anterior]} (produto ${anterior + 1})',
      };
      opcoes.add(op);
      if (op.length == 1) escolhas[ref] = criarDistinto;
      grupo.add(ref);
    }
  }

  @override
  void dispose() {
    nome.dispose();
    super.dispose();
  }

  void confirmar() {
    if (nome.text.trim().isEmpty || escolhas.length != opcoes.length) {
      setState(() => erro = 'Informe a loja e confirme as correspondências.');
      return;
    }
    try {
      widget.store.importarModelo(widget.modelo, nome.text, escolhas);
      Navigator.pop(context, true);
    } on FormatException catch (e) {
      setState(() => erro = e.message);
    } on SqliteException {
      setState(() => erro = 'Falha ao salvar. Tente novamente.');
    }
  }

  String _resumo(CorredorArquivo c) {
    if (c.vinculos.isEmpty) return 'Corredor vazio';
    final ordenados = c.vinculos.toList()
      ..sort((a, b) {
        final chave = normalizarNomeProduto(
          widget.modelo.produtos[a.produto],
        ).compareTo(normalizarNomeProduto(widget.modelo.produtos[b.produto]));
        return chave == 0 ? a.posicao.compareTo(b.posicao) : chave;
      });
    return ordenados.map((v) => widget.modelo.produtos[v.produto]).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final modelo = widget.modelo;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const CabecalhoVidro(),
        title: const Text('Prévia da importação'),
      ),
      body: FundoVidro(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: nome,
              decoration: const InputDecoration(
                labelText: 'Nome da nova loja ou filial',
              ),
            ),
            Text(
              '${modelo.corredores.length} corredores · ${modelo.produtos.length} produtos',
            ),
            for (final c in modelo.corredores)
              PainelVidro(
                child: ListTile(
                  title: Text(c.nome),
                  subtitle: Text(_resumo(c)),
                ),
              ),
            for (final (ref, op) in opcoes.indexed)
              if (op.length > 1)
                DropdownButtonFormField<EscolhaProduto>(
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Produto ${ref + 1} · ${modelo.produtos[ref]}',
                  ),
                  hint: const Text('Escolher correspondência'),
                  items: [
                    for (final entrada in op.entries)
                      DropdownMenuItem(
                        value: entrada.key,
                        child: Text(entrada.value),
                      ),
                  ],
                  onChanged: (valor) {
                    if (valor != null) setState(() => escolhas[ref] = valor);
                  },
                ),
            if (erro != null) Semantics(liveRegion: true, child: Text(erro!)),
            FilledButton(
              onPressed: confirmar,
              child: const Text('Confirmar importação'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
  }
}
