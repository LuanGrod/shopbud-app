# P02 · Consultar menor e último preço comparável

Status: needs-info

Blocked by: [P01](01-buscar-e-consultar-o-produto.md), [C03](../../compra/issues/03-conferir-valores-e-precos-ausentes.md)

Decisão humana antes de concluir — Q2, Q6. Prosseguir nos critérios independentes.

## Objetivo e contexto

Como pessoa que faz compras, quero ver o preço de referência sem sair do campo de preço. Separar Produtos das consultas de Dashboard e Histórico. A busca abre o detalhe do produto. O período do Dashboard afeta total e série juntos. Abas inferiores são uma proposta de navegação.

## Escopo e aceite

- [ ] No painel de preço mostrar menor com loja e data acima do teclado antes de digitar. No detalhe oferecer também último comparável. Referências vêm de finalizadas. Mostrar diferença ou ausência de histórico sem preencher preço atual.

- [ ] Respeitar apresentação comparável. Proposta para empate de menor preço: usar a ocorrência mais recente. Mostrar “Ainda sem histórico de preço” quando cabível.

- [ ] Exibir o valor final pago separadamente dos preços individuais. Em dados históricos compatíveis com preço ausente, sinalizar “Não informado”, omitir essa linha de recordes e indicar subtotal parcial.

## Como verificar

- Com mínimo R$ 6,49 e atual R$ 7,29 indicar R$ 0,80 acima por pacote. Para dois mostrar R$ 14,58. Digitar abaixo do mínimo e descartar: recorde intacto. Finalizar e conferir atualização. [T-P02-01](../../../docs/testes.md#t-p02-01)

- Registrar dois mínimos iguais em dias/lojas diferentes e depois um preço maior. Verificar separadamente menor e último com suas datas e lojas. Embalagem diferente e primeira compra ficam sem referência. [T-P02-02](../../../docs/testes.md#t-p02-02)

- Se houver base anterior compatível com registro incompleto, abrir por produto e por corredor. Preservar o pago informado e a ausência de preço, sem oferecer complementação. Nova compra incompleta continua bloqueada. [T-P02-03](../../../docs/testes.md#t-p02-03)

## Referências

[Especificação](../spec.md#p02) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [ADR 0003](../../../docs/adr/0003-dinheiro-quantidade-e-apresentacao.md) · [ADR 0004](../../../docs/adr/0004-identidade-compartilhada-e-intercambio.md) · [Questões de produto](../../../docs/questoes.md)
