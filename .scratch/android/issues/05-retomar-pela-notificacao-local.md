# A05 · Retomar pela notificação local

Status: ready-for-agent

Blocked by: [C01](../../compra/issues/01-iniciar-e-recuperar-o-percurso.md), [H01](../../caixa/issues/01-confirmar-no-caixa-uma-unica-vez.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero voltar diretamente ao corredor de uma compra em andamento. Apresentar o tutorial na primeira abertura. Configurações reúne preferências e ajuda. Acionar microfone ou câmera no campo correspondente abre uma revisão local antes da gravação.

## Escopo e aceite

- [ ] Manter no máximo um aviso local da ativa. Toque recupera o corredor atual. Cancelar ao descartar ou concluir. Home retoma mesmo com aviso dispensado ou sem permissão.

## Como verificar

- Iniciar, trocar de corredor, fechar e tocar no aviso. Conferir corredor e aviso único. Dispensar ou negar permissão e retomar pela home. Testar descarte e conclusão, inclusive toque atrasado que não reabre compra encerrada. [T-A05-01](../../../docs/testes.md#t-a05-01)

## Referências

[Especificação](../spec.md#a05) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [ADR 0005](../../../docs/adr/0005-recursos-android-sem-rede.md) · [Questões de produto](../../../docs/questoes.md)
