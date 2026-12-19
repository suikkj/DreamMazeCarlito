# Decisão técnica — LightmapGI no R7 (19/12/2026)

## Decisão
**Não usar LightmapGI/`.lmbake` por sala neste jogo.** O R7 fica fechado com PBR, luzes
dinâmicas, glow, SSAO/SSIL, fog volumétrico, `ReflectionProbe` por sala, `Decal` de
sujeira/óleo e as metas de FPS medidas (142–166 fps em 1280×720 e 124–156 fps em
1920×1080 na RX 9070 XT, pior sala 124).

## Motivo
1. **As salas são construídas em tempo de execução** (`world_builder.gd` cria `BoxMesh`/
   `MeshInstance` em `build(loc)` a cada carga; não existem cenas `.tscn` de sala com
   malhas estáticas e UV2). LightmapGI exige geometria estática com UV2 e cenas montadas
   no editor — o custo seria reescrever F1–F8/R0–R9 para cenas estáticas, contrariando a
   arquitetura do projeto e o carregamento por sala do labirinto.
2. **As fontes de luz são dinâmicas** (lâmpadas piscando, velas que acendem/apagam, luz
   vermelha do evento da Enfermaria, lanterna/NV do jogador, vapor/partículas). Um
   lightmap estático não serviria para essas fontes e exigiria re-bake a cada mudança
   de estado de puzzle (velas, fusíveis, gerador, cortina).
3. **Desempenho já supera a meta**: a meta do plano era 60 fps em 1080p; o QA `perf`
   mediu pior sala 124 fps em 1080p e 145 fps em 720p (offscreen, GPU do Lucas) sem
   lightmap.
4. O único ganho que restaria (luz indireta suave em superfícies opacas) é coberto
   parcialmente por `ambient_light_energy`, SSIL e `ReflectionProbe`; o custo/risco não
   se justifica para uma build de 3 jogadores (Lucas + 2 amigos).

## Consequência
Item “LightmapGI/`.lmbake` por sala” do plano de realismo é **encerrado como não
recomendado** (decisão delegada pelo autor: “Qualquer decisão que precisar ser tomada,
te dou a decisão de você tomar ela pelo que achar recomendado para o projeto”). Não há
ação pendente de código/build; `BUILD_REPORT.md` registra as evidências de QA.
