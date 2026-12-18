# L03 · Duplicar o percurso da loja

Status: concluído

Blocked by: [L02](02-vincular-produtos-do-catalogo.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero adaptar uma lista existente para visitar outra filial. Na home, criar ou abrir o modelo. Na primeira tela, editar a loja e seus corredores. Abrir um corredor leva à segunda tela, com os produtos em ordem alfabética. Voltar preserva as alterações confirmadas.

## Escopo e aceite

- [x] Pedir novo nome, copiar posições, produtos e corredores vazios, preservar vínculos ao catálogo. A nova lista começa sem compras próprias.

- [x] Duplicar copia apenas o modelo, sem quantidade, preço ou histórico herdado.

## Como verificar

- Duplicar Alabarce como Assaí. Reordenar corredores e mover produto na cópia. Conferir percurso original, corredor vazio e mesmo produto do catálogo. [T-L03-01](../../../docs/testes.md#t-l03-01)

- Com uma compra finalizada em Alabarce, duplicar como Assaí e iniciar pela cópia. Conferir quantidade zero, preços ausentes e histórico da nova filial vazio. [T-L03-02](../../../docs/testes.md#t-l03-02)

## Referências

[Especificação](../spec.md#l03) · [ADR 0004](../../../docs/adr/0004-identidade-compartilhada-e-intercambio.md) · [Questões de produto](../../../docs/questoes.md)

## Comentários

Implementação em `0eb07ab`. A cópia cria a filial, os corredores e os vínculos em uma transação. Preserva os produtos globais e suas posições locais, inclusive quando há homônimos. O SQL de duplicação consulta apenas a estrutura do modelo.

A revisão de padrões identificou repetição na inserção da filial. A revisão de aceite encontrou falta de cobertura da reabertura e da exclusão concorrente da origem durante o diálogo. O commit `93f563c` consolidou a inserção e tratou ambos os cenários. Treze testes passaram no notebook, além da análise e da formatação. T-L03-01 exercitou a independência após reabrir a base em arquivo. T-L03-02 será exercitado no [H03](../../caixa/issues/03-consultar-uma-compra-como-ocorreu.md), quando existir histórico consultável.
