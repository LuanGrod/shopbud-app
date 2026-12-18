# C01 · Iniciar e recuperar o percurso

Status: concluído

Blocked by: [L02](../../listas/issues/02-vincular-produtos-do-catalogo.md)

A regra Q9 foi confirmada. Orientar a criar um corredor se a lista estiver sem corredores. Um corredor vazio permite iniciar.

## Objetivo e contexto

Como pessoa que faz compras, quero retomar uma única compra no ponto onde parei. Iniciar pela lista, percorrer um corredor por tela, abrir detalhes em painel inferior e revisar no caixa. A home reflete imediatamente a existência de uma compra ativa.

## Escopo e aceite

- [x] Só iniciar a partir de uma lista. Copiar nome, corredores e produtos com quantidade zero e preço ausente. Garantir exclusividade mesmo com dois pedidos.

- [x] Um corredor por tela com anterior, seletor central e próximo. Passar por vazios e pendências. Salvar cada alteração e o corredor. Home permite continuar ou descartar com confirmação.

- [x] Se já existe compra ativa, oferecer retomada ou descarte confirmado antes de começar outra.

## Como verificar

- Tentar iniciar sem modelo, criar um e tocar iniciar duas vezes. Editar depois o modelo e verificar que o percurso copiado continua o mesmo. [T-C01-01](../../../docs/testes.md#t-c01-01)

- Saltar até Padaria vazia, encerrar o processo e retomar ali. Voltar a Bebidas, cancelar descarte, depois confirmar. Verificar catálogo e modelo intactos, sem gasto e com início liberado. [T-C01-02](../../../docs/testes.md#t-c01-02)

- Tentar iniciar por outra filial com carrinho em andamento. Cancelar descarte e recuperar os mesmos dados. Confirmar descarte e iniciar pela segunda filial. [T-C01-03](../../../docs/testes.md#t-c01-03)

## Referências

[Especificação](../spec.md#c01) · [ADR 0001](../../../docs/adr/0001-persistencia-local-e-evolucao.md) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [Questões de produto](../../../docs/questoes.md)

## Comentários

Implementação em `7b11864`. A base v5 guarda a filial e o percurso copiados, inclusive corredores vazios e produtos pendentes. O índice de exclusividade e as transações protegem início e substituição. A edição ou exclusão do modelo preserva a sessão ativa.

Na auditoria, a revisão de qualidade identificou o risco de ler cabeçalho e linhas de sessões diferentes durante uma troca concorrente e imprecisões no esquema de teste da base v2. A revisão de aceite pediu exercitar cancelamento e retomada ao iniciar por outra filial, além de confirmar descarte pela home. Correções em `fbe379f`. No notebook, análise, formatação e 26 testes aprovados. Os testes de C01 cobrem reabertura da base, duas conexões, rollback por falha induzida, navegação, retomada e descarte. Encerramento do processo Android será verificado no A06.
