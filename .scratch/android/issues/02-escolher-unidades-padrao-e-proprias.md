# A02 · Escolher unidades padrão e próprias

Status: ready-for-agent

Blocked by: [C02](../../compra/issues/02-marcar-produtos-e-acrescentar-variacoes.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero registrar a unidade em que compro um produto. Apresentar o tutorial na primeira abertura. Configurações reúne preferências e ajuda. Acionar microfone ou câmera no campo correspondente abre uma revisão local antes da gravação.

## Escopo e aceite

- [ ] Oferecer un, pacote, caixa, dúzia, g, kg, ml e L. Permitir unidade personalizada por nome e sigla, persistida para seleção posterior.

## Como verificar

- Cadastrar bandeja com sigla bdj, reabrir o painel e registrar duas bandejas. Verificar que embalagem por bandeja pode mudar independentemente da quantidade. Rejeitar nome ou sigla em branco. [T-A02-01](../../../docs/testes.md#t-a02-01)

## Referências

[Especificação](../spec.md#a02) · [ADR 0003](../../../docs/adr/0003-dinheiro-quantidade-e-apresentacao.md) · [Questões de produto](../../../docs/questoes.md)
