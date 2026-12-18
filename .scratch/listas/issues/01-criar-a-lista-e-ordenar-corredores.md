# L01 · Criar a lista e ordenar corredores

Status: ready-for-agent

Blocked by: [E02](../../ambiente/issues/02-inicializar-projeto.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero preparar o percurso da filial para caminhar na ordem que escolhi. Na home, criar ou abrir o modelo. Na primeira tela, editar a loja e seus corredores. Abrir um corredor leva à segunda tela, com os produtos em ordem alfabética. Voltar preserva as alterações confirmadas.

## Escopo e aceite

- [ ] Criar, renomear e excluir modelos por loja ou filial. Sem listas, a home oferece criar a primeira. Persistir alterações offline.

- [ ] Na primeira tela incluir corredores, inclusive vazios, e ordenar manualmente. Abrir cada corredor leva à edição de seus produtos.

## Como verificar

- Em instalação limpa no modo avião, criar Alabarce, renomear a filial e reabrir. Excluir o modelo de ensaio e observar a home vazia. [T-L01-01](../../../docs/testes.md#t-l01-01)

- Criar Bebidas, Limpeza e Padaria vazia. Mover Padaria para o início, fechar o app e conferir ordem e lista vazia ao abri-la. [T-L01-02](../../../docs/testes.md#t-l01-02)

## Referências

[Especificação](../spec.md#l01) · [ADR 0001](../../../docs/adr/0001-persistencia-local-e-evolucao.md) · [Questões de produto](../../../docs/questoes.md)
