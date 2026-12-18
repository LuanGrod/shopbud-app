# Plano de testes por comportamento

Executar nas futuras sessões. Usar a interface do app como entrada principal e observar o resultado após fechar e reabrir. Para atomicidade, concorrência e migrações, preparar dados e induzir falhas controladas pela fronteira pública de persistência. Conferir o resultado pela jornada normal. Evitar testes presos à árvore interna de widgets ou a tabelas específicas. Não há suíte anterior.

Preferir testes de widget para navegação, semântica e validação. Usar integração com armazenamento real para retomada, importação e confirmação. Rodar voz, câmera, notificações e atualização em Android físico, incluindo instalação limpa em modo avião e recusa de permissões. Para consultas, usar relógio e datas fixas. Quando um caso cita uma jornada posterior ao ticket, usar dados de exemplo e repetir pela jornada completa na validação de produção.

## Evidência a guardar

Registrar versão da build e da base de partida, aparelho, permissões, passos, resultado observado e desvio. Concluir o MVP após passar os casos da matriz e repetir a jornada de produção. Os exemplos de cálculo abaixo são oráculos documentais, sem execução do aplicativo nesta etapa.

### E01 · Notebook e celular

<a id="t-e01-01"></a>

**T-E01-01.** Abrir um terminal novo. Executar `flutter doctor -v`, `adb devices -l` e `flutter devices`. A seção Android deve indicar uma cadeia utilizável. Com o cabo desconectado, o Galaxy S24 pareado por Wi-Fi deve aparecer como `device` no ADB e como alvo Android no Flutter. Avisos para outras plataformas não impedem o aceite.

### E02 · Projeto mínimo

<a id="t-e02-01"></a>

**T-E02-01.** Na futura sessão de implementação, conferir em Shopbud a resolução das dependências, a formatação, `flutter analyze` e `flutter test`. Com `flutter run` no celular de E01, observar a tela inicial da base gerada. Conferir com Git que os arquivos de planejamento continuam presentes e rastreáveis.

### L01 · Criar a lista e ordenar corredores

<a id="t-l01-01"></a>

**T-L01-01.** Em instalação limpa no modo avião, criar Alabarce, renomear a filial e reabrir. Excluir o modelo de ensaio e observar a home vazia.

<a id="t-l01-02"></a>

**T-L01-02.** Criar Bebidas, Limpeza e Padaria vazia. Mover Padaria para o início, fechar o app e conferir ordem e lista vazia ao abri-la.

### L02 · Vincular produtos do catálogo

<a id="t-l02-01"></a>

**T-L02-01.** Cadastrar Coca-Cola 2L. Digitar coca cola 2 L e confirmar a sugestão. Repetir escolhendo manter separado. Distinguir tamanhos 2 L e 3 L e tipos tradicional e zero.

<a id="t-l02-02"></a>

**T-L02-02.** Adicionar Sabão e Água nessa ordem, verificar Água primeiro. Usar Água em outra filial, mover o vínculo original e removê-lo. A outra filial mantém Água.

### L03 · Duplicar o percurso da loja

<a id="t-l03-01"></a>

**T-L03-01.** Duplicar Alabarce como Assaí. Reordenar corredores e mover produto na cópia. Conferir percurso original, corredor vazio e mesmo produto do catálogo.

<a id="t-l03-02"></a>

**T-L03-02.** Com uma compra finalizada em Alabarce, duplicar como Assaí e iniciar pela cópia. Conferir quantidade zero, preços ausentes e histórico da nova filial vazio.

### L04 · Transferir um modelo entre aparelhos

<a id="t-l04-01"></a>

**T-L04-01.** Transferir em modo avião, comparar prévia e ordem após salvar, conferir produtos em ordem alfabética. Renomear cópia e verificar que a original continua independente.

<a id="t-l04-02"></a>

**T-L04-02.** Importar arquivo truncado e outro com último vínculo sem corredor. Conferir que nem o primeiro produto foi criado. Cancelar uma prévia válida. Repetir com nome existente e verificar que nada foi sobrescrito.

<a id="t-l04-03"></a>

**T-L04-03.** Com Coca-Cola 2L no catálogo, importar Coca Cola 2 L e confirmar o vínculo. Repetir escolhendo criar produto distinto. Nenhuma das escolhas muda os vínculos anteriores.

### C01 · Iniciar e recuperar o percurso

<a id="t-c01-01"></a>

**T-C01-01.** Tentar iniciar sem modelo e com uma lista sem corredores. Adicionar um corredor vazio e tocar iniciar duas vezes. Editar depois o modelo e verificar que o percurso copiado continua o mesmo.

<a id="t-c01-02"></a>

**T-C01-02.** Saltar até Padaria vazia, encerrar o processo e retomar ali. Voltar a Bebidas, cancelar descarte, depois confirmar. Verificar catálogo e modelo intactos, sem gasto e com início liberado.

<a id="t-c01-03"></a>

**T-C01-03.** Tentar iniciar por outra filial com carrinho em andamento. Cancelar descarte e recuperar os mesmos dados. Confirmar descarte e iniciar pela segunda filial.

### C02 · Marcar produtos e acrescentar variações

<a id="t-c02-01"></a>

**T-C02-01.** Em uma linha ir de zero a dois, editar diretamente para cinco e voltar a zero. Confirmar posição e abrir detalhes pelos dois caminhos. Recusar quantidade negativa ou inválida sem perder a anterior.

<a id="t-c02-02"></a>

**T-C02-02.** Em corredor vazio adicionar macarrão Renata, depois Dona Benta. Editar e remover apenas Renata. Tornar Dona Benta pendente. Reabrir e conferir marca, posição e quantidade.

<a id="t-c02-03"></a>

**T-C02-03.** Editar uma variação no segundo corredor, deixar outra zerada e encerrar o processo sem usar botão Salvar compra. Reabrir no mesmo corredor e conferir todos os campos.

### C03 · Conferir valores e preços ausentes

<a id="t-c03-01"></a>

**T-C03-01.** Duas linhas de R$ 0,025 devem totalizar R$ 0,06, após arredondar cada uma para R$ 0,03. Coca a R$ 10 em Bebidas e 5 detergentes a R$ 2 em Limpeza dão R$ 10 por corredor e R$ 20 no total fixo. Para 630 g a R$ 28,35 no modo total exibir R$ 45/kg mantendo R$ 28,35.

<a id="t-c03-02"></a>

**T-C03-02.** Comparar preço vazio com R$ 0,00 digitado e confirmado. Só o vazio conta como ausente. Com duas linhas sem preço em corredores distintos conferir “Aguardando preços”, informar R$ 7,29 em uma com dois pacotes e ver R$ 14,58 parcial. Abrir a contagem e zerar a outra linha. O total passa a completo. Zerar os pacotes retira R$ 14,58.

### H01 · Confirmar no caixa uma única vez

<a id="t-h01-01"></a>

**T-H01-01.** Com todas as quantidades em zero, conferir bloqueio e opção de descarte sem gasto. Com duas marcas positivas, deixar uma sem preço. Ver bloqueio, informar preço, manter terceira linha zero sem preço. Confirmar e encontrar só as duas marcas.

<a id="t-h01-02"></a>

**T-H01-02.** Com soma de R$ 20 e pago corrigido e confirmado em R$ 19, preservar os dois valores e computar R$ 19 uma única vez no gasto. Tocar confirmar duas vezes e interromper/reabrir no retorno. Ver um registro e um gasto. Simular falha de gravação antes do sucesso e retomar a revisão inteira.

<a id="t-h01-03"></a>

**T-H01-03.** Após confirmar uma compra de R$ 20, começar outra pela mesma lista. Conferir zero nas quantidades e preço atual ausente. Descartar e conferir uma única compra de R$ 20 no histórico.

### H02 · Reaproveitar produtos ao finalizar

<a id="t-h02-01"></a>

**T-H02-01.** Finalizar três compras, uma por opção. Na segunda escolher apenas um dos novos. Na terceira verificar nova loja e ausência de pendentes na nova lista. O modelo de origem mantém seus pendentes. Repetir confirmação não duplica vínculo nem modelo.

<a id="t-h02-02"></a>

**T-H02-02.** Iniciar, apagar o modelo de origem e finalizar. Conferir que nenhuma lista foi recriada implicitamente. Para reaproveitar, criar modelo com novo nome.

### H03 · Consultar uma compra como ocorreu

<a id="t-h03-01"></a>

**T-H03-01.** Finalizar em duas datas. Renomear produto e loja, excluir a lista original. Reabrir a compra mais antiga e conferir os nomes, a ordem, os valores e as duas marcas originais. Verificar leitura exclusiva pela tela e pela operação pública de alteração.

### P01 · Buscar e consultar o produto

<a id="t-p01-01"></a>

**T-P01-01.** Buscar Assaí para achar produto nunca comprado. Buscar Nestlé, nome com acento e trecho de observação. Cada produto aparece uma vez. Corrigir o nome e conferir grafia anterior no registro.

<a id="t-p01-02"></a>

**T-P01-02.** Finalizar duas marcas de macarrão na mesma compra. Abrir o produto e ver duas variações e uma compra. Nova ocorrência em outra compra aumenta a contagem para duas.

### P02 · Consultar menor e último preço comparável

<a id="t-p02-01"></a>

**T-P02-01.** Com mínimo R$ 6,49 e atual R$ 7,29 indicar R$ 0,80 acima por pacote. Para dois mostrar R$ 14,58. Digitar abaixo do mínimo e descartar: recorde intacto. Finalizar e conferir atualização.

<a id="t-p02-02"></a>

**T-P02-02.** Registrar dois mínimos iguais em dias/lojas diferentes e depois um preço maior. Verificar separadamente menor e último com suas datas e lojas. Embalagem diferente e primeira compra ficam sem referência.

<a id="t-p02-03"></a>

**T-P02-03.** Se houver base anterior compatível com registro incompleto, abrir por produto e por corredor. Preservar o pago informado e a ausência de preço, sem oferecer complementação. Nova compra incompleta continua bloqueada.

### P03 · Ver gastos por período

<a id="t-p03-01"></a>

**T-P03-01.** Com referência em dezembro de 2026, o filtro de ano anterior inclui todas as compras entre 01/01 e 31/12/2025 e exclui 2026. Com compras de R$ 10 e R$ 20 nas datas-limite e uma externa, filtrar intervalo inclusivo e obter R$ 30. Soma dos pontos deve dar R$ 30. Testar os oito períodos, intervalo vazio a R$ 0 e início posterior ao fim com correção.

### A01 · Conhecer o app e ajustar aparência

<a id="t-a01-01"></a>

**T-A01-01.** Conferir a composição de vidro verde/laranja, legibilidade dos controles e rótulos sobre transparência nas telas principais em cada tema. Em primeira abertura offline percorrer cinco passos (listas, percurso, quantidades, preços e caixa). Reiniciar, rever em Configurações, alternar temas e testar contraste e texto ampliado. Conferir ausência de personalização de cores/ícones por entidade.

### A02 · Escolher unidades padrão e próprias

<a id="t-a02-01"></a>

**T-A02-01.** Cadastrar bandeja com sigla bdj, reabrir o painel e registrar duas bandejas. Verificar que embalagem por bandeja pode mudar independentemente da quantidade. Rejeitar nome ou sigla em branco.

### A03 · Ditar o nome no editor de lista

<a id="t-a03-01"></a>

**T-A03-01.** Em modo avião ditar “Adiciona feijão”. Ver texto editável, sem executar ação. Corrigir para Feijão e confirmar. Repetir para corredor, cancelar outra captura e recusar microfone: digitação continua disponível.

### A04 · Ler o preço da etiqueta

<a id="t-a04-01"></a>

**T-A04-01.** Em modo avião ler etiqueta de R$ 8,90. Corrigir o resultado para R$ 8,99 e confirmar. Repetir com etiqueta ilegível e permissão negada: editar manualmente sem perder quantidade.

### A05 · Retomar pela notificação local

<a id="t-a05-01"></a>

**T-A05-01.** Iniciar, trocar de corredor, fechar e tocar no aviso. Conferir corredor e aviso único. Dispensar ou negar permissão e retomar pela home. Testar descarte e conclusão, inclusive toque atrasado que não reabre compra encerrada.

### A06 · Validar a jornada na build de produção

<a id="t-a06-01"></a>

**T-A06-01.** Instalar em modo avião a partir do pacote disponível, criar modelo, usar voz/OCR, comprar, retomar, finalizar e consultar. Repetir com permissões recusadas. Atualizar sobre base anterior de teste com compra ativa e histórico. Conferir o mesmo corredor, modelos e valores após reinício.

<a id="t-a06-02"></a>

**T-A06-02.** Em instalação limpa sem conectividade nem sessão de usuário, percorrer criação, confirmação e consultas. Conferir o resultado após reiniciar ainda em modo avião.
