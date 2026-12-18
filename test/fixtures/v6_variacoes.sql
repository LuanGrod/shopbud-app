ALTER TABLE linhas_compra RENAME TO linhas_v5;
CREATE TABLE linhas_compra (
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 corredor_id INTEGER NOT NULL REFERENCES percurso_compra(id) ON DELETE CASCADE,
 produto_id INTEGER NOT NULL, nome TEXT NOT NULL, posicao INTEGER NOT NULL,
 quantidade_milesimos INTEGER NOT NULL DEFAULT 0 CHECK(typeof(quantidade_milesimos)='integer' AND quantidade_milesimos>=0),
 preco_centavos INTEGER CHECK(preco_centavos>=0),
 unidade TEXT NOT NULL DEFAULT 'un' CHECK(trim(unidade)<>''),
 marca TEXT NOT NULL DEFAULT '', embalagem TEXT NOT NULL DEFAULT '', observacao TEXT NOT NULL DEFAULT '',
 UNIQUE(corredor_id,posicao)
);
INSERT INTO linhas_compra(id,corredor_id,produto_id,nome,posicao,quantidade_milesimos,preco_centavos)
 SELECT id,corredor_id,produto_id,nome,posicao,quantidade*1000,preco_centavos FROM linhas_v5;
DROP TABLE linhas_v5;
PRAGMA user_version=6;
