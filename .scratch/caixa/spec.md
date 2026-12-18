# Fechar a compra e consultar o comprovante

Status: ready-for-agent

## Problema

Quero corrigir o carrinho antes de gravar um gasto definitivo e reutilizar a lista sem perder a memória da compra.

## Solução e percurso

Revisar por corredor, corrigir na própria compra, escolher o destino dos produtos e confirmar o aviso definitivo. A confirmação bem-sucedida libera a home e disponibiliza o registro no histórico.

## Histórias

1. Como pessoa que faz compras, quero corrigir o carrinho e registrar uma compra definitiva com valores completos.

2. Como pessoa que faz compras, quero aproveitar produtos novos sem alterar a compra já registrada.

3. Como pessoa que faz compras, quero rever o que paguei mesmo depois de mudar meus modelos.

## Regras, estados e critérios de aceite

<a id="h01"></a>

### História 1 · Confirmar no caixa uma única vez

- Mostrar loja, itens por corredor, pendências, preços ausentes, soma dos itens e valor final pago. Sugerir a soma como pago. Se a pessoa alterar o valor pago, exigir confirmação explícita e preservar a soma. Bloquear se não houver variação positiva ou se qualquer variação positiva carecer de preço. Permitir voltar, corrigir ou remover antes do aviso definitivo.

- Gravar uma única vez, liberar a próxima compra e preservar por padrão modelo e pendentes. Nenhuma edição, exclusão ou desconto no registro confirmado.

- Reutilizar a lista inicia outra compra zerada, sem alterar o gasto registrado.

<a id="h02"></a>

### História 2 · Reaproveitar produtos ao finalizar

- Oferecer manter modelo, incorporar novos selecionados ou criar modelo com os comprados pedindo a nova loja. Transferir estrutura sem quantidades, gastos ou marcas como linhas de compra.

- A compra ativa continua independente se o modelo de origem mudar ou sumir. A opção de preservar continua disponível.

<a id="h03"></a>

### História 3 · Consultar uma compra como ocorreu

- Ordenar compras por data com loja e valor pago. Abrir e expandir por corredor, com subtotal, produtos, variações, quantidades, unidades, preços e observações da época.

## Dados e transições

[Modelo relacional, cardinalidades e transições](../../docs/modelo.md). Os critérios de cada história definem os resultados visíveis das operações.

## Acessibilidade e falhas

Anunciar o bloqueio e oferecer acesso a cada linha incompleta. Ler os totais por extenso com moeda. Identificar a ação definitiva e o estado expandido dos corredores. Se uma edição não puder ser gravada, manter os dados anteriores e permitir corrigir ou tentar novamente.

## Estratégia de testes

[Plano por história, com entradas e resultados esperados](../../docs/testes.md). Exercitar as telas públicas, comparar dados antes e depois da reabertura e validar o caminho de erro indicado em cada caso.

## Limites e questões

Somente revisão da compra ativa admite alteração. Excluir compras, editar o passado e exportar relatórios ficam fora do escopo. [Decisões pendentes](../../docs/questoes.md).
