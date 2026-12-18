# Compras de supermercado
Uma pessoa prepara um percurso por filial, faz compras nesse percurso e consulta o que pagou.

| Termo usado no app | Significado e exemplo |
| --- | --- |
| Lista | Modelo reutilizável de uma loja ou filial, como Alabarce Centro. Contém corredores e vínculos de produtos. “Modelo” explicita que a lista pode originar várias compras. |
| Corredor | Etapa do percurso da lista, como Bebidas. Pode estar vazio. “Categoria” é o sinônimo antigo. |
| Produto global | Identidade no catálogo local compartilhado pelas listas do aparelho. Macarrão parafuso pode aparecer em várias filiais. “Global” se refere ao catálogo desse aparelho. |
| Vínculo local | Presença de um produto global em um corredor de uma lista. Tirar o detergente de Limpeza no Assaí afeta apenas esse vínculo. |
| Compra ativa | Visita em andamento iniciada por uma lista. Tem percurso próprio, corredor atual e itens que sobrevivem ao fechamento do app. |
| Item da compra | Presença de um produto em um corredor da compra. O item macarrão admite uma ou mais variações. |
| Variação | Linha de compra com quantidade, unidade, preço, marca, embalagem e observação próprios. Renata e Dona Benta podem ser duas variações do mesmo item. |
| Pendente | Variação com quantidade zero. Continua visível durante o percurso. |
| Carrinho | Conjunto das variações positivas da compra ativa, inclusive as que aguardam preço. |
| Embalagem | Apresentação de uma unidade à venda, como pacote de 500 g. Duas unidades desse pacote dão quantidade dois. |
| Registro histórico | Compra confirmada com os dados da época. A loja continua identificada mesmo se a lista de origem for excluída. |
| Subtotal | Valor de uma linha, ou soma das linhas de um corredor quando a tela indica “subtotal do corredor”. |
| Valor pago | Valor final confirmado no caixa, usado para consultar gastos por data. A política para divergências com a soma das linhas está em aberto. |
