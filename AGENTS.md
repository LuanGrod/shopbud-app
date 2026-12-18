# Shopbud

Trabalhe em português do Brasil. O diretório do projeto é a fonte de verdade. Comece pelo [índice de engenharia](docs/README.md) e registre aqui as decisões futuras. As páginas preservadas em `docs/fontes/` servem como referência histórica.

## Git

Separe os commits por objetivo. Inclua no mesmo commit a mudança e os testes ou documentos que a explicam. Mantenha o repositório local até o usuário pedir uma publicação.

## Execução dos tickets

Inicie um subagente novo por ticket, em ordem de dependência. Depois do commit temático da implementação, confira o aceite e audite a mudança quanto a correção, qualidade e responsabilidades do código. Se houver correções, valide e faça outro commit antes de encerrar o ticket e avançar. Peça intervenção quando uma decisão de produto ou ação pessoal for necessária.

## Galaxy S24

Concentre os testes físicos em A06. Valide os tickets anteriores no notebook e registre no A06 os cenários que dependem de hardware. O acesso ao aparelho se limita ao Shopbud. Restrinja instalação, execução, consultas e testes ao pacote do aplicativo. Qualquer teste que exija mudar configurações do sistema ou interagir com outro aplicativo depende da atuação do dono do telefone. Prefira simular essas condições nos testes do notebook.

## Agent skills

- Consulte o [tracker Markdown local](docs/agents/issue-tracker.md) para selecionar e atualizar tickets.
- Use os [estados de triagem](docs/agents/triage-labels.md).
- Siga o [guia do domínio único](docs/agents/domain.md).
