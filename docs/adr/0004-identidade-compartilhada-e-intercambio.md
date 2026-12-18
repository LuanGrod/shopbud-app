# 0004 · Identidade compartilhada e intercâmbio

**Status** — Comportamento confirmado, formato proposto.

## Contexto

Uma cópia tem percurso próprio mas pode conter o mesmo produto do catálogo. Um arquivo de outro aparelho tem outro espaço de identificadores.

## Opções e motivação

Usar nome normalizado como chave única confundiria produtos distintos. Usar IDs externos como locais poderia ligar um produto a outro.

Identidade local estável, grafia original e chave de sugestão separadas. Duplicação preserva a identidade. Para intercâmbio propor JSON versionado com referências internas, loja, corredores ordenados e vínculos posicionados. Reconstruir vínculos locais após revisão das sugestões.

## Consequências, riscos e verificação

Validar versão, estrutura, posições e referências antes de qualquer escrita, inclusive no catálogo. Cancelar ou falhar descarta o lote. Evolução de formato requer leitor compatível ou rejeição explicada.

[Fontes do projeto](../README.md)
