# H01 · Confirmar no caixa uma única vez

Status: needs-info

Blocked by: [C03](../../compra/issues/03-conferir-valores-e-precos-ausentes.md)

Decisão humana antes de concluir — Q2, Q3. Q9 confirmada: bloquear a confirmação quando todas as quantidades forem zero. Prosseguir nos critérios independentes.

## Objetivo e contexto

Como pessoa que faz compras, quero corrigir o carrinho e registrar uma compra definitiva com valores completos. Revisar por corredor, corrigir na própria compra, escolher o destino dos produtos e confirmar o aviso definitivo. A confirmação bem-sucedida libera a home e disponibiliza o registro no histórico.

## Escopo e aceite

- [ ] Mostrar loja, itens por corredor, pendências, preços ausentes e valor final. Bloquear se qualquer variação positiva carece de preço. Permitir voltar, corrigir ou remover antes do aviso definitivo.

- [ ] Gravar uma única vez, liberar a próxima compra e preservar por padrão modelo e pendentes. Nenhuma edição, exclusão ou desconto no registro confirmado.

- [ ] Reutilizar a lista inicia outra compra zerada, sem alterar o gasto registrado.

## Como verificar

- Com duas marcas positivas, deixar uma sem preço. Ver bloqueio, informar preço, manter terceira linha zero sem preço. Confirmar e encontrar só as duas marcas. [T-H01-01](../../../docs/testes.md#t-h01-01)

- Tocar confirmar duas vezes e interromper/reabrir no retorno. Ver um registro e um gasto. Simular falha de gravação antes do sucesso e retomar a revisão inteira. [T-H01-02](../../../docs/testes.md#t-h01-02)

- Após confirmar uma compra de R$ 20, começar outra pela mesma lista. Conferir zero nas quantidades e preço atual ausente. Descartar e conferir uma única compra de R$ 20 no histórico. [T-H01-03](../../../docs/testes.md#t-h01-03)

## Referências

[Especificação](../spec.md#h01) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [ADR 0003](../../../docs/adr/0003-dinheiro-quantidade-e-apresentacao.md) · [Questões de produto](../../../docs/questoes.md)
