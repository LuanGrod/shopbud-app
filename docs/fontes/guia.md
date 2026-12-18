# Ubuntu + Flutter no celular | Prompt de planejamento para o Codex

Registro histórico da página em 18/12/2026. As decisões vigentes estão no [índice de engenharia](../README.md). [Página de produto](produto.md).

---

Projeto de origem · <mention url="https://app.notion.com/p/438af6b4b98b81a58ab3e4bdd8923c22">App de Lista de Compras — Offline</mention>

<b>Objetivo da primeira sessão</b> — gerar documentação de engenharia no notebook. A seção 1 já permite começar o planejamento. As seções 3 a 6 preparam o Flutter para a implementação posterior. O app funciona offline. Downloads, Codex e consulta ao Notion precisam de internet.

## 1. Preparar o agente no Ubuntu

Use o Codex CLI em Bash. Se já tem o CLI, confira a versão e pule a instalação. [Instalador oficial](https://developers.openai.com/codex/cli/).

```bash
sudo apt update
sudo apt install -y curl git
curl -fsSL https://chatgpt.com/codex/install.sh | sh
```

Reabra o terminal e entre na pasta do projeto. Confira o caminho antes de iniciar o Codex.

```bash
cd "$HOME/test/shopbud" && pwd
codex --version
codex login
codex mcp list
```

Se o Notion ainda não estiver configurado, adicione o servidor oficial. Autorize no navegador a conta com acesso ao projeto. A conexão do ChatGPT não garante acesso pelo terminal. Não cole tokens no prompt.

```bash
codex mcp add notion --url https://mcp.notion.com/mcp
codex mcp login notion
codex mcp list
```

Instale o plugin de [Matt Pocock](https://github.com/mattpocock/skills) se ainda não estiver disponível. Se o CLI não reconhecer plugin, atualize o Codex ou use a alternativa interativa do repositório com npx skills@latest add mattpocock/skills -a codex, caso tenha Node e npx. Escolha apenas um método.

```bash
codex plugin marketplace add mattpocock/skills
codex plugin add mattpocock-skills@mattpocock
codex
```

Na sessão, confira /mcp e as skills disponíveis. Se preferir iniciar a configuração manualmente, selecione setup-matt-pocock-skills pelo menu de skills e escolha Markdown local e domínio único. Para conferir o acesso, peça que leia apenas o título e as seções da página raiz pelo ID do prompt. Se o navegador autorizar outro workspace, refaça o login no correto.

## 2. Prompt para copiar no terminal do Codex

Cole o bloco inteiro dentro da sessão do agente. A seção 3 do próprio prompt registra as correções da sexta rodada que faltavam na página principal.

```txt
Trabalhe em ~/test/shopbud, diretório do projeto App de Lista de Compras — Offline. Confirme o caminho antes de gravar arquivos. Trabalhe em português do Brasil. Sua entrega nesta sessão é a documentação de engenharia pronta para alimentar futuras sessões de implementação. Crie e valide os arquivos no repositório agora. Não implemente o app, não execute flutter create aqui, não instale dependências do app, não faça commit, push nem publique issues. Use o Notion só para leitura.

1. Reconstrua o contexto sem depender do histórico do chat
Leia AGENTS.md aplicável, confira diretório, Git, arquivos não rastreados, convenções e documentação existente. Preserve o trabalho local. Uma pasta sem código é esperada.
Use a ferramenta fetch do MCP do Notion com a página raiz https://www.notion.so/438af6b4b98b81a58ab3e4bdd8923c22 (ID 438af6b4-b98b-81a5-8ab3-e4bdd8923c22). Confirme o título “App de Lista de Compras — Offline”. Leia a página inteira, inclusive tabelas, checklist, critérios, modelo proposto e decisões em aberto. Siga subpáginas de produto relevantes e recupere trechos truncados. Ignore esta página de instruções na recursão. Não vasculhe o workspace inteiro. Se faltar acesso, peça conexão ao MCP ou exportação Markdown da raiz e identifique o que não pôde validar. Não invente conteúdo.
Registre fontes, seções e data da leitura. Use as decisões da sexta rodada abaixo para corrigir trechos antigos. Preserve revisões explícitas posteriores do dono do projeto. Sinalize divergências reais. Diferencie confirmado, proposta, hipótese e futuro.

2. Aplique as práticas de Matt Pocock
Confira as skills disponíveis e leia as instruções instaladas pertinentes. Use setup-matt-pocock-skills uma vez por projeto, com tracker local Markdown, contexto único e convenções de triagem locais. Respeite a configuração existente e não habilite publicações remotas. Use domain-modeling e grill-with-docs para consolidar linguagem e decisões. Reserve wayfinder para dependências de decisão realmente complexas. Use to-spec para sintetizar e to-tickets para decompor. Se uma skill exigir invocação manual ou estiver indisponível, declare isso, siga o formato documentado em https://github.com/mattpocock/skills quando acessível e produza os artefatos locais equivalentes. Não alegue execução inexistente. Não execute implement, implement-spec nem TDD nesta etapa.
Resolva primeiro pelo Notion e pelo repositório. Pergunte uma coisa por vez apenas se a resposta mudar uma decisão estrutural que não possa esperar. Inclua recomendação e consequências. Avance nos documentos independentes e marque os demais bloqueados.

3. Decisões consolidadas que prevalecem sobre trechos antigos
• Android primeiro, Flutter/Dart offline desde o primeiro uso. Sem conta, servidor ou sincronização. Base técnica sugerida em Notion com Drift/SQLite, Riverpod e GoRouter. Valide alternativas sem transformar propostas em decisões do usuário.
• Cada lista representa uma loja ou filial. Edição em duas telas. Primeiro, corredores em ordem manual, inclusive vazios. Ao abrir o corredor, produtos em ordem alfabética. Categoria é sinônimo de corredor. Quantidades e preços pertencem à compra. Duplicar, importar e exportar modelos independentes faz parte do MVP. Não transportar histórico, preços e quantidades dos carrinhos. Normalizar nomes e sugerir correspondências sem mesclar automaticamente.
• Remover produto dentro da lista desfaz o vínculo local. A consulta de produtos já comprados não oferece exclusão. Editar, renomear ou excluir listas jamais altera compras finalizadas. Ao iniciar, copiar o estado da lista. Uma única compra ativa, persistida automaticamente com corredor atual. Retomar ou descartar com confirmação. Nada de compra sem lista.
• Um corredor por tela com anterior, seletor e próximo, incluindo vazios. Zero é pendente. Quantidade positiva entra no carrinho. Controles de menos, número editável e mais. Detalhes em painel inferior. Aceitar variações do mesmo produto na mesma compra com marca, embalagem, unidade, preço e quantidade independentes. Adicionar no fim da relação. Subtotal e total fixos. Preços históricos apenas informativos.
• Durante a compra, preço ausente aparece como “Não informado” e o total é parcial. Bloquear confirmação se qualquer variação com quantidade positiva estiver sem preço. Pendentes com zero não bloqueiam. Permitir corrigir antes. Após confirmar, gravar uma única vez e tornar o histórico imutável, inclusive nomes, loja, corredores, variantes e valores. Sem edição, exclusão ou descontos. Manter as opções de reaproveitamento da lista descritas na raiz.
• Consultas separadas. Dashboard com total e linha por período. Busca única por nome, marca, observação ou loja. Histórico cronológico expansível por corredor. Menor e último preço com data e loja, respeitando comparabilidade. Sem simulador, orçamento, backup integral, comparador dedicado ou exportação de relatórios no MVP.
• Voz é ditado offline acionado no campo de nome de corredor ou produto ao editar a lista. Texto editável e confirmação manual. Sem interpretação de comandos. OCR offline só para preço de etiqueta com revisão manual. Sem nota fiscal. Prever recusa de permissões e entrada manual.
• Única notificação local para a compra ativa. Tocar retoma o corredor. Encerrar ao descartar ou concluir. Permitir retomar pela home mesmo sem permissão ou se dispensada. Não prometer notificação impossível de remover.
• Splash nativa, tutorial inicial de 5–6 passos e central para rever tutoriais em Configurações. Unidades padrão e personalizadas com nome e sigla. Temas claro, escuro e sistema. Ícones funcionais, sem personalizar ícones ou cores por lista, produto ou corredor. Vidro inspirado no iOS é provisório. Nome comercial e visual final pendentes.

4. Escreva os artefatos, adaptando caminhos às convenções existentes
• Crie índice em docs/README.md com mapa de fontes, instruções para retomar, ordem de entrega e links relativos. Complete AGENTS.md de forma curta e aditiva e os guias de domínio e tracker necessários em docs/agents/. Não duplique instruções já existentes.
• GLOSSARY.md na raiz com definições, exemplos, sinônimos e distinções entre modelo, produto global, vínculo local, item, variação, compra ativa e registro histórico.
• docs/adr/NNNN-titulo.md para decisões arquiteturais relevantes, com status, contexto, opções, motivação, consequências, riscos e referências. Avalie persistência e migrações, isolamento do histórico, exclusividade e recuperação da compra, dinheiro e unidades, identidade de produto, formato de intercâmbio e recursos nativos offline. Agrupe decisões relacionadas. Não crie ADR para cada tela nem aprove escolhas não validadas.
• Especificações em .scratch/<funcionalidade>/spec.md, conforme o tracker local. Cubra problema, solução, histórias numeradas, fluxos e estados de tela, regras, dados e transições, erros, acessibilidade, limites do MVP, critérios observáveis e estratégia de testes. Inclua modelo relacional conceitual e invariantes, sem SQL executável. Descreva como testar comportamento por interfaces públicas. Não invente nomes de APIs ou versões.
• Um arquivo por ticket em .scratch/<funcionalidade>/issues/NN-titulo.md. Fatie por resultado utilizável de ponta a ponta. Inclua objetivo, contexto suficiente para outra sessão, links para spec e ADRs, escopo, critérios, testes, dependências explícitas e indicação de autonomia ou decisão humana. Use IDs inequívocos entre funcionalidades. Sem tickets de implementação para itens futuros. Evite tarefas genéricas por camada.
• Matriz de rastreabilidade e plano de testes. Cada regra confirmada deve ligar fonte, spec, ticket e teste. Registre questões abertas com proposta, impacto e tickets afetados. Exemplos a verificar são o significado de último ano, preço zero, diferença entre soma e valor pago, arredondamento e comportamento de preço total ao mudar quantidade. Não reabra decisões fechadas.

5. Valide antes de encerrar
Teste a coerência dos documentos com cenários concretos. Coca de R$ 10 mais 5 detergentes de R$ 2 dão R$ 20 no total e R$ 10 por corredor. 630 g por R$ 28,35 equivalem a R$ 45/kg sem alterar o valor digitado. Duas marcas de macarrão na mesma compra contam como uma compra distinta do produto. Se faltar o preço de uma delas, bloquear confirmação. Cubra retomada após encerramento, dupla confirmação, remoção da lista após compra, importação inválida sem gravação parcial, corredor vazio e uso sem rede ou permissões.
Confira links locais, cobertura do MVP, números, ciclos e dependências ausentes, arquivos ignorados pelo Git e possíveis conflitos. Não altere .gitignore silenciosamente. Reexecuções devem atualizar os documentos sem duplicar tickets. Ao terminar, informe caminhos, decisões, pendências, verificações feitas e primeiro ticket desbloqueado. Pare antes da implementação.
```

## 3. Instalar Flutter e Java sem Android Studio

Referência para Ubuntu x86\_64 com Bash, SSD e celular físico. Confira o resultado de uname antes de prosseguir. Use seu usuário para Flutter, SDK e ADB. O sudo se limita aos pacotes do sistema e ao grupo USB. Para projeto novo, use JDK 21 com Gradle 8.5 ou superior compatível. Se o projeto já existir, verifique a versão exigida pelo wrapper e pelo plugin Android.

```bash
uname -m
df -h "$HOME"
sudo apt update
sudo apt install -y curl git unzip xz-utils zip libglu1-mesa openjdk-21-jdk android-sdk-platform-tools-common
sudo usermod -aG plugdev "$USER"
```

Encerre a sessão do Ubuntu e entre novamente para aplicar o grupo. Confira com id. Instale uma única cópia do canal stable. Se já tiver Flutter, ajuste o caminho em vez de clonar novamente.

```bash
mkdir -p "$HOME/develop" "$HOME/Android/Sdk/cmdline-tools" "$HOME/.config"
git clone --branch stable --depth 1 https://github.com/flutter/flutter.git "$HOME/develop/flutter"
cat > "$HOME/.config/lista-compras-env.bash" <<'EOF'
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
export ANDROID_HOME="$HOME/Android/Sdk"
export PATH="$JAVA_HOME/bin:$HOME/develop/flutter/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
EOF
grep -qxF 'source "$HOME/.config/lista-compras-env.bash"' ~/.bashrc || echo 'source "$HOME/.config/lista-compras-env.bash"' >> ~/.bashrc
source "$HOME/.config/lista-compras-env.bash"
java -version
flutter --version
```

O Dart vem com o Flutter. Não é preciso instalar Gradle global, Docker, emulador ou IDE. Se você já usa ANDROID\_SDK\_ROOT, mantenha o mesmo caminho de ANDROID\_HOME.

## 4. Instalar o Android SDK pela linha de comando

Abra [Android Developers](https://developer.android.com/studio#command-tools), encontre <b>Command line tools only</b>, baixe o ZIP de Linux e confira o SHA-256 publicado. Salve em Downloads. O comando pede a localização exata. Se usar outra pasta, informe o caminho absoluto sem aspas.

```bash
ls "$HOME"/Downloads/commandlinetools-linux*.zip
read -r -p "Caminho absoluto do ZIP: " SDK_ZIP
sha256sum "$SDK_ZIP"
```

Depois de comparar o hash, extraia. Se latest já existir, confira a instalação existente antes de substituir qualquer arquivo.

```bash
tmp_sdk="$(mktemp -d)"
unzip -q "$SDK_ZIP" -d "$tmp_sdk" &&
  mv -T -n "$tmp_sdk/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"
test -x "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" && sdkmanager --version
flutter config --android-sdk "$ANDROID_HOME"
flutter config --jdk-dir "$JAVA_HOME"
sdkmanager --licenses
sdkmanager "platform-tools" "platforms;android-36" "build-tools;36.0.0"
flutter doctor --android-licenses
flutter precache --android
flutter doctor -v
```

Leia e aceite interativamente as licenças aplicáveis. A API 36 é a referência do guia consultado. Se o Flutter, Gradle ou algum plugin pedir outra plataforma, Build Tools, NDK ou CMake, consulte sdkmanager --list e instale o identificador exato solicitado. Confira Android toolchain. Avisos sobre Chrome, desktop Linux ou ausência da IDE não impedem por si só o teste no Android.

## 5. Conectar o celular

1. Ative as opções do desenvolvedor tocando sete vezes em Número da versão ou Número da compilação, em Sobre o telefone. O caminho varia por fabricante.
2. Ative Depuração USB, conecte com cabo de dados, desbloqueie e autorize a chave RSA apenas do seu notebook.
3. Confira se o ADB mostra o estado device e o Flutter lista o Android. Use o identificador correspondente.

```bash
adb devices -l
flutter devices
```

Se aparecer unauthorized, desbloqueie e aceite o aviso. Se der no permissions, verifique plugdev, regras udev e o novo login. Se não listar, troque cabo ou porta e rode adb kill-server e adb start-server. Evite sudo adb.

<b>Wi-Fi opcional no Android 11 ou superior</b> — use a mesma rede confiável e habilite Depuração sem fio. Escolha parear com código. Use IP e porta do diálogo de pareamento. Se o telefone não surgir automaticamente, use o endereço da tela principal da depuração sem fio para conectar. As portas podem ser diferentes.

```bash
read -r -p "IP:porta de pareamento: " PAR
adb pair "$PAR"
adb devices -l
# Somente se ainda não aparecer
read -r -p "IP:porta de conexão: " DESTINO
adb connect "$DESTINO"
flutter devices
```

## 6. Validar sem criar o aplicativo real

Teste opcional em pasta temporária, fora do repositório. Rode depois de configurar o SDK. A primeira compilação baixa componentes. O exemplo serve somente para validar a ferramenta e o aparelho.

```bash
(
  set -e
  cd "$(mktemp -d)"
  flutter create --platforms=android teste_ambiente
  cd teste_ambiente
  flutter analyze
  flutter test
  flutter devices
  read -r -p "ID do celular: " CELULAR
  flutter run -d "$CELULAR"
)
```

O teste passou quando o exemplo abre no celular e o terminal aceita r para hot reload. Use q para encerrar. O projeto de teste fica no diretório temporário. No projeto real, após a implementação, teste também câmera, voz, notificações, retomada e funcionamento em modo avião.

## Referências para manutenção

- [Flutter no Linux](https://docs.flutter.dev/install/manual) · [Android com Flutter](https://docs.flutter.dev/platform-integration/android/setup) · [sdkmanager](https://developer.android.com/tools/sdkmanager)
- [Celular no Ubuntu](https://developer.android.com/studio/run/device) · [ADB por Wi-Fi](https://developer.android.com/tools/adb) · [Compatibilidade Java e Gradle](https://docs.gradle.org/current/userguide/compatibility.html)
- [Notion MCP](https://developers.notion.com/guides/mcp/get-started-with-mcp) · [MCP no Codex](https://developers.openai.com/codex/mcp/) · [Skills de Matt Pocock](https://github.com/mattpocock/skills)
