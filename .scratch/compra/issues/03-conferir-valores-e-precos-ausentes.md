# C03 · Conferir valores e preços ausentes

Status: concluído

Blocked by: [C02](02-marcar-produtos-e-acrescentar-variacoes.md)

As decisões de produto necessárias estão confirmadas.

## Objetivo e contexto

Como pessoa que faz compras, quero acompanhar subtotal e total durante a compra para corrigir valores ainda na loja. Iniciar pela lista, percorrer um corredor por tela, abrir detalhes em painel inferior e revisar no caixa. A home reflete imediatamente a existência de uma compra ativa.

## Escopo e aceite

- [x] No modo unitário multiplicar pela quantidade na unidade do preço. No modo total usar diretamente o valor informado, inclusive preço de atacado. Embalagem e quantidade são independentes. Salvar preço preserva quantidade.

- [x] Fixar subtotal do corredor e total geral. Quantidade positiva sem preço exibe “Não informado”. Somar apenas valores conhecidos e indicar total parcial. Contagem abre afetados de todos os corredores.

## Como verificar

- Coca a R$ 10 em Bebidas e 5 detergentes a R$ 2 em Limpeza dão R$ 10 por corredor e R$ 20 no total fixo. Para 630 g a R$ 28,35 no modo total exibir R$ 45/kg mantendo R$ 28,35. [T-C03-01](../../../docs/testes.md#t-c03-01)

- Com duas linhas sem preço em corredores distintos conferir “Aguardando preços”, informar R$ 7,29 em uma com dois pacotes e ver R$ 14,58 parcial. Abrir a contagem e zerar a outra linha. O total passa a completo. Zerar os pacotes retira R$ 14,58. [T-C03-02](../../../docs/testes.md#t-c03-02)

## Referências

[Especificação](../spec.md#c03) · [ADR 0003](../../../docs/adr/0003-dinheiro-quantidade-e-apresentacao.md) · [Questões de produto](../../../docs/questoes.md)

## Comentários

Implementação em `f5ec0b5`. Preços em centavos, quantidades em milésimos da unidade e cálculos com inteiros de precisão arbitrária preservam frações até arredondar cada linha. O painel permite preço por unidade, por kg/L quando aplicável e total da linha. O rodapé abre as pendências de todos os corredores para correção.

As revisões independentes de aceite e qualidade identificaram duas lacunas: o zero de bases anteriores precisava de reconfirmação, e a interação de correção dos pacotes e do peso precisava ser exercitada pela interface. A correção `464f5c9` preserva o valor legado no campo e o mantém pendente até confirmação. Os testes exercitam R$ 20 entre dois corredores, R$ 14,58 parcial e completo, alteração para quantidade zero, edição de 630 g para 700 g no modo total, migração/reabertura e aritmética acima da faixa de int64. Formatação e análise aprovadas. Os 40 testes passaram no notebook.
