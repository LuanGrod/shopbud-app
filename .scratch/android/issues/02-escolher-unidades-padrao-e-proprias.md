# A02 · Escolher unidades padrão e próprias

Status: concluído

Blocked by: [C02](../../compra/issues/02-marcar-produtos-e-acrescentar-variacoes.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero registrar a unidade em que compro um produto. Apresentar o tutorial na primeira abertura. Configurações reúne preferências e ajuda. Acionar microfone ou câmera no campo correspondente abre uma revisão local antes da gravação.

## Escopo e aceite

- [x] Oferecer un, pacote, caixa, dúzia, g, kg, ml e L. Permitir unidade personalizada por nome e sigla, persistida para seleção posterior.

## Como verificar

- Cadastrar bandeja com sigla bdj, reabrir o painel e registrar duas bandejas. Verificar que embalagem por bandeja pode mudar independentemente da quantidade. Rejeitar nome ou sigla em branco. [T-A02-01](../../../docs/testes.md#t-a02-01)

## Referências

[Especificação](../spec.md#a02) · [ADR 0003](../../../docs/adr/0003-dinheiro-quantidade-e-apresentacao.md) · [Questões de produto](../../../docs/questoes.md)

## Comentários

O painel oferece as oito unidades padrão e permite cadastrar nome e sigla de uma unidade personalizada para uso posterior. Implementação em `5ad7fbc`. As auditorias independentes de qualidade e aceite identificaram colisão entre siglas com grafias diferentes. O commit `f778083` preservou símbolos como mg e Mg no cadastro e na migração. T-A02-01 passou em widget, incluindo a independência da embalagem e a rejeição de campos vazios. As migrações das versões 6 e 7 e a reabertura passaram com SQLite em arquivo. A suíte de 35 testes passou no notebook, junto com análise estática e formatação. O roteiro físico consta no A06.
