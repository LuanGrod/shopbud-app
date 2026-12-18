# 0003 · Dinheiro, quantidade e apresentação

**Status** — Representação implementada em C02/C03; políticas Q2, Q3, Q4 e Q5 confirmadas.

## Contexto

Há preços por unidade e totais digitados para peso, volume ou embalagem. Frações de centavo e medidas de famílias diferentes afetam as consultas.

## Opções e motivação

Ponto flutuante binário simplifica a entrada mas dificulta reproduzir centavos. Decimal exato ou inteiros escalados preservam o valor digitado.

O carrinho persiste dinheiro em centavos e quantidades em milésimos da unidade selecionada. Multiplicações e somas usam inteiros de precisão arbitrária em memória. Guardar modo de entrada e base do preço. Calcular a referência por kg ou L com precisão suficiente antes da formatação. Converter g/kg e ml/L somente dentro da dimensão. Unidade personalizada sem equivalência declarada compara apenas consigo mesma.

## Consequências, riscos e verificação

Congelar no registro quantidade, unidade, embalagem, preço de entrada e subtotal. Q4 confirmada: arredondar cada linha ao centavo mais próximo, com metade para cima. Somar os subtotais já arredondados. Q5 confirmada: no modo total, uma mudança na quantidade preserva o valor pago da linha e recalcula o preço equivalente.

[Fontes do projeto](../README.md)
