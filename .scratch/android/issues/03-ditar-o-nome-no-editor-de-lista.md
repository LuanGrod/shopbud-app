# A03 · Ditar o nome no editor de lista

Status: concluído

Blocked by: [L02](../../listas/issues/02-vincular-produtos-do-catalogo.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero ditar o nome de um corredor ou produto e revisar sua grafia. Apresentar o tutorial na primeira abertura. Configurações reúne preferências e ajuda. Acionar microfone ou câmera no campo correspondente abre uma revisão local antes da gravação.

## Escopo e aceite

- [x] Microfone acionado por toque apenas no campo de nome de produto ou corredor durante a edição da lista. Transcrever offline, editar, confirmar manualmente e sugerir correspondência como na digitação.

## Como verificar

- Em modo avião ditar “Adiciona feijão”. Ver texto editável, sem executar ação. Corrigir para Feijão e confirmar. Repetir para corredor, cancelar outra captura e recusar microfone: digitação continua disponível. [T-A03-01](../../../docs/testes.md#t-a03-01)

## Referências

[Especificação](../spec.md#a03) · [ADR 0004](../../../docs/adr/0004-identidade-compartilhada-e-intercambio.md) · [ADR 0005](../../../docs/adr/0005-recursos-android-sem-rede.md) · [Questões de produto](../../../docs/questoes.md)

## Comentários

Implementado em `4af2553`. Auditorias independentes de aceite e qualidade levaram ao commit `d848826`, que libera a captura quando o app vai para segundo plano, trata o encerramento inesperado da fonte, verifica os bytes da ponte Flutter/Android e protege a ligação nativa do Vosk/JNA contra renomeação pelo R8.

Os 36 testes passaram no notebook, incluindo os dois campos, sugestão do catálogo após revisão, cancelamento, recusa de microfone, interrupção do fluxo e suspensão durante a captura. A análise e a formatação passaram. Os 14 arquivos originais do modelo foram comparados byte a byte com os empacotados. O APK ARM64 de produção compilou, e o mapa R8 preserva os nomes de JNA e do binding Vosk.

Em um ensaio separado no notebook, o motor carregou o modelo distribuído e processou áudio sintético em português sem rede. A frase curta sintetizada não produziu texto e uma frase longa retornou palavras imprecisas. A avaliação de precisão e latência com voz humana e microfone está no [A06](06-validar-a-jornada-na-build-de-producao.md).
