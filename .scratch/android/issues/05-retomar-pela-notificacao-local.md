# A05 · Retomar pela notificação local

Status: concluído

Blocked by: [C01](../../compra/issues/01-iniciar-e-recuperar-o-percurso.md), [H01](../../caixa/issues/01-confirmar-no-caixa-uma-unica-vez.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero voltar diretamente ao corredor de uma compra em andamento. Apresentar o tutorial na primeira abertura. Configurações reúne preferências e ajuda. Acionar microfone ou câmera no campo correspondente abre uma revisão local antes da gravação.

## Escopo e aceite

- [x] Manter no máximo um aviso local da ativa. Toque recupera o corredor atual. Cancelar ao descartar ou concluir. Home retoma mesmo com aviso dispensado ou sem permissão.

## Como verificar

- Iniciar, trocar de corredor, fechar e tocar no aviso. Conferir corredor e aviso único. Dispensar ou negar permissão e retomar pela home. Testar descarte e conclusão, inclusive toque atrasado que não reabre compra encerrada. [T-A05-01](../../../docs/testes.md#t-a05-01)

## Referências

[Especificação](../spec.md#a05) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [ADR 0005](../../../docs/adr/0005-recursos-android-sem-rede.md) · [Questões de produto](../../../docs/questoes.md)

## Comentários

Implementação em `ab3efb9`. A auditoria de qualidade encontrou uma corrida entre dispensa e retorno ao primeiro plano. A auditoria de aceite pediu tratamento de interrupção do pedido de permissão e roteiro físico para os comportamentos do Android. O commit `72a5672` identifica a sessão no aviso, protege a dispensa contra republicação e diferencia resposta negada de solicitação interrompida. A atividade recebe novos toques na mesma tarefa.

T-A05-01 passou no notebook para entrega fria e quente, toque atrasado, reconciliação ao retomar, descarte, conclusão, falha de entrega e retomada pela home. Os 64 testes, a análise e a formatação passaram. O APK Android de produção arm64 compilou, e a inspeção do manifesto confirmou a permissão de notificações e o receiver privado da dispensa. A interação com o painel Android, as permissões, o gesto de dispensar e o encerramento do processo seguem no [roteiro físico A06](06-validar-a-jornada-na-build-de-producao.md).
