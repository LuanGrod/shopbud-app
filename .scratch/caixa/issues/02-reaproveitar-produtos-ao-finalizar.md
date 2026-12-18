# H02 · Reaproveitar produtos ao finalizar

Status: ready-for-agent

Blocked by: [H01](01-confirmar-no-caixa-uma-unica-vez.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero aproveitar produtos novos sem alterar a compra já registrada. Revisar por corredor, corrigir na própria compra, escolher o destino dos produtos e confirmar o aviso definitivo. A confirmação bem-sucedida libera a home e disponibiliza o registro no histórico.

## Escopo e aceite

- [ ] Oferecer manter modelo, incorporar novos selecionados ou criar modelo com os comprados pedindo a nova loja. Transferir estrutura sem quantidades, gastos ou marcas como linhas de compra.

- [ ] A compra ativa continua independente se o modelo de origem mudar ou sumir. A opção de preservar continua disponível.

## Como verificar

- Finalizar três compras, uma por opção. Na segunda escolher apenas um dos novos. Na terceira verificar nova loja e ausência de pendentes na nova lista. O modelo de origem mantém seus pendentes. Repetir confirmação não duplica vínculo nem modelo. [T-H02-01](../../../docs/testes.md#t-h02-01)

- Iniciar, apagar o modelo de origem e finalizar. Conferir que nenhuma lista foi recriada implicitamente. Para reaproveitar, criar modelo com novo nome. [T-H02-02](../../../docs/testes.md#t-h02-02)

## Referências

[Especificação](../spec.md#h02) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [ADR 0004](../../../docs/adr/0004-identidade-compartilhada-e-intercambio.md) · [Questões de produto](../../../docs/questoes.md)
