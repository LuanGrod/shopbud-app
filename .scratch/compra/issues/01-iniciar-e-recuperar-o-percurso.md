# C01 · Iniciar e recuperar o percurso

Status: ready-for-agent

Blocked by: [L02](../../listas/issues/02-vincular-produtos-do-catalogo.md)

A regra Q9 foi confirmada. Orientar a criar um corredor se a lista estiver sem corredores. Um corredor vazio permite iniciar.

## Objetivo e contexto

Como pessoa que faz compras, quero retomar uma única compra no ponto onde parei. Iniciar pela lista, percorrer um corredor por tela, abrir detalhes em painel inferior e revisar no caixa. A home reflete imediatamente a existência de uma compra ativa.

## Escopo e aceite

- [ ] Só iniciar a partir de uma lista. Copiar nome, corredores e produtos com quantidade zero e preço ausente. Garantir exclusividade mesmo com dois pedidos.

- [ ] Um corredor por tela com anterior, seletor central e próximo. Passar por vazios e pendências. Salvar cada alteração e o corredor. Home permite continuar ou descartar com confirmação.

- [ ] Se já existe compra ativa, oferecer retomada ou descarte confirmado antes de começar outra.

## Como verificar

- Tentar iniciar sem modelo, criar um e tocar iniciar duas vezes. Editar depois o modelo e verificar que o percurso copiado continua o mesmo. [T-C01-01](../../../docs/testes.md#t-c01-01)

- Saltar até Padaria vazia, encerrar o processo e retomar ali. Voltar a Bebidas, cancelar descarte, depois confirmar. Verificar catálogo e modelo intactos, sem gasto e com início liberado. [T-C01-02](../../../docs/testes.md#t-c01-02)

- Tentar iniciar por outra filial com carrinho em andamento. Cancelar descarte e recuperar os mesmos dados. Confirmar descarte e iniciar pela segunda filial. [T-C01-03](../../../docs/testes.md#t-c01-03)

## Referências

[Especificação](../spec.md#c01) · [ADR 0001](../../../docs/adr/0001-persistencia-local-e-evolucao.md) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [Questões de produto](../../../docs/questoes.md)
