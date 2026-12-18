# Modelo relacional conceitual

A proposta descreve cardinalidades e valores que precisam sobreviver à gravação. A estrutura física depende dos ADRs. “Origem obrigatória” vale no início da compra. A retenção do registro dispensa a existência posterior da lista.

| Relação | Identidade, atributos e invariantes |
| --- | --- |
| Lista → corredores (0..N) | Identidade da filial/modelo, nome mutável. Corredor pertence a uma lista e tem nome e posição manual inequívoca nela. |
| Corredor → vínculos (0..N) → produto global (1) | Vínculo tem posição local. A tela de edição ordena pelo nome, com posição como desempate proposto. Intercâmbio preserva posições. A cópia recria vínculos para os mesmos produtos locais. |
| Produto global → vínculos e itens | Identidade estável, nome original corrigível, apresentação e chave normalizada de sugestão. Duas identidades podem ter a mesma chave. |
| Compra → percurso copiado (1..N corredores) | Identidade da sessão, referência de origem ao iniciar, nome da loja copiado, estado, corredor atual, data de confirmação e valor pago. Posições e nomes copiados incluem vazios. A referência de origem pode ficar sem destino vivo. |
| Corredor copiado → itens (0..N) → variações (1..N) | Item guarda identidade de produto, nome da época e posição. Cada variação tem identidade própria, posição, marca, embalagem, observação, quantidade, unidade, modo unitário/total e valor informado opcional. Uma tabela de linhas repetindo produto também representa essa relação. |
| Unidade → variações | Nome, sigla e dimensão quando conhecida. Valor expresso na unidade da quantidade ou da base do preço. Guardar descrição e fator aplicável da época na compra. |
| Registro histórico → linhas positivas | Uma compra ativa pode originar no máximo um registro. Guardar data, loja, percurso, valores, subtotais e dados de apresentação. Consultar menor/último e contar compras distintas pela identidade estável. Correções do catálogo preservam nomes da época. |
| Preferências locais | Tema, tutorial inicial já visto e unidades personalizadas persistem no aparelho. Notificação representa a ativa e pode ser reconstruída a partir dela. |

## Transições observáveis

- **Sem ativa → ativa.** Uma operação cria sessão e cópia íntegra do modelo. Dois inícios concorrentes observam uma única sessão. Exigir uma lista com pelo menos um corredor, mesmo vazio.
- **Ativa → ativa.** Alterar linha ou mudar corredor persiste a alteração confirmada. Falha de escrita mantém o último estado recuperável e oferece tentar de novo.
- **Ativa → revisão → ativa.** A revisão lê a mesma compra. Voltar permite corrigir sem produzir histórico. Preço ausente e zero digitado são estados distintos.
- **Ativa → descartada.** Exige confirmação. Libera a vaga, encerra o aviso e preserva catálogo e listas. Cancelar o diálogo mantém a ativa.
- **Revisão → finalizada.** Exigir pelo menos uma variação positiva e revalidar todas as linhas positivas no momento da escrita, gravar uma vez e aplicar a escolha de reaproveitamento atomicamente. Tentativas simultâneas observam o mesmo resultado. Falha antes da gravação preserva a ativa e a possibilidade de corrigir.
- **Finalizada.** Somente leitura. Histórico e totais independem de junções a nomes e valores mutáveis. Nenhuma remoção em cascata a partir de modelo, corredor, vínculo ou produto.

## Intercâmbio proposto

Documento com versão, nome da filial, sequência completa de corredores e referências internas a produtos com grafia e apresentação. Cada corredor carrega a posição e a relação ordenada de vínculos (possivelmente vazia). Ao exportar, usar a estrutura do modelo. Na importação, decodificar em memória, validar versão e campos, resolver referências internas e apresentar resumo de loja, corredores e produtos. Resolver sugestões com a pessoa antes de gravar a nova lista em uma unidade atômica. Recusa, arquivo ilegível, versão desconhecida ou referência inválida deixam catálogo e listas intactos.
