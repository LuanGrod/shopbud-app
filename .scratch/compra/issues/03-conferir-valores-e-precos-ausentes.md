# C03 · Conferir valores e preços ausentes

Status: needs-info

Blocked by: [C02](02-marcar-produtos-e-acrescentar-variacoes.md)

Decisão humana antes de concluir — Q2, Q4, Q5. Prosseguir nos critérios independentes.

## Objetivo e contexto

Como pessoa que faz compras, quero acompanhar subtotal e total durante a compra para corrigir valores ainda na loja. Iniciar pela lista, percorrer um corredor por tela, abrir detalhes em painel inferior e revisar no caixa. A home reflete imediatamente a existência de uma compra ativa.

## Escopo e aceite

- [ ] No modo unitário multiplicar pela quantidade na unidade do preço. No modo total usar diretamente o valor informado, inclusive preço de atacado. Embalagem e quantidade são independentes. Salvar preço preserva quantidade.

- [ ] Fixar subtotal do corredor e total geral. Quantidade positiva sem preço exibe “Não informado”. Somar apenas valores conhecidos e indicar total parcial. Contagem abre afetados de todos os corredores.

## Como verificar

- Coca a R$ 10 em Bebidas e 5 detergentes a R$ 2 em Limpeza dão R$ 10 por corredor e R$ 20 no total fixo. Para 630 g a R$ 28,35 no modo total exibir R$ 45/kg mantendo R$ 28,35. [T-C03-01](../../../docs/testes.md#t-c03-01)

- Com duas linhas sem preço em corredores distintos conferir “Aguardando preços”, informar R$ 7,29 em uma com dois pacotes e ver R$ 14,58 parcial. Abrir a contagem e zerar a outra linha. O total passa a completo. Zerar os pacotes retira R$ 14,58. [T-C03-02](../../../docs/testes.md#t-c03-02)

## Referências

[Especificação](../spec.md#c03) · [ADR 0003](../../../docs/adr/0003-dinheiro-quantidade-e-apresentacao.md) · [Questões de produto](../../../docs/questoes.md)
