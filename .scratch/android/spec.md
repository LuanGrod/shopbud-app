# Usar os recursos do aparelho offline

Status: ready-for-agent

## Problema

Preciso começar sem internet e continuar a compra quando algum recurso do celular estiver indisponível.

## Solução e percurso

Apresentar o tutorial na primeira abertura. Configurações reúne preferências e ajuda. Acionar microfone ou câmera no campo correspondente abre uma revisão local antes da gravação.

## Histórias

1. Como pessoa que faz compras, quero rever as instruções e ler os totais no tema de minha preferência.

2. Como pessoa que faz compras, quero registrar a unidade em que compro um produto.

3. Como pessoa que faz compras, quero ditar o nome de um corredor ou produto e revisar sua grafia.

4. Como pessoa que faz compras, quero copiar o preço da etiqueta após conferir o reconhecimento.

5. Como pessoa que faz compras, quero voltar diretamente ao corredor de uma compra em andamento.

6. Como pessoa que faz compras, quero confiar que consigo fazer a compra inteira no celular offline.

## Regras, estados e critérios de aceite

<a id="a01"></a>

### História 1 · Conhecer o app e ajustar aparência

- Splash nativa, tutorial inicial de 5–6 passos e central em Configurações. Oferecer temas claro, escuro e sistema. Ícones funcionais. Manter bloqueio de tela normal.

**Direção visual confirmada pelo dono do produto.** Glassmorphism com referências a Frutiger Aero e liquid glass. Usar profundidade, contornos iluminados, reflexos e degradês verdes com acentos laranja. Aplicar o vidro nos cabeçalhos e painéis; usar uma base suficientemente opaca onde houver texto, valores ou controles. Preservar rótulos de ação e ícones funcionais em todos os temas.

| Papel | Tema claro | Tema escuro |
| --- | --- | --- |
| Fundo | Menta `#EDFAF1` | Floresta `#10281F` |
| Texto principal | `#16352B` | `#EDFAF1` |
| Ação principal | Verde `#176348` com texto branco | Verde `#8CE4B4` com texto `#10281F` |
| Destaque | Laranja `#A94408` com texto branco | Damasco `#FFB277` com texto `#302012` |

Conferir legibilidade sobre a composição final com transparência, incluindo texto ampliado e estados de foco. A direção se aplica a todo o aplicativo. A paleta é compartilhada entre lojas, corredores e produtos.

<a id="a02"></a>

### História 2 · Escolher unidades padrão e próprias

- Oferecer un, pacote, caixa, dúzia, g, kg, ml e L. Permitir unidade personalizada por nome e sigla, persistida para seleção posterior.

<a id="a03"></a>

### História 3 · Ditar o nome no editor de lista

- Microfone acionado por toque apenas no campo de nome de produto ou corredor durante a edição da lista. Transcrever offline, editar, confirmar manualmente e sugerir correspondência como na digitação.

<a id="a04"></a>

### História 4 · Ler o preço da etiqueta

- OCR local somente no preço da etiqueta. Revisar e corrigir antes de aplicar. Leitura ambígua, cancelamento e recusa de câmera preservam o preço anterior.

<a id="a05"></a>

### História 5 · Retomar pela notificação local

- Manter no máximo um aviso local da ativa. Toque recupera o corredor atual. Cancelar ao descartar ou concluir. Home retoma mesmo com aviso dispensado ou sem permissão.

<a id="a06"></a>

### História 6 · Validar a jornada na build de produção

- Exercitar a build Android de produção em aparelho físico, primeira abertura sem rede, encerramento do processo, reinício, atualização, telas pequenas e acessibilidade.

- Android primeiro em Flutter/Dart. Listas, compra e consultas funcionam desde a primeira abertura sem conta, servidor, sincronização nem acesso à rede.

## Dados e transições

[Modelo relacional, cardinalidades e transições](../../docs/modelo.md). Os critérios de cada história definem os resultados visíveis das operações.

## Acessibilidade e falhas

Testar contraste, tema do sistema, texto ampliado, TalkBack, teclado e retorno do Android. Toda ação por ícone tem nome acessível e equivalente manual para voz e câmera. Se uma edição não puder ser gravada, manter os dados anteriores e permitir corrigir ou tentar novamente.

## Estratégia de testes

[Plano por história, com entradas e resultados esperados](../../docs/testes.md). Exercitar as telas públicas, comparar dados antes e depois da reabertura e validar o caminho de erro indicado em cada caso.

## Limites e questões

Sem interpretação de comandos, áudio contínuo, OCR de nota fiscal nem personalização visual por entidade. [Decisões pendentes](../../docs/questoes.md).
