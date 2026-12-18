# 0005 · Recursos Android sem rede

**Status** — Ditado com Vosk e OCR latino com ML Kit embarcados.

## Contexto

Ditado e leitura de etiqueta precisam funcionar sem enviar dados. Permissão, modelo local e câmera podem faltar.

## Opções e motivação

Reconhecimento de fala local do sistema depende da disponibilidade no aparelho. Modelo de fala pt-BR distribuído junto ao app amplia cobertura e tamanho. Para OCR, modelo empacotado evita aguardar download inicial.

Testar em instalação limpa e modo avião. Selecionar capacidade comprovadamente local. Se o sistema não garantir voz offline nos aparelhos suportados, avaliar um motor embarcado antes de aceitar o recurso. Para notificações, derivar um único aviso da compra ativa e revalidar o destino ao tocar.

## Ditado de nomes no Android

A03 embarca o modelo português compacto e o motor Vosk no APK. A versão original do ZIP e seu SHA-256 constam nos [créditos distribuídos com o aplicativo](../../android/app/src/main/assets/licencas/ditado.txt). O modelo acrescenta cerca de 32 MiB compactados e usa cerca de 51 MiB adicionais no espaço do app após a primeira extração. O motor abre a cópia local em uma fila de trabalho, sem depender de um serviço de voz do aparelho. [Catálogo de modelos](https://alphacephei.com/vosk/models) · [Vosk no Android](https://alphacephei.com/vosk/android)

Cada toque no microfone inicia uma captura de até 12 segundos. O app recebe PCM mono a 16 kHz em memória, transcreve após o toque em Concluir ou ao atingir o prazo e oferece o texto no mesmo campo para edição. A remoção do diálogo e a ida para segundo plano liberam a captura. O salvamento continua sendo uma ação explícita do formulário.

## Leitura de etiquetas no Android

O botão do preço abre a câmera do Shopbud por CameraX. O reconhecimento usa o pacote latino embarcado de ML Kit e uma captura temporária, apagada ao terminar a leitura. A build de produção exclui a permissão de internet. A pessoa revisa o preço reconhecido, pode corrigi-lo e decide se o aplica ao campo; o formulário da variação conserva uma etapa separada de salvamento. Leituras sem preço, com valores concorrentes ou com base de preço incompatível remetem à digitação. Cancelar ou recusar a câmera mantém a edição em curso. [Modelo embarcado no Android](https://developers.google.com/ml-kit/vision/text-recognition/v2/android)

## Aviso da compra ativa

A05 publica um aviso local pelo Android usando um único identificador. O toque carrega o identificador da sessão; o aplicativo consulta o SQLite para abrir o corredor atual apenas se a compra ainda estiver ativa. O aviso usa um canal de baixa importância e pode ser dispensado. Uma dispensa persistida impede nova publicação para aquela sessão.

No Android 13 ou superior, o app solicita autorização ao iniciar ou recuperar uma compra ativa que precisa do aviso. Após recusa, a pessoa continua usando a home. Um pedido interrompido antes de receber uma resposta pode ser apresentado em outra compra. A sincronização ao retomar o app considera a permissão atual. [Permissão de notificações no Android](https://developer.android.com/develop/ui/compose/notifications/notification-permission)

## Consequências, riscos e verificação

Medir tamanho, latência e legibilidade no aparelho. Recusa, cancelamento e indisponibilidade deixam o formulário manual utilizável. Validar também o caminho bem-sucedido offline, além da degradação.

[Fontes do projeto](../README.md) [Fala no Android](https://developer.android.com/reference/android/speech/SpeechRecognizer) · [OCR Android](https://developers.google.com/ml-kit/vision/text-recognition/v2/android)
