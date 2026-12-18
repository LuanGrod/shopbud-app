# H03 · Consultar uma compra como ocorreu

Status: needs-info

Blocked by: [H01](01-confirmar-no-caixa-uma-unica-vez.md)

Decisão humana antes de concluir — Q3. Prosseguir nos critérios independentes.

## Objetivo e contexto

Como pessoa que faz compras, quero rever o que paguei mesmo depois de mudar meus modelos. Revisar por corredor, corrigir na própria compra, escolher o destino dos produtos e confirmar o aviso definitivo. A confirmação bem-sucedida libera a home e disponibiliza o registro no histórico.

## Escopo e aceite

- [ ] Ordenar compras por data com loja e valor pago. Abrir e expandir por corredor, com subtotal, produtos, variações, quantidades, unidades, preços e observações da época.

## Como verificar

- Finalizar em duas datas. Renomear produto e loja, excluir a lista original. Reabrir a compra mais antiga e conferir os nomes, a ordem, os valores e as duas marcas originais. Verificar leitura exclusiva pela tela e pela operação pública de alteração. [T-H03-01](../../../docs/testes.md#t-h03-01)

- Cobrir [T-L03-02](../../../docs/testes.md#t-l03-02) em integração. Finalizar na origem, duplicar como nova loja, iniciar pela cópia e conferir quantidade zero, preço atual ausente e histórico exclusivo da filial de origem.

## Referências

[Especificação](../spec.md#h03) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [Questões de produto](../../../docs/questoes.md)
