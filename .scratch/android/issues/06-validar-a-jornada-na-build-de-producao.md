# A06 · Validar a jornada na build de produção

Status: ready-for-agent

Blocked by: [L03](../../listas/issues/03-duplicar-o-percurso-da-loja.md), [L04](../../listas/issues/04-transferir-um-modelo-entre-aparelhos.md), [H02](../../caixa/issues/02-reaproveitar-produtos-ao-finalizar.md), [H03](../../caixa/issues/03-consultar-uma-compra-como-ocorreu.md), [P02](../../consultas/issues/02-consultar-menor-e-ultimo-preco-comparavel.md), [P03](../../consultas/issues/03-ver-gastos-por-periodo.md), [A01](01-conhecer-o-app-e-ajustar-aparencia.md), [A02](02-escolher-unidades-padrao-e-proprias.md), [A03](03-ditar-o-nome-no-editor-de-lista.md), [A04](04-ler-o-preco-da-etiqueta.md), [A05](05-retomar-pela-notificacao-local.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero confiar que consigo fazer a compra inteira no celular offline. Apresentar o tutorial na primeira abertura. Configurações reúne preferências e ajuda. Acionar microfone ou câmera no campo correspondente abre uma revisão local antes da gravação.

## Escopo e aceite

- [ ] Exercitar a build Android de produção em aparelho físico, primeira abertura sem rede, encerramento do processo, reinício, atualização, telas pequenas e acessibilidade.

- [ ] Android primeiro em Flutter/Dart. Listas, compra e consultas funcionam desde a primeira abertura sem conta, servidor, sincronização nem acesso à rede.

## Como verificar

Executar com o dono do S24 uma única rodada física. Incluir a criação, renomeação, reabertura e exclusão da lista de ensaio de [T-L01-01](../../../docs/testes.md#t-l01-01). Mudanças de rede, permissões e configurações do telefone ficam a cargo dele.

- Na primeira abertura a frio, observar a splash nativa e o guia. No Shopbud, alternar os temas, rever o guia e conferir leitura dos produtos sobre o vidro. O dono verifica o brilho do sistema, texto ampliado e bloqueio normal do aparelho. [T-A01-01](../../../docs/testes.md#t-a01-01)

- Com o dono operando o seletor de arquivos do Android, exportar um modelo local e reimportá-lo sem rede. Conferir nome, corredores vazios e posições, escolher uma correspondência e cancelar uma segunda prévia. [T-L04-01](../../../docs/testes.md#t-l04-01) · [T-L04-03](../../../docs/testes.md#t-l04-03)

- Na compra ativa visitar um corredor vazio, encerrar o processo do Shopbud, abrir novamente e retomar nesse corredor. [T-C01-02](../../../docs/testes.md#t-c01-02)

- Instalar em modo avião a partir do pacote disponível, criar modelo, usar voz/OCR, comprar, retomar, finalizar e consultar. Repetir com permissões recusadas. Atualizar sobre base anterior de teste com compra ativa e histórico. Conferir o mesmo corredor, modelos e valores após reinício. [T-A06-01](../../../docs/testes.md#t-a06-01)

- Em instalação limpa sem conectividade nem sessão de usuário, percorrer criação, confirmação e consultas. Conferir o resultado após reiniciar ainda em modo avião. [T-A06-02](../../../docs/testes.md#t-a06-02)

- Na compra de ensaio, cadastrar Bandeja (bdj), selecionar a unidade na edição da variação e conferir duas bandejas após reabrir o Shopbud. [T-A02-01](../../../docs/testes.md#t-a02-01)

No S24, conferir T-A03-01 em instalação limpa e modo avião com Wi-Fi desligado. Medir o tempo entre concluir a fala e exibir o texto na primeira captura e na repetição. Registrar o tamanho do pacote e do app antes/depois do primeiro uso. Ditar “Adiciona feijão”, corrigir e salvar como produto, ditar um nome de corredor, cancelar outro ditado e negar o microfone em nova tentativa. O dono do aparelho cuida das permissões e da rede. Registrar a precisão observada com fala natural em português.

Rever no caixa uma variação sem preço e abrir seus detalhes para corrigir. Com soma de R$ 20 e pago de R$ 19, conferir a leitura acessível da diferença, confirmar e reabrir o app. A consulta deve mostrar somente uma compra e gasto de R$ 19. [T-H01-02](../../../docs/testes.md#t-h01-02)

No caixa do ensaio, selecionar apenas um dos novos produtos para incorporar. Após confirmar, conferir o novo vínculo e os pendentes preservados na lista de origem. [T-H02-01](../../../docs/testes.md#t-h02-01)

Na mesma compra de ensaio, abrir Consultas → Histórico de compras, expandir um corredor e conferir a leitura dos subtotais, das variações e do valor pago. [T-H03-01](../../../docs/testes.md#t-h03-01)

Na mesma compra de ensaio, abrir Produtos e buscar uma marca e a filial. Conferir a contagem das compras com mais de uma variação. Corrigir a grafia do catálogo e ler o nome da época no detalhe. [T-P01-01](../../../docs/testes.md#t-p01-01) · [T-P01-02](../../../docs/testes.md#t-p01-02)

Com o teclado do S24 aberto no preço de um produto já comprado, conferir a referência por apresentação, sua loja, data e diferença. Verificar que o valor anterior fica visível durante a edição. [T-P02-01](../../../docs/testes.md#t-p02-01)

Na variação de ensaio, antes de salvar e ainda sem rede, ler no Shopbud uma etiqueta de R$ 8,90; corrigir para R$ 8,99 e confirmar. Verificar o valor e a quantidade depois de reabrir. Repetir com dois preços distintos, com Voltar durante a leitura, em baixa iluminação e com permissão de câmera recusada pelo dono do telefone. O campo manual deve continuar utilizável. [T-A04-01](../../../docs/testes.md#t-a04-01)

## Referências

[Especificação](../spec.md#a06) · [ADR 0001](../../../docs/adr/0001-persistencia-local-e-evolucao.md) · [ADR 0002](../../../docs/adr/0002-compra-unica-e-memoria-da-compra.md) · [ADR 0005](../../../docs/adr/0005-recursos-android-sem-rede.md) · [Questões de produto](../../../docs/questoes.md)


### Notificação local da compra

Cobrir [T-A05-01](../../../docs/testes.md#t-a05-01) no S24 com o dono do aparelho. Com permissão concedida, iniciar uma compra, trocar de corredor e conferir um único aviso. Tocar nele com o app aberto e após encerrar o processo (sem forçar parada pelo sistema). Em ambos os casos, conferir o corredor persistido e voltar à home. Dispensar o aviso pelo gesto do Android e retornar pela home: a compra continua e o aviso dispensado permanece oculto. Confirmar e descartar em sessões diferentes: o aviso desaparece. Na rodada com permissão negada, retomar pela home e concluir normalmente. O toque atrasado após substituição ou encerramento também tem cobertura automatizada no notebook.

Na mesma compra do ensaio, abrir Consultas → Dashboard de gastos. Com soma de R$ 20 e pago de R$ 19, conferir o gasto de R$ 19 no ponto correspondente, além do total do período. Se houver outras compras no intervalo, somar seus pagamentos ao valor esperado. Expandir “Valores por data”, passar por um intervalo sem gasto e conferir o limite exibido em “Ano civil anterior”. [T-P03-01](../../../docs/testes.md#t-p03-01)
