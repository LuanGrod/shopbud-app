# P02 · Consultar menor e último preço comparável

Status: concluído

Blocked by: [P01](01-buscar-e-consultar-o-produto.md), [C03](../../compra/issues/03-conferir-valores-e-precos-ausentes.md)

As decisões de produto necessárias estão confirmadas.

## Objetivo e contexto

Como pessoa que faz compras, quero ver o preço de referência sem sair do campo de preço. Separar Produtos das consultas de Dashboard e Histórico. A busca abre o detalhe do produto. O período do Dashboard afeta total e série juntos. Abas inferiores são uma proposta de navegação.

## Escopo e aceite

- [x] No painel de preço mostrar menor com loja e data acima do teclado antes de digitar. No detalhe oferecer também último comparável. Referências vêm de finalizadas. Mostrar diferença ou ausência de histórico sem preencher preço atual.

- [x] Respeitar apresentação comparável. Usar a ocorrência mais recente no empate de menor preço. Mostrar “Ainda sem histórico de preço” quando cabível.

- [x] Exibir o valor final pago separadamente dos preços individuais. Em dados históricos compatíveis com preço ausente, sinalizar “Não informado”, omitir essa linha de recordes e indicar subtotal parcial.

## Como verificar

- Com mínimo R$ 6,49 e atual R$ 7,29 indicar R$ 0,80 acima por pacote. Para dois mostrar R$ 14,58. Digitar abaixo do mínimo e descartar: recorde intacto. Finalizar e conferir atualização. [T-P02-01](../../../docs/testes.md#t-p02-01)

- Registrar dois mínimos iguais em dias/lojas diferentes e depois um preço maior. Verificar separadamente menor e último com suas datas e lojas. Embalagem diferente e primeira compra ficam sem referência. [T-P02-02](../../../docs/testes.md#t-p02-02)

- Se houver base anterior compatível com registro incompleto, abrir por produto e por corredor. Preservar o pago informado e a ausência de preço, sem oferecer complementação. Nova compra incompleta continua bloqueada. [T-P02-03](../../../docs/testes.md#t-p02-03)

## Referências

[Especificação](../spec.md#p02) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [ADR 0003](../../../docs/adr/0003-dinheiro-quantidade-e-apresentacao.md) · [ADR 0004](../../../docs/adr/0004-identidade-compartilhada-e-intercambio.md) · [Questões de produto](../../../docs/questoes.md)

## Comentários

Implementação em `455424e` e correções pós-auditoria em `f88aa83`. O painel compara valores exatos por apresentação antes de arredondar a exibição. O teste de widget abriu pelo preço, conferiu R$ 0,80 de diferença, subtotal de R$ 14,58 e a posição do texto com teclado simulado. Cancelar preservou o recorde; confirmar outra compra atualizou o detalhe do produto.

As revisões de qualidade e aceite levaram ao tratamento da indisponibilidade de leitura sem bloquear entrada manual, preservação da grafia da marca e da unidade de entrada no grupo sem marca, e detalhamento do valor pago e subtotal parcial em registros incompletos. A suíte de 56 testes, análise estática e formatação passaram no notebook. O roteiro no aparelho está em A06.
