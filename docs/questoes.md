# Questões de produto

Cada entrada identifica a regra confirmada ou a proposta que aguarda decisão. O nome comercial e o eventual arquivamento de produtos sem uso podem ficar para depois da primeira entrega funcional.

## Q1 · O que significa último ano?

**Confirmado pelo dono do produto.** Usar o ano civil anterior completo. Em dezembro de 2026, o filtro abrange de 01/01/2025 a 31/12/2025, inclusive. Identificar o intervalo na tela.

Tickets afetados — P03.

## Q2 · Preço explicitamente zero pode confirmar?

**Confirmado pelo dono do produto.** Aceitar R$ 0,00 digitado e confirmado explicitamente e incluí-lo na referência de menor preço. Campo vazio permanece ausente e impede a finalização de uma variação positiva.

Tickets afetados — C03, H01, P02.

## Q3 · Como tratar valor pago diferente da soma?

**Confirmado pelo dono do produto.** Começar pelo total das linhas. Permitir valor pago diferente mediante confirmação explícita. Preservar a soma e os preços individuais e usar o pago no dashboard. Uma soma de R$ 20 com pagamento de R$ 19 gera gasto de R$ 19.

Tickets afetados — H01, H03, P03.

## Q4 · Como arredondar frações de centavo?

**Confirmado pelo dono do produto.** Arredondar cada subtotal ao centavo mais próximo, com meio centavo para cima, antes de somar. Duas linhas de R$ 0,025 geram R$ 0,03 cada e total de R$ 0,06.

Tickets afetados — C03.

## Q5 · Se a quantidade mudar no modo total, qual valor permanece?

**Confirmado pelo dono do produto.** No modo total, conservar o valor digitado ao alterar a quantidade e recalcular o equivalente na unidade de referência. Com R$ 28,35, a mudança de 630 g para 700 g altera R$ 45,00/kg para R$ 40,50/kg.

Tickets afetados — C03.

## Q6 · O que constitui a mesma apresentação?

**Confirmado pelo dono do produto.** Comparar preços de um mesmo produto com a mesma marca e a mesma apresentação. Quando ambas as marcas estiverem vazias, comparar apenas se unidade e apresentação corresponderem. Em empate de menor preço, mostrar data e loja da ocorrência mais recente.

Tickets afetados — P02.

## Q7 · Qual identidade visual assinará o app?

**Direção confirmada.** Glassmorphism com referências a Frutiger Aero e liquid glass e paleta verde e laranja escolhida pela equipe. A [especificação de aparência](../.scratch/android/spec.md#a01) define cores e aplicações. O nome comercial permanece em aberto.

Tickets afetados — A01.

## Q8 · Como tratar produto sem vínculos e sem uso?

Preservar no catálogo por ora. Eventual arquivamento precisa manter compras consultáveis. Remoção do vínculo e ausência de exclusão na consulta de comprados já estão fechadas.

Tickets afetados — L02, P01.

## Q9 · O que fazer com lista sem corredores ou revisão inteiramente pendente?

**Confirmado pelo dono do produto.** Exigir pelo menos um corredor antes de iniciar. O corredor pode estar vazio. Para finalizar, exigir ao menos uma variação positiva. O descarte continua disponível para visitas sem itens.

Tickets afetados — C01, H01.
