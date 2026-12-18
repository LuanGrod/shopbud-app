# Percorrer a loja com um carrinho persistente

Status: ready-for-agent

## Problema

Preciso saber o que falta e quanto já coloquei no carrinho sem perder o percurso quando o telefone fecha.

## Solução e percurso

Iniciar pela lista, percorrer um corredor por tela, abrir detalhes em painel inferior e revisar no caixa. A home reflete imediatamente a existência de uma compra ativa.

## Histórias

1. Como pessoa que faz compras, quero retomar uma única compra no ponto onde parei.

2. Como pessoa que faz compras, quero marcar o que levei e distinguir marcas dentro do mesmo corredor.

3. Como pessoa que faz compras, quero acompanhar subtotal e total durante a compra para corrigir valores ainda na loja.

## Regras, estados e critérios de aceite

<a id="c01"></a>

### História 1 · Iniciar e recuperar o percurso

- Só iniciar a partir de uma lista com pelo menos um corredor, mesmo vazio. Copiar nome, corredores e produtos com quantidade zero e preço ausente. Garantir exclusividade mesmo com dois pedidos.

- Um corredor por tela com anterior, seletor central e próximo. Passar por vazios e pendências. Salvar cada alteração e o corredor. Home permite continuar ou descartar com confirmação.

- Se já existe compra ativa, oferecer retomada ou descarte confirmado antes de começar outra.

<a id="c02"></a>

### História 2 · Marcar produtos e acrescentar variações

- Menos, quantidade editável e mais mantêm a linha no lugar. Zero deixa pendente. Nome ou reticências abrem detalhes de marca, unidade, embalagem, preço e observação.

- Adicionar no fim abre formulário completo no corredor atual, também vazio. Produto novo inicia com uma unidade. Aceitar marcas e embalagens em linhas independentes.

- Persistir cada edição confirmada junto à posição. Ao reabrir, recuperar preço, unidade, marca, quantidade e pendências.

<a id="c03"></a>

### História 3 · Conferir valores e preços ausentes

- No modo unitário multiplicar pela quantidade na unidade do preço. No modo total usar diretamente o valor informado, inclusive preço de atacado. Embalagem e quantidade são independentes. Salvar preço preserva quantidade. Alterar a quantidade no modo total mantém o preço total digitado e recalcula o equivalente por unidade. Arredondar ao centavo por linha, metade para cima, antes de somar.

- Fixar subtotal do corredor e total geral. Quantidade positiva sem preço exibe “Não informado”. Zero explicitamente confirmado é preço informado e vale para o menor preço. Somar apenas valores conhecidos e indicar total parcial. Contagem abre afetados de todos os corredores.

## Dados e transições

[Modelo relacional, cardinalidades e transições](../../docs/modelo.md). Os critérios de cada história definem os resultados visíveis das operações.

## Acessibilidade e falhas

Rotular menos/mais e reticências com o nome da variação. Ler quantidade e totais parciais em texto. O teclado não pode encobrir o campo nem a referência de preço. Se uma edição não puder ser gravada, manter os dados anteriores e permitir corrigir ou tentar novamente.

## Estratégia de testes

[Plano por história, com entradas e resultados esperados](../../docs/testes.md). Exercitar as telas públicas, comparar dados antes e depois da reabertura e validar o caminho de erro indicado em cada caso.

## Limites e questões

Preços anteriores servem de referência. Orçamento, desconto e simulação ficam fora do MVP. [Decisões pendentes](../../docs/questoes.md).
