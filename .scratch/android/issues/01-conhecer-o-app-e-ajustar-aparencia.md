# A01 · Conhecer o app e ajustar aparência

Status: concluído

Blocked by: [L01](../../listas/issues/01-criar-a-lista-e-ordenar-corredores.md)

Autonomia — executar após os bloqueadores.

## Objetivo e contexto

Como pessoa que faz compras, quero rever as instruções e ler os totais no tema de minha preferência. Apresentar o tutorial na primeira abertura. Configurações reúne preferências e ajuda. Acionar microfone ou câmera no campo correspondente abre uma revisão local antes da gravação.

## Escopo e aceite

- [x] Splash nativa, tutorial inicial de 5–6 passos e central em Configurações. Oferecer temas claro, escuro e sistema. Ícones funcionais. Manter bloqueio de tela normal.

- [x] Aplicar a linguagem visual de vidro verde e laranja aos componentes compartilhados. Validar os temas claro, escuro e sistema nas telas de listas e produtos com a paleta da especificação.

## Como verificar

- Em primeira abertura offline percorrer cinco passos (listas, percurso, quantidades, preços e caixa). Reiniciar, rever em Configurações, alternar temas e testar contraste e texto ampliado. Conferir ausência de personalização de cores/ícones por entidade. [T-A01-01](../../../docs/testes.md#t-a01-01)

## Referências

[Especificação](../spec.md#a01) · [ADR 0001](../../../docs/adr/0001-persistencia-local-e-evolucao.md) · [Questões de produto](../../../docs/questoes.md)

## Comentários

Implementação em `3fc2523`. A splash nativa e a capa do aplicativo compartilham um motivo original de citrinos. As superfícies de vidro, o fundo com reflexo e os controles de tema são globais. A central em Configurações permite rever os cinco passos. O banco local guarda o tema e a conclusão do guia.

A revisão de aceite encontrou lacunas na prévia de importação e na cobertura do brilho do sistema. A revisão de qualidade apontou o tema de abertura e as notificações desnecessárias ao editar listas. O commit `ac12f54` corrigiu esses pontos, o recurso Android de abertura e o percurso com texto ampliado. A validação local incluiu a suíte Flutter, análise estática, APK arm64, tela estreita em escala 200%, mudança de brilho com a tela de produtos aberta e capturas de listas, percurso, produtos, guia e configurações. O roteiro no S24 está no A06.
