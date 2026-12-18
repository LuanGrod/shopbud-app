# L02 · Vincular produtos do catálogo

Status: concluído

Blocked by: [L01](01-criar-a-lista-e-ordenar-corredores.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero organizar os produtos de cada corredor sem perder sua identidade nas outras lojas. Na home, criar ou abrir o modelo. Na primeira tela, editar a loja e seus corredores. Abrir um corredor leva à segunda tela, com os produtos em ordem alfabética. Voltar preserva as alterações confirmadas.

## Escopo e aceite

- [x] Cadastrar produto automaticamente ou escolher uma correspondência. Preservar grafia e identidade. Normalizar caixa, acentos, hífen, espaços repetidos e espaço número/unidade em todas as entradas.

- [x] A segunda tela apresenta produtos alfabeticamente. Mover produto altera seu vínculo. Remover do modelo desfaz só o vínculo local.

## Como verificar

- Cadastrar Coca-Cola 2L. Digitar coca cola 2 L e confirmar a sugestão. Repetir escolhendo manter separado. Distinguir tamanhos 2 L e 3 L e tipos tradicional e zero. [T-L02-01](../../../docs/testes.md#t-l02-01)

- Adicionar Sabão e Água nessa ordem, verificar Água primeiro. Usar Água em outra filial, mover o vínculo original e removê-lo. A outra filial mantém Água. [T-L02-02](../../../docs/testes.md#t-l02-02)

## Referências

[Especificação](../spec.md#l02) · [ADR 0004](../../../docs/adr/0004-identidade-compartilhada-e-intercambio.md) · [Questões de produto](../../../docs/questoes.md)

## Comentários

Implementação em `34deb19` e correções pós-auditoria em `44ae80d`. O aceite e a qualidade foram revisados separadamente. A revisão corrigiu unidades por extenso, identificação acessível de homônimos e indicação de vínculo existente. Dez testes passaram, incluindo migração com preservação de identidades, reabertura e rollback de vínculo inválido. Formatação e análise estática aprovadas no notebook. Validação física concentrada no A06.
