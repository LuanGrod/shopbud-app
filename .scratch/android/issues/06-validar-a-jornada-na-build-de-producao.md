# A06 · Validar a jornada na build de produção

Status: ready-for-human

Blocked by: [L03](../../listas/issues/03-duplicar-o-percurso-da-loja.md), [L04](../../listas/issues/04-transferir-um-modelo-entre-aparelhos.md), [H02](../../caixa/issues/02-reaproveitar-produtos-ao-finalizar.md), [H03](../../caixa/issues/03-consultar-uma-compra-como-ocorreu.md), [P02](../../consultas/issues/02-consultar-menor-e-ultimo-preco-comparavel.md), [P03](../../consultas/issues/03-ver-gastos-por-periodo.md), [A01](01-conhecer-o-app-e-ajustar-aparencia.md), [A02](02-escolher-unidades-padrao-e-proprias.md), [A03](03-ditar-o-nome-no-editor-de-lista.md), [A04](04-ler-o-preco-da-etiqueta.md), [A05](05-retomar-pela-notificacao-local.md)

A validação de notebook está concluída. A confirmação no aparelho depende do dono do S24.

## Objetivo e contexto

Como pessoa que faz compras, quero confiar que consigo fazer a compra inteira no celular offline. Apresentar o tutorial na primeira abertura. Configurações reúne preferências e ajuda. Acionar microfone ou câmera no campo correspondente abre uma revisão local antes da gravação.

## Escopo e aceite

- [ ] Exercitar a build Android de produção em aparelho físico, primeira abertura sem rede, encerramento do processo, reinício, atualização, telas pequenas e acessibilidade.

- [ ] Android primeiro em Flutter/Dart. Listas, compra e consultas funcionam desde a primeira abertura sem conta, servidor, sincronização nem acesso à rede.

## Como verificar

Siga o [roteiro único de aceite no Galaxy S24](../../../docs/aceite-s24.md). Ele reúne os cenários físicos encaminhados pelos tickets L01–L04, C01–C03, H01–H03, P01–P03 e A01–A05. Os oráculos de T-A06-01 e T-A06-02 permanecem no [plano de testes](../../../docs/testes.md#t-a06-01).

## Referências

[Especificação](../spec.md#a06) · [ADR 0001](../../../docs/adr/0001-persistencia-local-e-evolucao.md) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [ADR 0005](../../../docs/adr/0005-recursos-android-sem-rede.md) · [Questões de produto](../../../docs/questoes.md)

## Comentários

**Notebook, 18/12/2026.** A suíte passou com 68 testes. A jornada nova criou uma lista pela interface, registrou e pagou uma compra, reabriu o SQLite em arquivo e conferiu soma de R$ 20 e pago de R$ 19 no histórico e no dashboard. A migração usou dados produzidos pela versão anterior (`12bfa99`, esquema 12), preservando a compra ativa no corredor Padaria, o modelo e o registro anterior com seus valores. A análise estática e a verificação de formatação passaram.

**Pacote de ensaio.** `flutter build apk --release --target-platform android-arm64 --build-number=2 --no-pub` gerou `build/app/outputs/flutter-apk/app-release.apk`, pacote `com.example.shopbud`, versão 0.1.0 (2). SHA-256 `2cde41acd432ab140c4a3fc6e81bbcfe8eec072373d4968e5e87bc2ecba1cff9`. A verificação do ZIP e da assinatura v2 passou com a chave local Android Debug. O APK contém o código Flutter AOT arm64 e os modelos português de voz e latino de OCR. O manifesto declara áudio, câmera, notificações e a permissão interna de receiver, sem permissão de internet.

**Aceite físico pendente.** Registrar os resultados relatados no roteiro antes de concluir. A suíte do notebook não substitui voz e câmera reais, permissões, painel de notificações, instalação, atualização, reinício e leitura no S24.

**Auditorias de aceite e qualidade.** A revisão reordenou o roteiro para preservar compras pessoais ativas e aferir morte do processo, reinício offline, latência do ditado e consulta de preço com teclado. O teste de migração passou a conferir também os vínculos do modelo original e o corredor vazio.

**Preparação do S24.** A build de ensaio anterior, versão 0.1.0 (1), foi instalada por atualização que preserva os dados de `com.example.shopbud`. O APK final (2) usa o mesmo certificado. Aguardar a indicação do dono de que a compra ativa está preparada ou de que prefere seguir diretamente para a versão final.
