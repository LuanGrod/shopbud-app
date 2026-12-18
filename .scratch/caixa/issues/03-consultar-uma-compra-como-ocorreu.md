# H03 · Consultar uma compra como ocorreu

Status: concluído

Blocked by: [H01](01-confirmar-no-caixa-uma-unica-vez.md)

As decisões de produto necessárias estão confirmadas.

## Objetivo e contexto

Como pessoa que faz compras, quero rever o que paguei mesmo depois de mudar meus modelos. Revisar por corredor, corrigir na própria compra, escolher o destino dos produtos e confirmar o aviso definitivo. A confirmação bem-sucedida libera a home e disponibiliza o registro no histórico.

## Escopo e aceite

- [x] Ordenar compras por data com loja e valor pago. Abrir e expandir por corredor, com subtotal, produtos, variações, quantidades, unidades, preços e observações da época.

## Como verificar

- Finalizar em duas datas. Renomear produto e loja, excluir a lista original. Reabrir a compra mais antiga e conferir os nomes, a ordem, os valores e as duas marcas originais. Verificar leitura exclusiva pela tela e pela operação pública de alteração. [T-H03-01](../../../docs/testes.md#t-h03-01)

- Cobrir [T-L03-02](../../../docs/testes.md#t-l03-02) em integração. Finalizar na origem, duplicar como nova loja, iniciar pela cópia e conferir quantidade zero, preço atual ausente e histórico exclusivo da filial de origem.

## Referências

[Especificação](../spec.md#h03) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [Questões de produto](../../../docs/questoes.md)

## Comentários

Implementação em `a9bb0f3`. Consultas abre o histórico das compras confirmadas. O detalhe lê nomes, percurso, variações e centavos preservados no fechamento, incluindo soma e valor pago independentes. O cenário T-L03-02 finalizou na origem, iniciou pela duplicata e confirmou a ausência de quantidade, preço atual e histórico herdados.

As revisões de aceite e qualidade pediram que o teste distinguisse data de ID. O commit `f1838d2` cobriu datas fora da ordem de inserção, posições dos corredores e marcas; a leitura de linhas em ordem compartilha a consulta do caixa. T-H03-01 verificou os dados após reabertura, correção do catálogo e exclusão do modelo. As tentativas de descartar ou editar a compra finalizada foram recusadas pela operação de domínio. Passaram os 51 testes no notebook, análise estática e formatação.
