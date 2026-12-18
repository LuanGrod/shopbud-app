-- Esquema anterior a C02, extraído do commit 4d12ff7.
CREATE TABLE listas (
  id INTEGER PRIMARY KEY, nome TEXT NOT NULL CHECK(trim(nome) <> '')
);
CREATE TABLE corredores (
  id INTEGER PRIMARY KEY,
  lista_id INTEGER NOT NULL REFERENCES listas(id) ON DELETE CASCADE,
  nome TEXT NOT NULL CHECK(trim(nome) <> ''),
  posicao INTEGER NOT NULL,
  UNIQUE(lista_id, posicao)
);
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
CREATE TABLE preferencias(id INTEGER PRIMARY KEY CHECK(id=1), tema TEXT NOT NULL DEFAULT 'sistema', tutorial_visto INTEGER NOT NULL DEFAULT 0);
            INSERT INTO preferencias(id) VALUES(1);
CREATE TABLE compras (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  lista_origem INTEGER REFERENCES listas(id) ON DELETE SET NULL,
  loja TEXT NOT NULL,
  estado TEXT NOT NULL DEFAULT 'ativa',
  posicao_atual INTEGER NOT NULL
);
CREATE UNIQUE INDEX uma_compra_ativa ON compras(estado) WHERE estado='ativa';
CREATE TABLE percurso_compra (
  id INTEGER PRIMARY KEY, compra_id INTEGER NOT NULL REFERENCES compras(id) ON DELETE CASCADE,
  nome TEXT NOT NULL, posicao INTEGER NOT NULL, UNIQUE(compra_id,posicao)
);
CREATE TABLE linhas_compra (
  id INTEGER PRIMARY KEY, corredor_id INTEGER NOT NULL REFERENCES percurso_compra(id) ON DELETE CASCADE,
  produto_id INTEGER NOT NULL, nome TEXT NOT NULL, posicao INTEGER NOT NULL,
  quantidade INTEGER NOT NULL DEFAULT 0 CHECK(quantidade>=0), preco_centavos INTEGER,
  UNIQUE(corredor_id,posicao)
);
INSERT INTO listas VALUES(1,'Loja');
INSERT INTO corredores VALUES(1,1,'Entrada',0);
INSERT INTO produtos VALUES(4,'Farinha','farinha');
INSERT INTO vinculos VALUES(1,4,0);
INSERT INTO compras VALUES(1,1,'Loja','ativa',0);
INSERT INTO percurso_compra VALUES(8,1,'Entrada',0);
INSERT INTO linhas_compra VALUES(17,8,4,'Farinha',2,5,1299);
PRAGMA user_version=5;
