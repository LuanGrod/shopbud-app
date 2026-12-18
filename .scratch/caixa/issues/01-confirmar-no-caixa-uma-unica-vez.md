# H01 · Confirmar no caixa uma única vez

Status: concluído

Blocked by: [C03](../../compra/issues/03-conferir-valores-e-precos-ausentes.md)

As decisões de produto necessárias estão confirmadas. Q9 confirmada: bloquear a confirmação quando todas as quantidades forem zero.

## Objetivo e contexto

Como pessoa que faz compras, quero corrigir o carrinho e registrar uma compra definitiva com valores completos. Revisar por corredor, corrigir na própria compra, escolher o destino dos produtos e confirmar o aviso definitivo. A confirmação bem-sucedida libera a home e disponibiliza o registro no histórico.

## Escopo e aceite

- [x] Mostrar loja, itens por corredor, pendências, preços ausentes e valor final. Bloquear se qualquer variação positiva carece de preço. Permitir voltar, corrigir ou remover antes do aviso definitivo.

- [x] Gravar uma única vez, liberar a próxima compra e preservar por padrão modelo e pendentes. Nenhuma edição, exclusão ou desconto no registro confirmado.

- [x] Reutilizar a lista inicia outra compra zerada, sem alterar o gasto registrado.

## Como verificar

- Com duas marcas positivas, deixar uma sem preço. Ver bloqueio, informar preço, manter terceira linha zero sem preço. Confirmar e encontrar só as duas marcas. [T-H01-01](../../../docs/testes.md#t-h01-01)

- Tocar confirmar duas vezes e interromper/reabrir no retorno. Ver um registro e um gasto. Simular falha de gravação antes do sucesso e retomar a revisão inteira. [T-H01-02](../../../docs/testes.md#t-h01-02)

- Após confirmar uma compra de R$ 20, começar outra pela mesma lista. Conferir zero nas quantidades e preço atual ausente. Descartar e conferir uma única compra de R$ 20 no histórico. [T-H01-03](../../../docs/testes.md#t-h01-03)

## Referências

[Especificação](../spec.md#h01) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [ADR 0003](../../../docs/adr/0003-dinheiro-quantidade-e-apresentacao.md) · [Questões de produto](../../../docs/questoes.md)

## Comentários

Implementação em `37b39b1`. A revisão agrupa itens pelos corredores copiados, permite voltar aos detalhes e exige confirmação definitiva. O fechamento compara a revisão aprovada com as linhas dentro da transação de escrita. Congela os subtotais das variações positivas, a soma e o valor pago em centavos exatos. Uma repetição retorna o mesmo comprovante. Excluir o modelo preserva o registro.

As revisões independentes de aceite e qualidade levaram ao commit `76bf29c`: preservar o valor editado durante a correção de itens, aceitar totais maiores que int64, anunciar bloqueios e valores monetários e evitar novas leituras do banco a cada tecla. Os quatro testes dedicados cobrem correção pela interface, duas marcas e uma pendência, divergência do pago, concorrência entre conexões, reabertura e rollback de falha antes da confirmação. A suíte completa passou nos 44 testes, na análise estática e na formatação no notebook. A verificação no Android está incluída no A06.
