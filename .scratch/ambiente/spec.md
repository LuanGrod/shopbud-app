# Preparar o ambiente de desenvolvimento

## Problema e resultado esperado

Antes de desenvolver a primeira tela, quem trabalha no Shopbud precisa saber se o notebook consegue compilar para Android e se o celular está acessível para depuração. Depois, precisa de um projeto mínimo em que possa rodar análise e testes desde a primeira alteração.

## Histórias e critérios

<a id="e01"></a>

1. **E01 · Preparar o notebook e conectar o celular.** Inventariar o que já funciona. O Codex, o MCP do Notion e o tracker local já foram usados no planejamento. No Ubuntu, verificar a arquitetura, os caminhos e as instalações existentes de Flutter/Dart, Java, Android SDK e ADB. Corrigir apenas o necessário seguindo as seções 3 a 5 do guia. Em um terminal novo, a cadeia Android deve passar no diagnóstico do Flutter e o Samsung Galaxy S24 deve aparecer por Wi-Fi no ADB e no Flutter, com o cabo desconectado. Uma prova adicional de compilação pode usar o exemplo descartável da seção 6, fora de Shopbud.

<a id="e02"></a>

2. **E02 · Inicializar o projeto de desenvolvimento.** Na futura sessão de implementação, criar a base Flutter/Dart para Android no diretório que já contém o planejamento. Preservar os documentos e o tracker. Conferir Git e exclusões, resolver as dependências mínimas da base e demonstrar que a análise, os testes e a execução do projeto mínimo no aparelho funcionam. O cadastro de listas começa em L01.

## Conectar o Galaxy S24 por Wi-Fi

1. Conectar notebook e S24 à mesma rede Wi-Fi confiável. No Galaxy, se o menu de desenvolvedor estiver oculto, abrir **Configurações → Sobre o telefone → Informações do software** e tocar repetidamente em **Número de compilação** até habilitá-lo.
2. Em **Opções do desenvolvedor**, ativar **Depuração sem fio** (ou **Depuração por Wi-Fi**) e abrir **Parear dispositivo com código**.
3. No terminal do Ubuntu, executar `adb pair IP:PORTA`, substituindo o endereço pelo exibido no diálogo de pareamento. Digitar o código quando o ADB pedir.
4. Conferir com `adb devices -l` e `flutter devices`. Se o S24 estiver pareado e ainda não aparecer, executar `adb connect IP:PORTA` com o endereço **da tela principal de depuração sem fio**. A porta de conexão pode diferir da porta usada para parear.
5. Nas sessões seguintes, manter a depuração sem fio ativa e voltar à mesma rede. Se a conexão automática falhar, repetir a conexão com o endereço atual. Refazer o pareamento se o notebook tiver sido esquecido pelo aparelho.

O pareamento inicial também funciona sem cabo. USB fica como alternativa de diagnóstico. Nos testes que exigirem desligar o Wi-Fi do S24, instalar a build antes e abri-la diretamente no aparelho. [Depuração sem fio no Android](https://developer.android.com/tools/adb#wireless) · [Opções do desenvolvedor no Galaxy](https://www.samsung.com/br/support/mobile-devices/como-ativar-e-para-que-serve-o-menu-opcoes-do-desenvolvedor-no-meu-galaxy/)

## Estados e recuperação

Se o diagnóstico falhar, registrar o componente e corrigir a instalação existente antes de repetir. Se o ADB indicar aparelho não autorizado, desbloquear o telefone e confirmar a chave do notebook. Se faltar acesso USB, verificar cabo de dados, grupo e regras do dispositivo. Se a criação do projeto encontrar arquivos existentes, gerar a base em local temporário e integrar somente o necessário. Registrar em cada ticket os resultados observados na sua execução.

## Fontes e verificação

As ferramentas podem precisar de rede durante o setup. O requisito de primeiro uso offline é do aplicativo. A configuração inicial não decide persistência, navegação ou identidade visual. [Guia do notebook, seções 1 e 3–6](../../docs/fontes/guia.md) · [Checklist de preparação do produto](../../docs/fontes/produto.md) · [Plano de testes](../../docs/testes.md)
