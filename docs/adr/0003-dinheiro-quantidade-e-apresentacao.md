# 0003 · Dinheiro, quantidade e apresentação

**Status** — Proposta técnica, políticas em aberto.

## Contexto

Há preços por unidade e totais digitados para peso, volume ou embalagem. Frações de centavo e medidas de famílias diferentes afetam as consultas.

## Opções e motivação

Ponto flutuante binário simplifica a entrada mas dificulta reproduzir centavos. Decimal exato ou inteiros escalados preservam o valor digitado.

Propor centavos para dinheiro e escala explícita para medidas. Guardar modo de entrada e base do preço. Calcular a referência por kg ou L com precisão suficiente antes da formatação. Converter g/kg e ml/L somente dentro da dimensão. Unidade personalizada sem equivalência declarada compara apenas consigo mesma.

## Consequências, riscos e verificação

Congelar no registro quantidade, unidade, embalagem, preço de entrada e subtotal. Revisar escala de unidades fracionárias, arredondamento e alteração de quantidade antes de fixar o formato persistido.

[Fontes do projeto](../README.md)
