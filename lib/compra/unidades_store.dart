part of '../listas/listas_store.dart';

typedef Unidade = ({String nome, String sigla});

void _migrarUnidades(Database db) {
  final recuperarCadastro = db.userVersion == 7;
  if (recuperarCadastro) {
    db.execute('ALTER TABLE unidades RENAME TO unidades_v7');
  }
  db.execute('''
    CREATE TABLE unidades (
      id INTEGER PRIMARY KEY,
      nome TEXT NOT NULL CHECK(trim(nome) <> ''),
      sigla TEXT NOT NULL UNIQUE CHECK(trim(sigla) <> '')
    );
  ''');
  if (recuperarCadastro) {
    db.execute("""
      INSERT INTO unidades(id,nome,sigla) SELECT id,nome,sigla FROM unidades_v7;
      DROP TABLE unidades_v7;
    """);
  } else {
    db.execute("""
      INSERT INTO unidades(nome,sigla) VALUES
        ('Unidade','un'),('Pacote','pacote'),('Caixa','caixa'),('Dúzia','dúzia'),
        ('Grama','g'),('Quilograma','kg'),('Mililitro','ml'),('Litro','L');
    """);
  }
  // A v6 também aceitava siglas livres na operação pública. Preserva essas
  // linhas como foram digitadas e torna as unidades disponíveis no seletor.
  db.execute("""
    INSERT INTO unidades(nome,sigla)
    SELECT DISTINCT unidade,unidade FROM linhas_compra WHERE trim(unidade) <> ''
    ORDER BY unidade ON CONFLICT(sigla) DO NOTHING;
  """);
}

extension UnidadesLocais on ListasStore {
  List<Unidade> unidades() => [
    for (final row in _db.select('SELECT nome,sigla FROM unidades ORDER BY id'))
      (nome: row['nome'] as String, sigla: row['sigla'] as String),
  ];

  Unidade cadastrarUnidade(String nome, String sigla) {
    final unidade = (nome: nome.trim(), sigla: sigla.trim());
    if (unidade.nome.isEmpty || unidade.sigla.isEmpty) {
      throw const CondicaoDaCompra('Informe o nome e a sigla.');
    }
    _alterar(() {
      _db.execute(
        'INSERT INTO unidades(nome,sigla) VALUES(?,?) ON CONFLICT(sigla) DO NOTHING',
        [unidade.nome, unidade.sigla],
      );
      if (_db.updatedRows == 0) {
        throw const CondicaoDaCompra('Já existe uma unidade com essa sigla.');
      }
    });
    return unidade;
  }
}
