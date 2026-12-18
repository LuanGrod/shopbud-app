# 0002 · Compra única e memória da compra

**Status** — Regras confirmadas, mecanismo proposto.

## Contexto

Editar ou apagar uma lista não pode reescrever o passado. Dois toques podem tentar iniciar ou confirmar simultaneamente.

## Opções e motivação

Referências vivas economizam espaço, mas mudariam a loja e os nomes históricos. Um diário de eventos permite reconstrução com maior custo de evolução.

Propor cópia dos corredores e linhas ao iniciar, identidade estável da sessão, exclusividade persistente e transição condicional atômica na confirmação. Guardar nomes e valores da época mesmo quando o identificador original deixa de resolver.

## Consequências, riscos e verificação

A confirmação grava cabeçalho, linhas positivas, escolha de reaproveitamento e encerramento em uma transação. Em falha, tudo permanece revisável. Em repetição após sucesso, retornar o registro existente. Reconciliar notificação com a ativa persistida. Bloquear mutações históricas também na escrita de domínio.

[Fontes do projeto](../README.md)
