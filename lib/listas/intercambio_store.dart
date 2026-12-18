part of 'listas_store.dart';

extension IntercambioListas on ListasStore {
  ModeloArquivo exportarModelo(int lista) {
    late ModeloArquivo modelo;
    _transacao(() {
      final origem = listaPorId(lista);
      if (origem == null) throw StateError('A lista já foi excluída.');
      final referencias = <int, int>{};
      final nomes = <String>[];
      final percurso = <CorredorArquivo>[];
      for (final c in _db.select(
        'SELECT id,nome,posicao FROM corredores WHERE lista_id=? ORDER BY posicao',
        [lista],
      )) {
        final linhas = <VinculoArquivo>[];
        for (final p in _db.select(
          'SELECT p.id,p.nome,v.posicao FROM vinculos v JOIN produtos p ON v.produto_id=p.id WHERE corredor_id=? ORDER BY v.posicao',
          [c['id']],
        )) {
          final ref = referencias.putIfAbsent(p['id'] as int, () {
            nomes.add(p['nome'] as String);
            return nomes.length - 1;
          });
          linhas.add((produto: ref, posicao: p['posicao'] as int));
        }
        percurso.add((
          nome: c['nome'] as String,
          posicao: c['posicao'] as int,
          vinculos: linhas,
        ));
      }
      modelo = ModeloArquivo(origem.nome, nomes, percurso);
    });
    return modelo;
  }

  int importarModelo(
    ModeloArquivo modelo,
    String loja,
    Map<int, EscolhaProduto> escolhas,
  ) {
    late int lista;
    _alterar(() {
      lista = _inserirLista(loja);
      final ids = <int>[];
      for (var ref = 0; ref < modelo.produtos.length; ref++) {
        final nome = modelo.produtos[ref];
        final escolha = escolhas[ref] ?? criarDistinto;
        final id = escolha.id;
        switch (escolha.origem) {
          case OrigemProduto.novo:
            _db.execute('INSERT INTO produtos(nome,chave) VALUES (?,?)', [
              nome,
              normalizarNomeProduto(nome),
            ]);
            ids.add(_db.lastInsertRowId);
          case OrigemProduto.catalogo:
            if (!correspondencias(nome).any((p) => p.id == id)) {
              throw const FormatException(
                'A correspondência do catálogo mudou.',
              );
            }
            ids.add(id!);
          case OrigemProduto.arquivo:
            if (id == null ||
                id < 0 ||
                id >= ref ||
                normalizarNomeProduto(modelo.produtos[id]) !=
                    normalizarNomeProduto(nome)) {
              throw const FormatException(
                'Correspondência do arquivo inválida.',
              );
            }
            ids.add(ids[id]);
        }
      }
      for (final c in modelo.corredores) {
        _db.execute(
          'INSERT INTO corredores(lista_id,nome,posicao) VALUES (?,?,?)',
          [lista, c.nome, c.posicao],
        );
        final corredor = _db.lastInsertRowId;
        final usados = <int>{};
        for (final v in c.vinculos) {
          final produto = ids[v.produto];
          if (!usados.add(produto)) {
            throw FormatException(
              'Escolha cadastros distintos para os produtos repetidos em ${c.nome}.',
            );
          }
          _db.execute(
            'INSERT INTO vinculos(corredor_id,produto_id,posicao) VALUES (?,?,?)',
            [corredor, produto, v.posicao],
          );
        }
      }
    });
    return lista;
  }
}
