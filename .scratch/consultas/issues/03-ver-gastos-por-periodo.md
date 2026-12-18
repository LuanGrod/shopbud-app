# P03 · Ver gastos por período

Status: ready-for-agent

Blocked by: [H01](../../caixa/issues/01-confirmar-no-caixa-uma-unica-vez.md)

As decisões de produto necessárias estão confirmadas.

## Objetivo e contexto

Como pessoa que faz compras, quero acompanhar a evolução dos gastos em um intervalo. Separar Produtos das consultas de Dashboard e Histórico. A busca abre o detalhe do produto. O período do Dashboard afeta total e série juntos. Abas inferiores são uma proposta de navegação.

## Escopo e aceite

- [ ] Exibir total e gráfico de linha. Filtro único de período: mês atual, últimos 30 dias, três meses, seis meses, ano atual, ano civil anterior completo, período completo e personalizado inclusivo. Considerar uma vez cada valor final confirmado pela data.

## Como verificar

- Com compras de R$ 10 e R$ 20 nas datas-limite e uma externa, filtrar intervalo inclusivo e obter R$ 30. Soma dos pontos deve dar R$ 30. Testar os oito períodos, intervalo vazio a R$ 0 e início posterior ao fim com correção. [T-P03-01](../../../docs/testes.md#t-p03-01)

## Referências

[Especificação](../spec.md#p03) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [ADR 0003](../../../docs/adr/0003-dinheiro-quantidade-e-apresentacao.md) · [Questões de produto](../../../docs/questoes.md)
