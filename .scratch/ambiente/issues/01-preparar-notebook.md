# E01 · Preparar o notebook e conectar o celular

Status: needs-info

Blocked by: nenhum

## Entrega

Um terminal Bash novo no Ubuntu encontra a cadeia Android do Flutter e o Samsung Galaxy S24 autorizado por Wi-Fi. Reaproveitar as instalações existentes. Consultar a pessoa apenas nas ações interativas necessárias, como aceitar licenças ou autorizar o notebook no telefone.

## Escopo e aceite

- [x] Conferir arquitetura, espaço, caminhos e versões. Seguir o guia para os componentes ausentes ou incompatíveis. Para uma instalação nova, conferir a compatibilidade entre JDK, Gradle e as ferramentas Android que o Flutter seleciona.
- [x] Rodar o diagnóstico em um terminal novo, usando o SDK e o Java configurados. Registrar o resultado da seção Android.
- [ ] Parear o S24 pela depuração sem fio e verificar que aparece no ADB e no Flutter com o cabo desconectado. Se a pessoa quiser testar a compilação de ponta a ponta nesta etapa, usar um projeto temporário fora de Shopbud.

## Como verificar

Conferir a cadeia Android e a descoberta do mesmo aparelho pelo ADB e pelo Flutter. Registrar a evidência em Comentários. [T-E01-01](../../../docs/testes.md#t-e01-01) · [Especificação e guia de origem](../spec.md#e01)

## Comentários

**Execução em 18/12/2026.** Ubuntu 24.04.5 LTS x86_64. Flutter stable 3.50.3 com Dart 3.14.3 em `~/develop/flutter`, JDK 21 em `~/.local/share/shopbud/jdk-21` e Android SDK em `~/Android/Sdk`. Foram instalados Android API 36, Build Tools 36.0.0 e Platform Tools 37.0.3. O Bash interativo carrega os caminhos por `~/.config/lista-compras-env.bash`.

Em um Bash novo, `flutter precache --android` concluiu e `flutter doctor -v` aprovou a cadeia Android e as licenças. O aviso sobre ferramentas de desktop Linux está fora do escopo do ticket.

O usuário confirmou o pareamento por código no terminal. Na conferência seguinte, o ADB descobriu o serviço de pareamento do S24 por Wi-Fi. A lista de aparelhos conectados ainda estava vazia, e o Flutter listava Linux e Chrome. Para concluir T-E01-01, conectar usando o endereço exibido na tela principal de depuração sem fio e verificar o aparelho nas duas ferramentas.
