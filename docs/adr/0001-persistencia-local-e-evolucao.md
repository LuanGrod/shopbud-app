# 0001 · Persistência local e evolução

**Status** — Proposta técnica.

## Contexto

Android e Flutter/Dart offline desde a primeira abertura estão confirmados. Listas, carrinho e consultas compartilham dados relacionais no aparelho.

## Opções e motivação

SQLite com Drift oferece transações, consultas tipadas e apoio à verificação de migrações. SQLite direto reduz dependências, mas transfere mapeamento e testes de evolução para o projeto. Arquivos exigiriam coordenar várias gravações para fechar uma compra.

Preferir Drift/SQLite como fonte persistente. Riverpod para refletir mudanças e GoRouter para rotas são candidatos independentes. Estado nativo do Flutter e Navigator são alternativas se a retomada pela home e pela notificação continuar simples.

## Consequências, riscos e verificação

Guardar amostras de cada esquema publicado. Atualizar cópias com modelo, ativa e histórico, reabrir e comparar os resultados pela interface. Migração interrompida deve permitir nova tentativa sem recriar a base vazia.

[Fontes do projeto](../README.md) [Migrações do Drift](https://drift.simonbinder.eu/migrations/)

## Aplicação no L01

O primeiro esquema usa SQLite embarcado e consultas parametrizadas com o pacote Dart `sqlite3`. Acesso a dados fica concentrado em `ListasStore`. Para as duas tabelas iniciais, essa opção permite testar o mesmo banco em arquivo no notebook e no Android, com transações e integridade referencial, sem gerar mapeamentos. O esquema usa `user_version` e recusa versões desconhecidas. O teste de reabertura cobre nomes e ordem persistidos. Drift continua como alternativa para a evolução das consultas.
