# L04 · Transferir um modelo entre aparelhos

Status: ready-for-agent

Blocked by: [L02](02-vincular-produtos-do-catalogo.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero levar meu modelo a outro aparelho mantendo as duas cópias independentes. Na home, criar ou abrir o modelo. Na primeira tela, editar a loja e seus corredores. Abrir um corredor leva à segunda tela, com os produtos em ordem alfabética. Voltar preserva as alterações confirmadas.

## Escopo e aceite

- [ ] Exportar localmente nome, posições, produtos e corredores vazios. Importar com prévia, escolha de nome e confirmação de correspondências. Excluir preços, quantidades e histórico do arquivo.

- [ ] Proteger catálogo e listas na importação. Rejeitar arquivo inválido por inteiro e preservar listas com nome igual.

- [ ] Aplicar na importação a mesma sugestão por nome normalizado do cadastro manual, preservando a decisão de usar um produto existente ou manter outro distinto.

## Como verificar

- Transferir em modo avião, comparar prévia e ordem após salvar, conferir produtos em ordem alfabética. Renomear cópia e verificar que a original continua independente. [T-L04-01](../../../docs/testes.md#t-l04-01)

- Importar arquivo truncado e outro com último vínculo sem corredor. Conferir que nem o primeiro produto foi criado. Cancelar uma prévia válida. Repetir com nome existente e verificar que nada foi sobrescrito. [T-L04-02](../../../docs/testes.md#t-l04-02)

- Com Coca-Cola 2L no catálogo, importar Coca Cola 2 L e confirmar o vínculo. Repetir escolhendo criar produto distinto. Nenhuma das escolhas muda os vínculos anteriores. [T-L04-03](../../../docs/testes.md#t-l04-03)

## Referências

[Especificação](../spec.md#l04) · [ADR 0004](../../../docs/adr/0004-identidade-compartilhada-e-intercambio.md) · [Questões de produto](../../../docs/questoes.md)
