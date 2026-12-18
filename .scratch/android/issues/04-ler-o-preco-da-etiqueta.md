# A04 · Ler o preço da etiqueta

Status: ready-for-agent

Blocked by: [C03](../../compra/issues/03-conferir-valores-e-precos-ausentes.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero copiar o preço da etiqueta após conferir o reconhecimento. Apresentar o tutorial na primeira abertura. Configurações reúne preferências e ajuda. Acionar microfone ou câmera no campo correspondente abre uma revisão local antes da gravação.

## Escopo e aceite

- [ ] OCR local somente no preço da etiqueta. Revisar e corrigir antes de aplicar. Leitura ambígua, cancelamento e recusa de câmera preservam o preço anterior.

## Como verificar

- Em modo avião ler etiqueta de R$ 8,90. Corrigir o resultado para R$ 8,99 e confirmar. Repetir com etiqueta ilegível e permissão negada: editar manualmente sem perder quantidade. [T-A04-01](../../../docs/testes.md#t-a04-01)

## Referências

[Especificação](../spec.md#a04) · [ADR 0003](../../../docs/adr/0003-dinheiro-quantidade-e-apresentacao.md) · [ADR 0005](../../../docs/adr/0005-recursos-android-sem-rede.md) · [Questões de produto](../../../docs/questoes.md)
