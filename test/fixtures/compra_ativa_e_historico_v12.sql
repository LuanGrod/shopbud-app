-- Base de ensaio criada pelas operações públicas do Shopbud em 12bfa99.
BEGIN TRANSACTION;
CREATE TABLE compras (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    lista_origem INTEGER REFERENCES listas(id) ON DELETE SET NULL,
    loja TEXT NOT NULL,
    estado TEXT NOT NULL DEFAULT 'ativa',
    posicao_atual INTEGER NOT NULL
  , origem_copiada INTEGER, confirmado_em INTEGER, soma_centavos TEXT, pago_centavos TEXT);
INSERT INTO "compras" VALUES(1,NULL,'Filial ensaio','finalizada',0,1,1797638337688,'2000','1900');
INSERT INTO "compras" VALUES(2,1,'Filial ensaio','ativa',1,1,NULL,NULL,NULL);
CREATE TABLE corredores (
                id INTEGER PRIMARY KEY,
                lista_id INTEGER NOT NULL REFERENCES listas(id) ON DELETE CASCADE,
                nome TEXT NOT NULL CHECK(trim(nome) <> ''),
                posicao INTEGER NOT NULL,
                UNIQUE(lista_id, posicao)
              );
INSERT INTO "corredores" VALUES(1,1,'Bebidas',0);
INSERT INTO "corredores" VALUES(2,1,'Padaria',1);
CREATE TABLE linhas_compra (
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 corredor_id INTEGER NOT NULL REFERENCES percurso_compra(id) ON DELETE CASCADE,
 produto_id INTEGER NOT NULL, nome TEXT NOT NULL, posicao INTEGER NOT NULL,
 quantidade_milesimos INTEGER NOT NULL DEFAULT 0 CHECK(typeof(quantidade_milesimos)='integer' AND quantidade_milesimos>=0),
 preco_centavos INTEGER CHECK(preco_centavos>=0),
 unidade TEXT NOT NULL DEFAULT 'un' CHECK(trim(unidade)<>''),
 marca TEXT NOT NULL DEFAULT '', embalagem TEXT NOT NULL DEFAULT '', observacao TEXT NOT NULL DEFAULT '', modo_preco TEXT NOT NULL DEFAULT 'unitario' CHECK(modo_preco IN ('unitario','porReferencia','total')), zero_confirmado INTEGER NOT NULL DEFAULT 0 CHECK(zero_confirmado IN (0,1)), subtotal_centavos TEXT,
 UNIQUE(corredor_id,posicao)
);
INSERT INTO "linhas_compra" VALUES(1,1,1,'Suco',0,2000,1000,'un','A','1 L','','unitario',0,'2000');
INSERT INTO "linhas_compra" VALUES(2,3,1,'Suco',0,3000,500,'un','B','1 L','aguardando','unitario',0,NULL);
CREATE TABLE listas (
                id INTEGER PRIMARY KEY, nome TEXT NOT NULL CHECK(trim(nome) <> '')
              );
INSERT INTO "listas" VALUES(1,'Filial ensaio');
CREATE TABLE origem_etapa (
 etapa INTEGER PRIMARY KEY REFERENCES percurso_compra(id) ON DELETE CASCADE,
 corredor INTEGER NOT NULL REFERENCES corredores(id) ON DELETE CASCADE
);
INSERT INTO "origem_etapa" VALUES(3,1);
INSERT INTO "origem_etapa" VALUES(4,2);
CREATE TABLE percurso_compra (
    id INTEGER PRIMARY KEY, compra_id INTEGER NOT NULL REFERENCES compras(id) ON DELETE CASCADE,
    nome TEXT NOT NULL, posicao INTEGER NOT NULL, UNIQUE(compra_id,posicao)
  );
INSERT INTO "percurso_compra" VALUES(1,1,'Bebidas',0);
INSERT INTO "percurso_compra" VALUES(2,1,'Padaria',1);
INSERT INTO "percurso_compra" VALUES(3,2,'Bebidas',0);
INSERT INTO "percurso_compra" VALUES(4,2,'Padaria',1);
CREATE TABLE preferencias(id INTEGER PRIMARY KEY CHECK(id=1), tema TEXT NOT NULL DEFAULT 'sistema', tutorial_visto INTEGER NOT NULL DEFAULT 0);
INSERT INTO "preferencias" VALUES(1,'sistema',0);
CREATE TABLE produtos (
    id INTEGER PRIMARY KEY,
    nome TEXT NOT NULL CHECK(trim(nome) <> ''),
    chave TEXT NOT NULL
  );
INSERT INTO "produtos" VALUES(1,'Suco','suco');
CREATE TABLE produtos_iniciais (
 compra INTEGER NOT NULL REFERENCES compras(id) ON DELETE CASCADE,
 produto INTEGER NOT NULL,
 PRIMARY KEY(compra, produto)
);
INSERT INTO "produtos_iniciais" VALUES(2,1);
CREATE TABLE unidades (
      id INTEGER PRIMARY KEY,
      nome TEXT NOT NULL CHECK(trim(nome) <> ''),
      sigla TEXT NOT NULL UNIQUE CHECK(trim(sigla) <> '')
    );
INSERT INTO "unidades" VALUES(1,'Unidade','un');
INSERT INTO "unidades" VALUES(2,'Pacote','pacote');
INSERT INTO "unidades" VALUES(3,'Caixa','caixa');
INSERT INTO "unidades" VALUES(4,'Dúzia','dúzia');
INSERT INTO "unidades" VALUES(5,'Grama','g');
INSERT INTO "unidades" VALUES(6,'Quilograma','kg');
INSERT INTO "unidades" VALUES(7,'Mililitro','ml');
INSERT INTO "unidades" VALUES(8,'Litro','L');
CREATE TABLE vinculos (
    corredor_id INTEGER NOT NULL REFERENCES corredores(id) ON DELETE CASCADE,
    produto_id INTEGER NOT NULL REFERENCES produtos(id),
    posicao INTEGER NOT NULL,
    PRIMARY KEY(corredor_id, produto_id),
    UNIQUE(corredor_id, posicao)
  );
INSERT INTO "vinculos" VALUES(1,1,0);
CREATE INDEX produtos_chave ON produtos(chave);
CREATE UNIQUE INDEX uma_compra_ativa ON compras(estado) WHERE estado='ativa';
DELETE FROM "sqlite_sequence";
INSERT INTO "sqlite_sequence" VALUES('linhas_compra',2);
INSERT INTO "sqlite_sequence" VALUES('compras',2);
COMMIT;
PRAGMA user_version = 12;
