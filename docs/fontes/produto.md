# App de Lista de Compras — Offline

Registro histórico da página em 18/12/2026. As decisões vigentes estão no [índice de engenharia](../README.md). [Guia de ambiente e prompt](guia.md).

---

<callout icon="🛒" color="green_bg">
<b>Objetivo</b> — Criar listas, acompanhar o total do carrinho durante a compra e consultar quanto cada produto já custou. Tudo funciona offline no Android, sem conta, servidor ou sincronização.
</callout>

<b>Em planejamento · Android primeiro</b>

## Definições confirmadas

Cada lista representa um supermercado ou uma filial. Ela define o nome da loja, os corredores em ordem de visita e os produtos de cada corredor. Toda compra começa a partir de uma lista. Quantidades e preços pertencem à compra. O controle de quantidade segue a opção A. O acabamento de vidro translúcido é provisório.

<b>Voz no MVP</b> — Dentro do app, o único comando disponível será adicionar um produto por vez.

## Fluxo de compra

### Criar e reutilizar listas

- Criar uma lista com o nome do supermercado, cadastrar os corredores, ordenar o percurso e distribuir os produtos. Permitir corredores vazios.
- Duplicar a estrutura inteira, inclusive corredores vazios. Pedir o nome da nova loja e permitir reordenar os corredores e mover produtos de forma independente. Exemplo — duplicar Alabarce como Assaí. Não copiar quantidades, preços ou compras anteriores.
- <b>Exportar lista no MVP</b> — Salvar o modelo em arquivo local, incluindo nome, corredores vazios, produtos e suas posições. A proposta é usar JSON com versão do formato, sem histórico, preços pagos ou quantidades da compra.
- <b>Importar lista no MVP</b> — Selecionar o arquivo no aparelho, conferir o resumo, escolher o nome e criar uma lista independente. Proposta de segurança para os dados — validar antes de salvar, sem sobrescrever listas existentes ou importar parcialmente arquivos inválidos.
- <b>Catálogo compartilhado</b> — Ao duplicar, preservar os vínculos com o catálogo local. Aplicar a mesma normalização no cadastro manual, por voz, na busca e na importação. Sugerir correspondências e deixar o usuário confirmar ou manter produtos distintos. Uma nova lista começa sem compras próprias.

### Iniciar ou retomar

- Iniciar pela lista desejada. A loja já está definida. Sem listas, oferecer criar a primeira. A compra começa com os produtos da lista em quantidade zero e sem preço atual.
- Manter apenas uma compra em andamento. Salvar cada alteração e a posição no percurso. Ao reabrir, oferecer continuar ou descartar com confirmação e iniciar outra. Descartar preserva os modelos e o catálogo e não gera gasto.

### Corredores

Usar “corredor” em todo o app. Cada lista organiza os próprios corredores. “Categoria” era outro nome para o mesmo conceito e não terá cadastro, classificação ou relatório independente.

- Exibir um corredor por vez com setas para anterior e próximo e seletor central para acesso direto. Incluir todos os corredores no percurso e no seletor, mesmo os vazios. Não exigir que todos os itens sejam comprados para avançar.
- No corredor vazio, manter “Adicionar produto” disponível. Nos demais, posicionar essa ação após o último produto. Abrir o formulário completo no corredor atual.
- Fixar no rodapé o subtotal do corredor visível e o total de toda a compra. Ao tocar na contagem de itens sem preço, mostrar os itens afetados de todos os corredores.
- Exemplo de teste — Coca-Cola 2 L a R$ 10 em Bebidas e cinco detergentes a R$ 2 em Limpeza. Em Limpeza, exibir R$ 10 no corredor e R$ 20 no total. Voltar a Bebidas mantém R\$ 20 no total.

### Controles de quantidade — opção A

- Exibir nome, menos, quantidade, mais e reticências. Zero significa pendente. Quantidade maior que zero coloca o produto no carrinho. Voltar a zero retira o subtotal sem remover a linha. Manter a posição do produto.
- Tocar na quantidade abre edição numérica direta. Tocar no nome ou nas reticências abre o painel inferior com preço, unidade, marca, embalagem e observação.
- Produtos adicionados durante a compra começam com uma unidade por padrão e podem ser mantidos pendentes com quantidade zero.

### Dados do item

- Quantidade comprada e tamanho da embalagem são independentes. Marca, embalagem e observação são opcionais. Oferecer unidades pré-cadastradas como un, pacote, caixa, dúzia, g, kg, ml e L.
- Permitir várias linhas do mesmo produto na mesma compra. Cada linha tem marca, embalagem, quantidade, unidade, preço e observação próprios. Exemplo — um pacote de macarrão parafuso Renata e outro Dona Benta. Somar os dois subtotais e contar uma compra no histórico do produto.
- Proposta de interface — no painel de detalhes, oferecer “Adicionar outra marca ou embalagem”. Mostrar as variações com controles independentes. Remover uma variação preserva a outra.
- Permitir informar preço unitário ou total. Para 630 g a R$ 28,35, exibir o equivalente a R$ 45,00/kg. Preservar o valor total digitado. Para atacado, informar diretamente o preço praticado na quantidade escolhida.
- Um item pode estar no carrinho com o preço “Não informado”. Não criar campos de desconto.

### Ao tocar no preço

- Abrir um painel inferior com o produto, a quantidade, o campo de preço unitário e o teclado numérico. Manter o menor preço, a data e o supermercado da compra correspondente visíveis acima do teclado, mesmo antes de digitar.
- Exemplo ilustrativo para Feijão carioca, pacote de 1 kg — “Menor preço pago • R$ 6,49 em 12/09/2026”. Se o preço atual for R$ 7,29, indicar “R$ 0,80 acima do menor preço por pacote”. Para dois pacotes, mostrar o subtotal de R$ 14,58.
- Se não houver registro comparável, mostrar “Ainda sem histórico de preço”. Se o preço atual for inferior, indicar “Abaixo do menor preço anterior”. Atualizar o recorde ao finalizar a compra.
- Salvar o preço sem alterar a quantidade. Manter a referência rápida de menor preço, loja e data na compra. O detalhe do produto mostra seus registros em ordem cronológica.

### Adicionar um produto por voz

Fluxo proposto para o Android, com transcrição offline e microfone ativado por toque.

- Na lista aberta, “Adiciona feijão” inclui feijão nessa lista. Se o comando indicar uma lista, como em “Adiciona feijão na minha lista de compras semanal”, usar a lista indicada. Se o destino for incerto, pedir que a pessoa escolha antes de salvar.
- Na compra, interpretar “dois pacotes de feijão” como um produto com quantidade dois. No modelo, guardar apenas o produto. Permitir desfazer.
- Para “Adiciona arroz e feijão”, manter a lista intacta e pedir “Diga um produto por vez”. Em caso de dúvida sobre o nome, permitir revisar a transcrição.
- Remover itens, marcar compras, editar preços, criar listas, consultar gastos e agendar lembretes por voz ficam fora do MVP.

### Revisão no caixa

- Enquanto a compra está aberta, permitir corrigir dados, preços e quantidades e remover itens. Na revisão, mostrar supermercado, itens por corredor, pendências, preços ausentes e valor final pago. Não aplicar desconto separado.
- Antes de gravar, avisar que a finalização é definitiva e oferecer “Voltar e corrigir” e “Confirmar compra”. Se houver preços ausentes, identificá-los como “Não informado”.
- Registrar apenas produtos com quantidade positiva. Preservar a lista de origem por padrão. Permitir incorporar produtos novos selecionados ou criar uma lista com os comprados, informando o supermercado da nova lista.
- Manter os itens pendentes no modelo original. Confirmar a finalização uma única vez e liberar o início da próxima compra.

## Consultas e produtos no MVP

### Dashboard de gastos

Exibir apenas o total gasto no período e um gráfico de linha com a evolução dos gastos. O único filtro é o período. Disponibilizar mês atual, últimos 30 dias, últimos três meses, últimos seis meses, ano atual, último ano, período completo e personalizado com início e fim inclusivos.

Proposta de visualização — cada ponto mostra o gasto do dia, da semana ou do mês, conforme a duração do intervalo. A soma dos pontos corresponde ao total exibido. Mostrar R\$ 0 nos intervalos sem compras e distinguir compras sem valor final informado.

### Produtos e busca

- Um campo de busca para nome do produto, marca, observação e nome da lista. Incluir produtos vinculados à lista mesmo que ainda não tenham sido comprados. Exemplo — “Assaí” localiza os produtos dessa lista e “Nestlé” localiza os da marca.
- Normalizar nomes sem perder a grafia original. Ignorar diferenças de caixa, acentos, hífens, espaços repetidos e espaçamento entre número e unidade. “Coca-Cola 2L”, “Coca Cola 2 L” e “coca-cola 2l” geram a mesma sugestão. Preservar diferenças de tamanho e tipo, como 2 L e 3 L ou tradicional e zero. Nunca mesclar automaticamente por semelhança.
- Ao abrir o produto, mostrar o número de compras distintas em que ele aparece e o histórico por data, lista, quantidade, unidade e preço pago. Exibir “Não informado” quando faltar preço. Manter o vínculo de cada registro com a loja.
- Manter o cadastro automático e permitir corrigir o catálogo. Sem filtros adicionais, comparador entre supermercados ou comparação proporcional entre embalagens.

### Histórico de compras

- Listar compras finalizadas por data, com supermercado e total pago. Abrir a compra para ver o total geral e os subtotais por corredor. Expandir um corredor para ver produtos, quantidades, unidades, preços e observações da época.
- <b>Somente leitura após a confirmação.</b> Permitir consultar a compra e expandir os corredores. Não permitir editar, excluir ou completar preços ou totais posteriormente. Não oferecer ações de alteração na tela de histórico. Mudanças posteriores no catálogo e nos modelos preservam os dados da compra original.
- Se faltarem preços, sinalizar subtotais parciais. Exibir o valor final pago mesmo quando ele for diferente da soma conhecida dos itens.

### Navegação proposta

Manter Listas, Produtos e Consultas na navegação inferior. Em Consultas, acessar Dashboard e Histórico. O MVP inclui duplicação, importação e exportação de modelos de lista. A exportação de relatórios fica fora desta versão.

## Regras propostas para o carrinho e o histórico

- <b>Totais</b> — Somar os subtotais dos itens no carrinho com preço informado, por corredor e no geral. Se informado o total da linha, utilizá-lo diretamente. Se informado o unitário, multiplicar pela quantidade na unidade correspondente. Preços históricos são apenas referência.
- <b>Preço ausente</b> — Permitir marcar o item mesmo assim. Se houver valores conhecidos, mostrar “Total parcial” e a contagem de itens sem preço. Se nenhum marcado tiver preço, mostrar “Aguardando preços”.
- <b>Referência de preço na compra</b> — Usar o menor preço unitário confirmado para o mesmo produto e apresentação em compras finalizadas. Mostrar a data e a loja, escolhendo a ocorrência mais recente em caso de empate.
- <b>Unidades</b> — Manter o cálculo do subtotal por peso ou volume. Não misturar embalagens diferentes para sugerir um preço. Não exibir tabela de comparação proporcional.
- <b>Qualidade do histórico</b> — Ignorar pendências, preços ausentes e compras em andamento. O valor final pago não altera o preço individual de nenhum produto.
- <b>Gasto no período</b> — Considerar o valor final confirmado uma única vez, pela data da compra. Não somar novamente subtotais. A regra para finalizar sem valor total segue em aberto.

## Direção visual provisória

Inspirar-se no iOS clássico com superfícies translúcidas, desfoque do fundo, reflexos discretos e bordas iluminadas. Manter alto contraste nos nomes, quantidades e totais. Usar divisórias finas, painel inferior para detalhes e controles que respeitem a navegação e o teclado do Android. Manter o bloqueio de tela normal.

Revisar a aparência quando chegarem as referências visuais. A opção A define a interação com a quantidade. A paleta, as transparências, os reflexos e a composição continuam em avaliação.

## Stack técnica

| Tecnologia | Responsabilidade |
| --- | --- |
| [Flutter](https://flutter.dev/)  • Dart | Framework mobile e linguagem |
| [SQLite](https://sqlite.org/) | Armazenamento relacional local |
| [Drift](https://drift.simonbinder.eu/) | Banco tipado, consultas reativas e migrations |
| [Riverpod](https://riverpod.dev/) | Estado, dependências e integração de dados |
| [GoRouter](https://pub.dev/packages/go_router) | Navegação entre telas |
| Flutter Cupertino e tema próprio | Componentes de inspiração iOS e navegação adaptada ao Android |
| flutter\_test | Testes unitários e de widgets |

<b>Decisão técnica proposta:</b> Flutter em vez de React Native, pela consistência visual, renderização própria e conjunto integrado de componentes e animações. Ambos atendem aos requisitos; a decisão não depende da familiaridade com a linguagem, pois o desenvolvimento será auxiliado por IA.

## Arquitetura

<callout icon="💾" color="gray_bg">
Interface Flutter → Providers Riverpod → Repositórios → Drift → SQLite no dispositivo.

SQLite será a fonte de verdade. Nenhuma funcionalidade principal deverá depender de rede, serviços de terceiros ou de um servidor.
</callout>

<b>Organização sugerida:</b> arquitetura por funcionalidades, com separação entre interface, lógica de aplicação e acesso aos dados. Evitar abstrações e dependências prematuras.

```txt
lib/
  app/                # Tema e rotas
  core/
    database/         # SQLite, Drift e migrations
  features/
    shopping_lists/
      data/
      application/
      presentation/
    settings/
  main.dart
```

## Modelo de dados proposto

| Entidade | Dados principais |
| --- | --- |
| Listas | ID, nome do supermercado ou filial |
| Corredores | ID, lista, nome e posição no percurso, inclusive sem produtos |
| Produtos e vínculos | Catálogo local com ID estável, nome e apresentação. Cada vínculo define corredor e posição do produto |
| Compras | Lista de origem obrigatória, nome da loja no momento da compra, estado, corredor atual, data e valor final |
| Itens da compra | ID próprio por linha, compra, produto, nome, corredor, marca, observação, embalagem, quantidade, unidade, modo de preço, preço e subtotal. Permitir repetir o produto na compra |

Armazenar dinheiro em centavos e quantidades em unidades inteiras de base, como gramas e mililitros. Arredondar o subtotal de cada linha ao centavo antes de somar. O histórico deve permanecer íntegro mesmo após editar ou excluir a lista original.

## Checklist de desenvolvimento

### 1. Preparação

- [x] Definir finalidade, cadastro automático, finalização, plataforma inicial e controle de quantidade.
- [ ] Prototipar o fluxo de inclusão de itens até a revisão no caixa.
- [ ] Criar projeto Flutter e repositório Git.
- [ ] Configurar análise estática, formatação e dependências.
- [ ] Definir tema, tipografia, componentes e navegação.

### 2. Persistência local

- [ ] Implementar esquema SQLite e migrations com Drift.
- [ ] Criar repositórios de listas, corredores, produtos e compras.
- [ ] Implementar consultas reativas e testes das operações CRUD.

### 3. Funcionalidades do MVP

- [ ] Implementar inclusão de um produto por comando de voz dentro do app, com transcrição local e opção de desfazer.
- [ ] Desenvolver tela de listas e fluxo de criação.
- [ ] Desenvolver detalhes da lista e gerenciamento de itens.
- [ ] Implementar quantidade na linha, detalhes em painel inferior e navegação por todos os corredores.
- [ ] Implementar cadastro automático, busca local e tratamento de duplicatas.
- [ ] Recalcular o carrinho ao marcar, desmarcar ou alterar preço e quantidade. Sinalizar totais parciais.
- [ ] Consultar o menor preço comparável e a data ao tocar no preço. Testar empate, primeira compra e embalagens diferentes.
- [ ] Implementar revisão, registro da compra, atualização seletiva do modelo e criação de outra lista.
- [ ] Duplicar Alabarce como Assaí, reordenar e verificar a independência dos dois percursos e a retomada no corredor correto.
- [ ] Implementar exportação e importação offline de modelos, com prévia e validação.
- [ ] Implementar o total gasto e o gráfico de linha com o filtro de período.
- [ ] Implementar busca única nos quatro campos e histórico por produto.
- [ ] Implementar revisão com correção e remoção de itens antes da confirmação. Bloquear edição e exclusão após finalizar, inclusive na camada de dados.
- [ ] Permitir marcas e embalagens independentes para o mesmo produto na mesma compra.
- [ ] Tratar estados vazios, validações e exclusões.

### 4. Qualidade e distribuição

- [ ] Testar em modo avião desde a primeira abertura.
- [ ] Verificar dados após fechar, reiniciar e atualizar o aplicativo.
- [ ] Testar migrations sem perda de dados.
- [ ] Verificar acessibilidade, navegação e layout em diferentes telas.
- [ ] Gerar e testar uma build de produção Android.

## Critérios de conclusão do MVP

- Em modo avião, o comando “Adiciona feijão” inclui apenas feijão na lista aberta. Um comando com dois produtos distintos ou outra ação não altera os dados.
- É possível criar uma lista, adicionar produtos e concluir uma compra sem internet.
- Nenhuma conta, login ou chamada a API externa é necessária.
- Os produtos e seus estados permanecem salvos após reiniciar o aplicativo.
- Sem uma lista não é possível iniciar uma compra. Atravessar um corredor vazio permite incluir um produto ali. Mudar a ordem na cópia preserva a lista original.
- Dois pacotes a R$ 7,29 somam R$ 14,58. Reduzir a quantidade a zero retira esse valor do carrinho.
- Ao tocar no preço, o menor preço pago e a data aparecem sem sair da lista. Um valor menor digitado e descartado não altera o histórico.
- O aplicativo funciona sem erros nos testes essenciais de uma build de produção.
- Reutilizar uma lista preserva a compra anterior e não duplica gastos.
- Exportar e reimportar em modo avião preserva a ordem dos corredores, inclusive vazios, e dos produtos. A cópia não herda o histórico nem altera a original.
- Uma busca por lista retorna também produtos sem compras. Uma busca por marca retorna os produtos correspondentes sem duplicação.
- Uma compra finalizada permite consulta e expansão dos corredores. Não é possível editar ou excluir o registro nem completar valores depois.
- Duas marcas de macarrão parafuso na mesma compra mantêm preços e quantidades independentes. Ambas entram no total e permanecem visíveis no histórico.
- Variações de grafia sugerem o produto existente, sem mesclagem automática.
- Alterar o nome de um produto não modifica compras passadas.

## Possíveis melhorias futuras

- Simulador de compras por lista, com escolha global entre menor preço e último preço registrado. Detalhes adiados para uma versão futura.
- Backup completo e restauração dos dados do aplicativo, incluindo o histórico. A transferência de modelos de lista permanece no MVP.
- Compartilhamento da lista como texto.
- Modelos recorrentes e leitura de código de barras.
- Versão para iOS.

## Decisões em aberto

- Nome, paleta e identidade visual.
- Revisar a aparência do protótipo com as referências visuais que serão enviadas.
- Definir se a confirmação exige o total pago quando existem itens sem preço informado.
- Definir o tratamento dos produtos que deixam de ser usados no catálogo, preservando o histórico.
- Confirmar se “último ano” significa ano civil anterior ou últimos 12 meses.

<page url="https://app.notion.com/p/43aaf6b4b98b817099b1cdc607657c8d">
Ubuntu + Flutter no celular \| Prompt de planejamento para o Codex
</page>
