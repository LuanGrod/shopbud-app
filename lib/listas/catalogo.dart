part of 'listas_store.dart';

typedef Produto = ({int id, String nome});

const _esquemaCatalogo = '''
  CREATE TABLE produtos (
    id INTEGER PRIMARY KEY,
    nome TEXT NOT NULL CHECK(trim(nome) <> ''),
    chave TEXT NOT NULL
  );
  CREATE INDEX produtos_chave ON produtos(chave);
  CREATE TABLE vinculos (
    corredor_id INTEGER NOT NULL REFERENCES corredores(id) ON DELETE CASCADE,
    produto_id INTEGER NOT NULL REFERENCES produtos(id),
    posicao INTEGER NOT NULL,
    PRIMARY KEY(corredor_id, produto_id),
    UNIQUE(corredor_id, posicao)
  );
''';

extension CatalogoLocal on ListasStore {
  List<Produto> correspondencias(String nome) => _nomes(
    'SELECT id, nome FROM produtos WHERE chave = ? ORDER BY id',
    [normalizarNomeProduto(nome)],
  );

  List<Produto> produtosDoCorredor(int corredor) => _nomes(
    '''
    SELECT p.id, p.nome FROM vinculos v
    JOIN produtos p ON p.id = v.produto_id
    WHERE v.corredor_id = ? ORDER BY p.chave, v.posicao
    ''',
    [corredor],
  );

  List<Corredor> destinosDoVinculo(int origem, int produto) => _nomes(
    '''
    SELECT id, nome FROM corredores
    WHERE lista_id = (SELECT lista_id FROM corredores WHERE id = ?)
      AND id <> ?
      AND id NOT IN (SELECT corredor_id FROM vinculos WHERE produto_id = ?)
    ORDER BY posicao
    ''',
    [origem, origem, produto],
  );

  int _criarProduto(String nome) {
    _db.execute('INSERT INTO produtos(nome, chave) VALUES (?, ?)', [
      nome.trim(),
      normalizarNomeProduto(nome),
    ]);
    return _db.lastInsertRowId;
  }

  void criarProdutoNoCorredor(int corredor, String nome) =>
      _alterar(() => _vincular(corredor, _criarProduto(nome)));

  void vincularProduto(int corredor, int produto) =>
      _alterar(() => _vincular(corredor, produto));

  void _vincular(int corredor, int produto) {
    _db.execute(
      '''
      INSERT INTO vinculos(corredor_id, produto_id, posicao)
      VALUES(?,?,?)
      ON CONFLICT(corredor_id, produto_id) DO NOTHING
      ''',
      [corredor, produto, _proximaPosicao('vinculos', 'corredor_id', corredor)],
    );
  }

  void removerVinculo(int corredor, int produto) => _alterar(() {
    _db.execute(
      'DELETE FROM vinculos WHERE corredor_id = ? AND produto_id = ?',
      [corredor, produto],
    );
  });

  void moverVinculo(int origem, int destino, int produto) => _alterar(() {
    // Restringe a movimentação aos corredores da mesma lista.
    _db.execute(
      '''
      UPDATE vinculos SET corredor_id = ?,
        posicao = ?
      WHERE corredor_id = ? AND produto_id = ?
        AND EXISTS (SELECT 1 FROM corredores a JOIN corredores b ON a.lista_id = b.lista_id
                    WHERE a.id = ? AND b.id = ?)
      ''',
      [
        destino,
        _proximaPosicao('vinculos', 'corredor_id', destino),
        origem,
        produto,
        origem,
        destino,
      ],
    );
    if (_db.updatedRows == 0) {
      throw StateError('O vínculo ou o corredor não pertence à lista.');
    }
  });
}
