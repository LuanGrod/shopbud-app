# Preparar a lista da filial

Status: ready-for-agent

## Problema

Preciso preparar o percurso de cada loja e poder levá-lo a outro aparelho.

## Solução e percurso

Na home, criar ou abrir o modelo. Na primeira tela, editar a loja e seus corredores. Abrir um corredor leva à segunda tela, com os produtos em ordem alfabética. Voltar preserva as alterações confirmadas.

## Histórias

1. Como pessoa que faz compras, quero preparar o percurso da filial para caminhar na ordem que escolhi.

2. Como pessoa que faz compras, quero organizar os produtos de cada corredor sem perder sua identidade nas outras lojas.

3. Como pessoa que faz compras, quero adaptar uma lista existente para visitar outra filial.

4. Como pessoa que faz compras, quero levar meu modelo a outro aparelho mantendo as duas cópias independentes.

## Regras, estados e critérios de aceite

<a id="l01"></a>

### História 1 · Criar a lista e ordenar corredores

- Criar, renomear e excluir modelos por loja ou filial. Sem listas, a home oferece criar a primeira. Persistir alterações offline.

- Na primeira tela incluir corredores, inclusive vazios, e ordenar manualmente. Abrir cada corredor leva à edição de seus produtos.

<a id="l02"></a>

### História 2 · Vincular produtos do catálogo

- Cadastrar produto automaticamente ou escolher uma correspondência. Preservar grafia e identidade. Normalizar caixa, acentos, hífen, espaços repetidos e espaço número/unidade em todas as entradas.

- A segunda tela apresenta produtos alfabeticamente. Mover produto altera seu vínculo. Remover do modelo desfaz só o vínculo local.

<a id="l03"></a>

### História 3 · Duplicar o percurso da loja

- Pedir novo nome, copiar posições, produtos e corredores vazios, preservar vínculos ao catálogo. A nova lista começa sem compras próprias.

- Duplicar copia apenas o modelo, sem quantidade, preço ou histórico herdado.

<a id="l04"></a>

### História 4 · Transferir um modelo entre aparelhos

- Exportar localmente nome, posições, produtos e corredores vazios. Importar com prévia, escolha de nome e confirmação de correspondências. Excluir preços, quantidades e histórico do arquivo.

- Proteger catálogo e listas na importação. Rejeitar arquivo inválido por inteiro e preservar listas com nome igual.

- Aplicar na importação a mesma sugestão por nome normalizado do cadastro manual, preservando a decisão de usar um produto existente ou manter outro distinto.

## Dados e transições

[Modelo relacional, cardinalidades e transições](../../docs/modelo.md). Os critérios de cada história definem os resultados visíveis das operações.

## Acessibilidade e falhas

Oferecer mover para cima/baixo além do gesto de arrastar. Anunciar posição, filial e corredor. Na prévia de importação, manter os erros legíveis com fonte ampliada. Se uma edição não puder ser gravada, manter os dados anteriores e permitir corrigir ou tentar novamente.

## Estratégia de testes

[Plano por história, com entradas e resultados esperados](../../docs/testes.md). Exercitar as telas públicas, comparar dados antes e depois da reabertura e validar o caminho de erro indicado em cada caso.

## Limites e questões

O arquivo transporta somente o modelo. Compartilhar como texto e backup integral ficam para depois. [Decisões pendentes](../../docs/questoes.md).
