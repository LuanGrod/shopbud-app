# P03 · Ver gastos por período

Status: concluído

Blocked by: [H01](../../caixa/issues/01-confirmar-no-caixa-uma-unica-vez.md)

As decisões de produto necessárias estão confirmadas.

## Objetivo e contexto

Como pessoa que faz compras, quero acompanhar a evolução dos gastos em um intervalo. Separar Produtos das consultas de Dashboard e Histórico. A busca abre o detalhe do produto. O período do Dashboard afeta total e série juntos. Abas inferiores são uma proposta de navegação.

## Escopo e aceite

- [x] Exibir total e gráfico de linha. Filtro único de período: mês atual, últimos 30 dias, três meses, seis meses, ano atual, ano civil anterior completo, período completo e personalizado inclusivo. Considerar uma vez cada valor final confirmado pela data.

## Como verificar

- Com compras de R$ 10 e R$ 20 nas datas-limite e uma externa, filtrar intervalo inclusivo e obter R$ 30. Soma dos pontos deve dar R$ 30. Testar os oito períodos, intervalo vazio a R$ 0 e início posterior ao fim com correção. [T-P03-01](../../../docs/testes.md#t-p03-01)

## Referências

[Especificação](../spec.md#p03) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [ADR 0003](../../../docs/adr/0003-dinheiro-quantidade-e-apresentacao.md) · [Questões de produto](../../../docs/questoes.md)

## Comentários

Implementado em `715acbb`. O dashboard soma os pagamentos confirmados em centavos exatos e inclui intervalos sem gasto na linha. Os filtros móveis de três e seis meses terminam hoje e começam no dia seguinte à data correspondente do mês inicial deslocado, ajustada ao fim desse mês quando necessário. Os pontos são diários até 31 dias, semanais até 120 dias e mensais (ou agrupados em blocos de meses para séries longas).

As duas auditorias identificaram falha ao reabrir um ano anterior a 1000 e uma consulta repetida quando a aparência mudava. A correção `23f2293` preserva a data, usa cursor com índice parcial do esquema v13 e mantém o resultado até mudar o filtro, os dados ou retomar o app. Testes incluíram dezembro de 2026 e as duas fronteiras de 2025, ano bissexto, zero, soma/pago divergentes, pagamento maior que int64 e correção de intervalo invertido na tela.

Os 66 testes passaram no notebook, junto com a análise estática e a formatação. A conferência física do gráfico foi concentrada em A06.
