# L03 · Duplicar o percurso da loja

Status: ready-for-agent

Blocked by: [L02](02-vincular-produtos-do-catalogo.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero adaptar uma lista existente para visitar outra filial. Na home, criar ou abrir o modelo. Na primeira tela, editar a loja e seus corredores. Abrir um corredor leva à segunda tela, com os produtos em ordem alfabética. Voltar preserva as alterações confirmadas.

## Escopo e aceite

- [ ] Pedir novo nome, copiar posições, produtos e corredores vazios, preservar vínculos ao catálogo. A nova lista começa sem compras próprias.

- [ ] Duplicar copia apenas o modelo, sem quantidade, preço ou histórico herdado.

## Como verificar

- Duplicar Alabarce como Assaí. Reordenar corredores e mover produto na cópia. Conferir percurso original, corredor vazio e mesmo produto do catálogo. [T-L03-01](../../../docs/testes.md#t-l03-01)

- Com uma compra finalizada em Alabarce, duplicar como Assaí e iniciar pela cópia. Conferir quantidade zero, preços ausentes e histórico da nova filial vazio. [T-L03-02](../../../docs/testes.md#t-l03-02)

## Referências

[Especificação](../spec.md#l03) · [ADR 0004](../../../docs/adr/0004-identidade-compartilhada-e-intercambio.md) · [Questões de produto](../../../docs/questoes.md)
