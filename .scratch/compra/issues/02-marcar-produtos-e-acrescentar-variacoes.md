# C02 · Marcar produtos e acrescentar variações

Status: ready-for-agent

Blocked by: [C01](01-iniciar-e-recuperar-o-percurso.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero marcar o que levei e distinguir marcas dentro do mesmo corredor. Iniciar pela lista, percorrer um corredor por tela, abrir detalhes em painel inferior e revisar no caixa. A home reflete imediatamente a existência de uma compra ativa.

## Escopo e aceite

- [ ] Menos, quantidade editável e mais mantêm a linha no lugar. Zero deixa pendente. Nome ou reticências abrem detalhes de marca, unidade, embalagem, preço e observação.

- [ ] Adicionar no fim abre formulário completo no corredor atual, também vazio. Produto novo inicia com uma unidade. Aceitar marcas e embalagens em linhas independentes.

- [ ] Persistir cada edição confirmada junto à posição. Ao reabrir, recuperar preço, unidade, marca, quantidade e pendências.

## Como verificar

- Em uma linha ir de zero a dois, editar diretamente para cinco e voltar a zero. Confirmar posição e abrir detalhes pelos dois caminhos. Recusar quantidade negativa ou inválida sem perder a anterior. [T-C02-01](../../../docs/testes.md#t-c02-01)

- Em corredor vazio adicionar macarrão Renata, depois Dona Benta. Editar e remover apenas Renata. Tornar Dona Benta pendente. Reabrir e conferir marca, posição e quantidade. [T-C02-02](../../../docs/testes.md#t-c02-02)

- Editar uma variação no segundo corredor, deixar outra zerada e encerrar o processo sem usar botão Salvar compra. Reabrir no mesmo corredor e conferir todos os campos. [T-C02-03](../../../docs/testes.md#t-c02-03)

## Referências

[Especificação](../spec.md#c02) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [ADR 0003](../../../docs/adr/0003-dinheiro-quantidade-e-apresentacao.md) · [Questões de produto](../../../docs/questoes.md)
