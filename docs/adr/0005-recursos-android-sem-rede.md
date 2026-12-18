# 0005 · Recursos Android sem rede

**Status** — Capacidades confirmadas, fornecedores propostos.

## Contexto

Ditado e leitura de etiqueta precisam funcionar sem enviar dados. Permissão, modelo local e câmera podem faltar.

## Opções e motivação

Reconhecimento de fala local do sistema depende da disponibilidade no aparelho. Modelo de fala pt-BR distribuído junto ao app amplia cobertura e tamanho. Para OCR, modelo empacotado evita aguardar download inicial.

Testar em instalação limpa e modo avião. Selecionar capacidade comprovadamente local. Se o sistema não garantir voz offline nos aparelhos suportados, avaliar um motor embarcado antes de aceitar o recurso. Para notificações, derivar um único aviso da compra ativa e revalidar o destino ao tocar.

## Consequências, riscos e verificação

Medir tamanho, latência e legibilidade no aparelho. Recusa, cancelamento e indisponibilidade deixam o formulário manual utilizável. Validar também o caminho bem-sucedido offline, além da degradação.

[Fontes do projeto](../README.md) [Fala no Android](https://developer.android.com/reference/android/speech/SpeechRecognizer) · [OCR Android](https://developers.google.com/ml-kit/vision/text-recognition/v2/android)
