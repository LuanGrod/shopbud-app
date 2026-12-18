# E02 · Inicializar o projeto Flutter para Android

Status: concluído

Blocked by: [E01](01-preparar-notebook.md)

## Entrega

Uma base de desenvolvimento executável e verificável em Shopbud. Este ticket abre a futura etapa de implementação.

## Escopo e aceite

- [x] Conferir o estado do diretório e de Git. Inicializar o repositório local se necessário e preservar AGENTS.md, glossário, docs e tracker.
- [x] Gerar a base Flutter/Dart para Android, revisar os arquivos antes de integrá-los e configurar análise estática e formatação. Conferir que os documentos continuam visíveis ao Git.
- [x] Resolver as dependências da base, analisar, testar e abrir o projeto mínimo no celular preparado em E01. Registrar a execução. As decisões sobre bibliotecas de produto acompanham os tickets que delas precisam.

## Como verificar

Usar as ferramentas do projeto no diretório real e conferir a inicialização no celular. [T-E02-01](../../../docs/testes.md#t-e02-01) · [Especificação](../spec.md#e02)

## Comentários

**T-E02-01 aprovado em 18/12/2026.** A base Android está no commit `f671e60`. Os 44 arquivos de planejamento foram preservados e continuam rastreados. O projeto mínimo usa `shopbud` como nome do pacote Dart e `com.example.shopbud` como identificador Android de desenvolvimento.

O Flutter resolveu as dependências. A verificação de formatação passou nos dois arquivos Dart, a análise estática terminou sem problemas e o teste de widget encontrou o texto “Shopbud”. A primeira compilação instalou o NDK 28.2.13676358 e gerou o APK de depuração.

O Flutter instalou e abriu o aplicativo via Wi-Fi no Galaxy S24. O Android indicou a atividade do Shopbud em primeiro plano e a árvore de acessibilidade confirmou o texto “Shopbud” na tela.
