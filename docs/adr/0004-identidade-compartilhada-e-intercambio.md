# 0004 · Identidade compartilhada e intercâmbio

**Status** — Comportamento confirmado. Formato local adotado no L04.

## Contexto

Uma cópia tem percurso próprio mas pode conter o mesmo produto do catálogo. Um arquivo de outro aparelho tem outro espaço de identificadores.

## Opções e motivação

Usar nome normalizado como chave única confundiria produtos distintos. Usar IDs externos como locais poderia ligar um produto a outro.

Identidade local estável, grafia original e chave de sugestão separadas. Duplicação preserva a identidade. Para intercâmbio usar JSON versionado com referências internas, loja, corredores ordenados e vínculos posicionados. Reconstruir vínculos locais após revisão das sugestões.

## Consequências, riscos e verificação

Validar versão, estrutura, posições e referências antes de qualquer escrita, inclusive no catálogo. Cancelar ou falhar descarta o lote. Evolução de formato requer leitor compatível ou rejeição explicada.

[Fontes do projeto](../README.md)

## Formato implementado

O documento UTF-8 identifica o formato `shopbud.modelo`, versão inteira 1. O campo `loja` dá o nome sugerido à cópia. O vetor `produtos` guarda a grafia de cada identidade usada na lista, inclusive homônimos. Cada entrada de `corredores` traz `nome`, `posicao` e o vetor `vinculos`; cada vínculo referencia um índice de `produtos` a partir de zero e guarda sua própria `posicao`. Posições não negativas podem ter lacunas e são únicas dentro da sequência correspondente.

Na prévia, confirmar um cadastro local, reutilizar uma entrada anterior do arquivo ou manter um cadastro distinto. Se essas escolhas produzirem duas ocorrências da mesma identidade no mesmo corredor, a importação pede correção e desfaz a operação.
