# A04 · Ler o preço da etiqueta

Status: concluído

Blocked by: [C03](../../compra/issues/03-conferir-valores-e-precos-ausentes.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero copiar o preço da etiqueta após conferir o reconhecimento. Apresentar o tutorial na primeira abertura. Configurações reúne preferências e ajuda. Acionar microfone ou câmera no campo correspondente abre uma revisão local antes da gravação.

## Escopo e aceite

- [x] OCR local somente no preço da etiqueta. Revisar e corrigir antes de aplicar. Leitura ambígua, cancelamento e recusa de câmera preservam o preço anterior.

## Como verificar

- Em modo avião ler etiqueta de R$ 8,90. Corrigir o resultado para R$ 8,99 e confirmar. Repetir com etiqueta ilegível e permissão negada: editar manualmente sem perder quantidade. [T-A04-01](../../../docs/testes.md#t-a04-01)

## Referências

[Especificação](../spec.md#a04) · [ADR 0003](../../../docs/adr/0003-dinheiro-quantidade-e-apresentacao.md) · [ADR 0005](../../../docs/adr/0005-recursos-android-sem-rede.md) · [Questões de produto](../../../docs/questoes.md)

## Comentários

A implementação está em `3833360`. Depois das auditorias independentes de aceite e qualidade, `917eab6` protegeu o formulário contra respostas tardias da câmera, ordenou a liberação da sessão anterior e tornou visível o retorno de leitura ambígua. A leitura de um preço por kg também exige compatibilidade com a unidade selecionada.

Os 61 testes passaram no notebook. Os cenários de etiqueta cobrem a revisão e correção de R$ 8,90 para R$ 8,99, preços concorrentes, medidas de embalagem, recusa de câmera e cancelamento durante a leitura, com preservação da quantidade e do preço anterior. Análise e formatação passaram.

O APK de produção ARM64 compilou e passou na verificação de integridade. A inspeção confirmou o modelo latino e a biblioteca nativa de OCR no pacote. O manifesto final solicita câmera, microfone para o ditado e a permissão interna do aplicativo. A verificação da captura real, da legibilidade e da revisão sem rede no S24 está registrada no [A06](06-validar-a-jornada-na-build-de-producao.md).
