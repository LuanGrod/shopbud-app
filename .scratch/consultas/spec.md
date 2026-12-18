# Encontrar produtos, preços e gastos

Status: ready-for-agent

## Problema

Preciso localizar um produto por pistas diferentes e distinguir seu preço do gasto total da loja.

## Solução e percurso

Separar Produtos das consultas de Dashboard e Histórico. A busca abre o detalhe do produto. O período do Dashboard afeta total e série juntos. Abas inferiores são uma proposta de navegação.

## Histórias

1. Como pessoa que faz compras, quero encontrar tanto um produto já comprado quanto um que ainda está só na lista.

2. Como pessoa que faz compras, quero ver o preço de referência sem sair do campo de preço.

3. Como pessoa que faz compras, quero acompanhar a evolução dos gastos em um intervalo.

## Regras, estados e critérios de aceite

<a id="p01"></a>

### História 1 · Buscar e consultar o produto

- Uma busca normalizada cobre nome, marca, observação e loja. Incluir produtos só vinculados. Permitir corrigir catálogo, preservar histórico e omitir exclusão na consulta dos já comprados.

- Detalhe cronológico por data, loja, quantidade, unidade e preço pago. Contar compras distintas por identidade do produto.

<a id="p02"></a>

### História 2 · Consultar menor e último preço comparável

- No painel de preço mostrar menor com loja e data acima do teclado antes de digitar. No detalhe oferecer também último comparável. Referências vêm de finalizadas. Mostrar diferença ou ausência de histórico sem preencher preço atual.

- Comparar o mesmo produto, mesma apresentação e mesma marca. Se ambas as marcas estiverem vazias, exigir unidade e apresentação coincidentes. Em empate de menor preço, usar a ocorrência mais recente. Mostrar “Ainda sem histórico de preço” quando cabível.

- Exibir o valor final pago separadamente dos preços individuais. Em dados históricos compatíveis com preço ausente, sinalizar “Não informado”, omitir essa linha de recordes e indicar subtotal parcial.

<a id="p03"></a>

### História 3 · Ver gastos por período

- Exibir total e gráfico de linha. Filtro único de período: mês atual, últimos 30 dias, três meses, seis meses, ano atual, ano civil anterior completo, período completo e personalizado inclusivo. Considerar uma vez cada valor final confirmado pela data.

## Dados e transições

[Modelo relacional, cardinalidades e transições](../../docs/modelo.md). Os critérios de cada história definem os resultados visíveis das operações.

## Acessibilidade e falhas

Descrever os pontos do gráfico com data e valor para o leitor de tela. Usar texto para diferenças de preço. Preservar o foco ao abrir um resultado. Se uma edição não puder ser gravada, manter os dados anteriores e permitir corrigir ou tentar novamente.

## Estratégia de testes

[Plano por história, com entradas e resultados esperados](../../docs/testes.md). Exercitar as telas públicas, comparar dados antes e depois da reabertura e validar o caminho de erro indicado em cada caso.

## Limites e questões

Sem filtros extras de produtos, comparação proporcional entre embalagens, comparador de mercados ou exportação. [Decisões pendentes](../../docs/questoes.md).
