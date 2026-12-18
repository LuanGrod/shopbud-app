part of '../listas/listas_store.dart';

typedef Unidade = ({String nome, String sigla});

String _chaveSigla(String sigla) =>
    removeDiacritics(sigla.toLowerCase())
        .replaceAll(RegExp(r'\p{M}', unicode: true), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

void _migrarUnidades(Database db) {
  db.execute('''
    CREATE TABLE unidades (
      id INTEGER PRIMARY KEY,
      chave TEXT NOT NULL UNIQUE CHECK(chave <> ''),
      nome TEXT NOT NULL CHECK(trim(nome) <> ''),
      sigla TEXT NOT NULL CHECK(trim(sigla) <> '')
    );
  ''');
  for (final (nome, sigla) in const [
    ('Unidade', 'un'),
    ('Pacote', 'pacote'),
    ('Caixa', 'caixa'),
    ('Dúzia', 'dúzia'),
    ('Grama', 'g'),
    ('Quilograma', 'kg'),
    ('Mililitro', 'ml'),
    ('Litro', 'L'),
  ]) {
    db.execute('INSERT INTO unidades(chave,nome,sigla) VALUES(?,?,?)', [
      _chaveSigla(sigla),
      nome,
      sigla,
    ]);
  }
  // A v6 também aceitava siglas livres na operação pública. Preserva essas
  // linhas como foram digitadas e torna as unidades disponíveis no seletor.
  for (final row in db.select(
    'SELECT DISTINCT unidade FROM linhas_compra ORDER BY unidade',
  )) {
    final sigla = row['unidade'] as String;
    final chave = _chaveSigla(sigla);
    if (chave.isNotEmpty) {
      db.execute(
        'INSERT INTO unidades(chave,nome,sigla) VALUES(?,?,?) ON CONFLICT(chave) DO NOTHING',
        [chave, sigla, sigla],
      );
    }
  }
}

extension UnidadesLocais on ListasStore {
  List<Unidade> unidades() => [
    for (final row in _db.select('SELECT nome,sigla FROM unidades ORDER BY id'))
      (nome: row['nome'] as String, sigla: row['sigla'] as String),
  ];

  Unidade cadastrarUnidade(String nome, String sigla) {
    final unidade = (nome: nome.trim(), sigla: sigla.trim());
    final chave = _chaveSigla(unidade.sigla);
    if (unidade.nome.isEmpty || chave.isEmpty) {
      throw const CondicaoDaCompra('Informe o nome e a sigla.');
    }
    _alterar(() {
      _db.execute(
        'INSERT INTO unidades(chave,nome,sigla) VALUES(?,?,?) ON CONFLICT(chave) DO NOTHING',
        [chave, unidade.nome, unidade.sigla],
      );
      if (_db.updatedRows == 0) {
        throw const CondicaoDaCompra('Já existe uma unidade com essa sigla.');
      }
    });
    return unidade;
  }
}
