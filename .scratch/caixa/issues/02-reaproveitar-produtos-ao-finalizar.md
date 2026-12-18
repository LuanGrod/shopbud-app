# H02 · Reaproveitar produtos ao finalizar

Status: concluído

Blocked by: [H01](01-confirmar-no-caixa-uma-unica-vez.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero aproveitar produtos novos sem alterar a compra já registrada. Revisar por corredor, corrigir na própria compra, escolher o destino dos produtos e confirmar o aviso definitivo. A confirmação bem-sucedida libera a home e disponibiliza o registro no histórico.

## Escopo e aceite

- [x] Oferecer manter modelo, incorporar novos selecionados ou criar modelo com os comprados pedindo a nova loja. Transferir estrutura sem quantidades, gastos ou marcas como linhas de compra.

- [x] A compra ativa continua independente se o modelo de origem mudar ou sumir. A opção de preservar continua disponível.

## Como verificar

- Finalizar três compras, uma por opção. Na segunda escolher apenas um dos novos. Na terceira verificar nova loja e ausência de pendentes na nova lista. O modelo de origem mantém seus pendentes. Repetir confirmação não duplica vínculo nem modelo. [T-H02-01](../../../docs/testes.md#t-h02-01)

- Iniciar, apagar o modelo de origem e finalizar. Conferir que nenhuma lista foi recriada implicitamente. Para reaproveitar, criar modelo com novo nome. [T-H02-02](../../../docs/testes.md#t-h02-02)

## Referências

[Especificação](../spec.md#h02) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [ADR 0004](../../../docs/adr/0004-identidade-compartilhada-e-intercambio.md) · [Questões de produto](../../../docs/questoes.md)

## Comentários

Implementação em `1020cef`. A escolha do destino, a gravação do histórico e o encerramento da compra compartilham uma transação. O modelo novo recebe uma entrada por produto comprado em cada corredor. A seleção para a origem identifica os corredores por vínculo estável e preserva os pendentes.

As auditorias de qualidade e aceite encontraram seleção obsoleta ao zerar uma linha e identificação ambígua de homônimos. O commit `12e4510` corrigiu a reconciliação, os rótulos e o resumo da confirmação. Em compras ativas migradas da v11, faltam os identificadores originais de corredor. Nessa situação o app explica a indisponibilidade da incorporação e permite preservar ou criar outra lista.

Validação no notebook: 50 testes aprovados, formatação e análise estática aprovadas. Seis casos específicos exercitaram reordenação da origem, seleção parcial, variações com o mesmo produto, exclusão da origem, confirmação repetida, rollback, seleção pela tela e reabertura de compra legada. O cenário físico está no A06.
