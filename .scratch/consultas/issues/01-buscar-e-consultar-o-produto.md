# P01 · Buscar e consultar o produto

Status: concluído

Blocked by: [H01](../../caixa/issues/01-confirmar-no-caixa-uma-unica-vez.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero encontrar tanto um produto já comprado quanto um que ainda está só na lista. Separar Produtos das consultas de Dashboard e Histórico. A busca abre o detalhe do produto. O período do Dashboard afeta total e série juntos. Abas inferiores são uma proposta de navegação.

## Escopo e aceite

- [x] Uma busca normalizada cobre nome, marca, observação e loja. Incluir produtos só vinculados. Permitir corrigir catálogo, preservar histórico e omitir exclusão na consulta dos já comprados.

- [x] Detalhe cronológico por data, loja, quantidade, unidade e preço pago. Contar compras distintas por identidade do produto.

## Como verificar

- Buscar Assaí para achar produto nunca comprado. Buscar Nestlé, nome com acento e trecho de observação. Cada produto aparece uma vez. Corrigir o nome e conferir grafia anterior no registro. [T-P01-01](../../../docs/testes.md#t-p01-01)

- Finalizar duas marcas de macarrão na mesma compra. Abrir o produto e ver duas variações e uma compra. Nova ocorrência em outra compra aumenta a contagem para duas. [T-P01-02](../../../docs/testes.md#t-p01-02)

## Referências

[Especificação](../spec.md#p01) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [ADR 0004](../../../docs/adr/0004-identidade-compartilhada-e-intercambio.md) · [Questões de produto](../../../docs/questoes.md)

## Comentários

Implementação em `a27907c` e ajustes após auditoria em `ac14c26`. A lista de resultados reúne as identidades correspondentes aos quatro campos. O detalhe agrupa as variações por compra e lê os dados congelados da época. A auditoria de aceite apontou falta de evidência de foco, recuperação de falha e reabertura: a jornada agora abre Produtos pela home, bloqueia a escrita por uma segunda conexão SQLite, tenta salvar novamente, verifica o foco da busca e reabre a base em arquivo. A auditoria de qualidade levou ao compartilhamento da leitura da variação histórica com H03. O custo da busca em históricos de grande volume continua sem medição no S24. A suíte de 52 testes, a análise e a formatação passaram no notebook. Validação física concentrada no A06.
