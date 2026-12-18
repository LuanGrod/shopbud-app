# App de Lista de Compras — Offline

## Fonte de verdade

A partir de 18/12/2026, as decisões do Shopbud são mantidas neste diretório. Para saber o que entregar, use as especificações, os ADRs e os tickets vinculados abaixo. Registre novas decisões nesses documentos e ajuste os critérios e testes afetados. As questões abertas continuam pendentes até uma decisão explícita.

As duas páginas de origem estão preservadas na íntegra em `docs/fontes/`. Seus textos documentam o planejamento na data da migração, inclusive propostas antigas e o prompt da primeira sessão. Em caso de divergência, prevalece a decisão mais recente registrada na documentação vigente. O projeto pode ser retomado apenas pelos arquivos locais.

## Retomar o trabalho

Comece pela [especificação do ambiente de desenvolvimento](../.scratch/ambiente/spec.md). E01 e E02 estão concluídos. A base Flutter para Android foi instalada e aberta no Galaxy S24 por Wi-Fi. O andamento de cada entrega está no respectivo ticket. As validações no Galaxy S24 ficam concentradas em A06. Leia o [glossário](../GLOSSARY.md), o [modelo relacional](modelo.md) e a história vinculada ao ticket. Escolha os próximos tickets pelas dependências, consultando as [questões de produto](questoes.md). A [matriz](rastreabilidade.md) liga cada critério ao [plano de testes](testes.md).

## Fontes e precedência

Leitura integral via MCP do Notion em 18/12/2026. A raiz contém uma subpágina, o guia desta sessão. Diretório inicial vazio em `~/test/shopbud`, sem metadados Git, instruções de agente preexistentes ou documentação local. O checklist de desenvolvimento descreve trabalho futuro.

| Chave | Conteúdo e uso |
| --- | --- |
| R | **App de Lista de Compras — Offline**. Definições, fluxo de listas e compra, controles, dados do item, voz, caixa, consultas, regras propostas, direção visual, stack, arquitetura, tabelas do modelo, checklist, critérios de conclusão, melhorias e decisões abertas. [Página raiz](fontes/produto.md) |
| S6 | **Ubuntu + Flutter no celular**. Seção 2, item 3 do prompt, decisões da sexta rodada. Leia os marcadores na ordem: plataforma, modelos, ciclo da compra, corredor, confirmação, consultas, entrada nativa, notificação, experiência inicial. As seções 1 e 3–6 do guia tratam do ambiente. [Guia e prompt](fontes/guia.md) |
| Skills | Instruções instaladas de Matt Pocock, templates de tracker local, glossário e ADR. Setup, grill-with-docs, to-spec e to-tickets são de invocação manual. Nesta sessão foram lidos os procedimentos e produzidos os equivalentes locais. Foram aplicados domain-modeling e as perguntas de grilling aos exemplos da fonte. [Repositório de referência](https://github.com/mattpocock/skills) |

### Divergências resolvidas

- A raiz descreve comandos de voz, inclusive no carrinho. S6 limita a voz ao ditado offline de nomes na edição do modelo, com revisão e confirmação.
- A raiz cogita fechar com preços ausentes. S6 exige preço em cada variação positiva. A indicação parcial vale durante a compra. Dados históricos incompletos, caso existam, permanecem imutáveis.
- A arquitetura da raiz apresenta Drift, Riverpod e GoRouter em um fluxo definido. A sexta rodada confirma Android e Flutter/Dart e mantém essas bibliotecas como propostas.
- O modelo e o intercâmbio conservam posições. S6 define edição do corredor em ordem alfabética e acréscimo no fim durante a compra. São operações em telas distintas.
- A questão de produtos que saem de uso tem resposta parcial: remover da lista desfaz o vínculo local e a consulta de comprados não permite excluir. Eventual arquivamento do catálogo continua aberto.

**Confirmado** designa comportamento estabelecido pelo dono. **Proposta** identifica mecanismo ou política sugerida, inclusive JSON, granularidade diária/semanal/mensal do gráfico, desempate de menor preço e navegação inferior. **Hipótese** é uma resposta provisória registrada nas questões abertas. **Futuro** inclui simulador, orçamento, backup integral, compartilhamento textual, recorrência, código de barras, iOS, comparador dedicado e exportação de relatórios. O dono do produto confirmou glassmorphism inspirado em Frutiger Aero e liquid glass, em verde e laranja. A [especificação de aparência](../.scratch/android/spec.md#a01) contém a paleta. O nome comercial continua pendente.

## Entregas e ordem de trabalho

A ordem abaixo apresenta as jornadas. Ramos independentes podem avançar assim que seus bloqueadores terminarem. O aceite em produção encerra a sequência.


- [Preparar o ambiente de desenvolvimento](../.scratch/ambiente/spec.md) — [E01 · Notebook e celular](../.scratch/ambiente/issues/01-preparar-notebook.md), [E02 · Projeto Flutter](../.scratch/ambiente/issues/02-inicializar-projeto.md).
- [Preparar a lista da filial](../.scratch/listas/spec.md) — [L01](../.scratch/listas/issues/01-criar-a-lista-e-ordenar-corredores.md), [L02](../.scratch/listas/issues/02-vincular-produtos-do-catalogo.md), [L03](../.scratch/listas/issues/03-duplicar-o-percurso-da-loja.md), [L04](../.scratch/listas/issues/04-transferir-um-modelo-entre-aparelhos.md).
- [Percorrer a loja com um carrinho persistente](../.scratch/compra/spec.md) — [C01](../.scratch/compra/issues/01-iniciar-e-recuperar-o-percurso.md), [C02](../.scratch/compra/issues/02-marcar-produtos-e-acrescentar-variacoes.md), [C03](../.scratch/compra/issues/03-conferir-valores-e-precos-ausentes.md).
- [Fechar a compra e consultar o comprovante](../.scratch/caixa/spec.md) — [H01](../.scratch/caixa/issues/01-confirmar-no-caixa-uma-unica-vez.md), [H02](../.scratch/caixa/issues/02-reaproveitar-produtos-ao-finalizar.md), [H03](../.scratch/caixa/issues/03-consultar-uma-compra-como-ocorreu.md).
- [Encontrar produtos, preços e gastos](../.scratch/consultas/spec.md) — [P01](../.scratch/consultas/issues/01-buscar-e-consultar-o-produto.md), [P02](../.scratch/consultas/issues/02-consultar-menor-e-ultimo-preco-comparavel.md), [P03](../.scratch/consultas/issues/03-ver-gastos-por-periodo.md).
- [Usar os recursos do aparelho offline](../.scratch/android/spec.md) — [A01](../.scratch/android/issues/01-conhecer-o-app-e-ajustar-aparencia.md), [A02](../.scratch/android/issues/02-escolher-unidades-padrao-e-proprias.md), [A03](../.scratch/android/issues/03-ditar-o-nome-no-editor-de-lista.md), [A04](../.scratch/android/issues/04-ler-o-preco-da-etiqueta.md), [A05](../.scratch/android/issues/05-retomar-pela-notificacao-local.md), [A06](../.scratch/android/issues/06-validar-a-jornada-na-build-de-producao.md).

## Registros de arquitetura

- [0001 · Persistência local e evolução](adr/0001-persistencia-local-e-evolucao.md)
- [0002 · Compra única e memória da compra](adr/0002-compra-unica-e-memoria-da-compra.md)
- [0003 · Dinheiro, quantidade e apresentação](adr/0003-dinheiro-quantidade-e-apresentacao.md)
- [0004 · Identidade compartilhada e intercâmbio](adr/0004-identidade-compartilhada-e-intercambio.md)
- [0005 · Recursos Android sem rede](adr/0005-recursos-android-sem-rede.md)

[Convenções do tracker](agents/issue-tracker.md) · [Triagem](agents/triage-labels.md) · [Guia do domínio](agents/domain.md)

## Conferência desta edição

Em 18/12/2026 foram conferidos o grafo de dependências, a numeração por funcionalidade, os destinos e as âncoras dos links locais, a correspondência entre os 38 casos e os 21 tickets. O planejamento inicial foi conferido antes da criação do repositório Git local. O histórico local organiza as entregas em commits temáticos.

| Percurso usado na revisão documental | Resultado exigido |
| --- | --- |
| Bebidas e Limpeza | 1 × R$ 10 + 5 × R$ 2 = R$ 20. Ao voltar para Bebidas, seu subtotal é R$ 10 e o total geral continua R$ 20. |
| Venda por peso | R$ 28,35 ÷ 0,630 kg = R$ 45/kg. O equivalente exibido preserva o total de entrada. |
| Duas marcas de macarrão | Uma linha sem preço e positiva impede fechar. Após corrigir, ficam duas variações no registro e uma compra distinta no detalhe do produto. |
| Interrupção e confirmação repetida | Reabrir recupera a ativa e o corredor. Repetir a confirmação já gravada encontra a mesma compra. |
| Exclusão do modelo | O histórico continua legível pela loja, pelo corredor e pelos valores copiados. |
| Arquivo inválido e corredor vazio | Falha no último vínculo deixa o catálogo e as listas no estado anterior. Um corredor vazio válido continua no seletor e permite adicionar. |
| Sem rede ou permissões | O percurso manual continua disponível desde a primeira abertura. A retomada pela home independe da notificação. Voz e OCR exigem testes próprios de sucesso offline no aparelho. |

Estes resultados são critérios revisados. A execução dos testes funcionais depende da implementação futura.
