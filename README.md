# Cartógrafo das Mentiras

**Aventura narrativa e puzzle 2D para Android — Godot 4 + GDScript**

> Neste vilarejo, aquilo em que você acredita pode existir. Mas aquilo que você esquece nunca deveria ter existido.

## Estado do projeto
- **Fase atual:** 6 — Direção de arte e HUD (protótipo)
- **Versão:** 0.6.0-prototype
- **Engine:** Godot 4 + GDScript
- **Plataforma-alvo:** Android (desenvolvimento também no desktop)
- **Offline:** sim; o progresso é armazenado localmente

## Executar
1. Instale Godot 4.
2. Importe `project.godot` no Godot Project Manager.
3. Execute com F6/F5.

Testes headless:
```bash
godot --headless --path . --script res://tests/test_belief_system.gd
```

## Controles
**Mapa:** selecione Estrada, Ponte ou Bosque e desenhe com mouse ou dedo.

**Exploração:** abra EXPLORAR, caminhe com WASD/setas ou controles de toque. Aproxime-se dos brilhos e pressione E/Investigar.

**Diálogos:** selecione um morador. Quando uma escolha for desbloqueada, seus botões aparecem abaixo do depoimento.

## Fase 1 — Fundamentos
Mapa desenhável, ferramentas, moradores, crenças, materialização e caderno.

## Fase 2 — Exploração conectada
Personagem top-down, colisões, câmera, controles desktop/toque, rio/ponte e portão do bosque condicionados ao mapa.

## Fase 3 — Narrativa sistêmica
Credibilidade individual, evidências, refutação de mentiras, confronto com Tomé e salvamento local.

## Fase 4 — Progressão e apresentação
- Capítulo 01: A ponte esquecida.
- Capítulo 02: O sino sem sombra.
- Objetivos de capítulo atualizados em tempo real.
- Escolhas exclusivas no confronto com Tomé.
- Decisão de restaurar o sino ou manter o silêncio.
- Tutorial contextual e dispensável.
- Persistência de escolhas, tutoriais vistos e posição do personagem.

## Fase 5 — Preparação mobile e acessibilidade
- Menu de pausa utilizável por toque e resposta ao botão Voltar do Android.
- Preferências locais de tamanho do texto (100%, 115%, 130%) e contraste reforçado.
- Vibração tátil opcional em ações importantes (somente quando suportada no Android).
- Economia de bateria com limite de 30 FPS; modo padrão limitado a 60 FPS.
- Autosalvamento periódico da posição durante a exploração, além das alterações narrativas e pausa/fechamento.
- Áreas de toque ampliadas e margens adaptadas para telas estreitas.
- Inicialização Android obrigatória em paisagem, viewport 1280 × 720 (16:9) e expansão proporcional para telas mais largas.

## Fase 6 — Direção de arte e HUD
- Interface em duas colunas, com identidade visual verde-profundo e papel cartográfico.
- Painel de contexto separado em Vozes, Jornada e Mundo.
- Exploração abre primeiro; controles direcionais e Investigar ficam sobre o cenário.
- Vila redesenhada, rio ilustrado, ponte de madeira, bosque fantasma/materializado e personagem de viajante.
- Carta com curvas de nível, grade discreta e ferramentas mais legíveis.
- Ícone próprio do Cartógrafo integrado ao pacote Android.
- Build Android 0.6.0 (debug), testada no emulador em paisagem 3120 × 1440.

Detalhes e limites: [Revisão visual 0.6.0](docs/REVISAO_VISUAL_0_6.md).

## Preferências e salvamento
Progresso: `user://cartografo_save.json` (formato versão 4).
Preferências: `user://cartografo_settings.cfg`.
Os dois arquivos ficam locais no dispositivo e não exigem conexão.

## Limitações atuais
O traço do mapa ainda ativa marcos predefinidos no mundo, em vez de projetar a geometria exata. A arte procedural e as animações continuam provisórias, e ainda faltam áudio, telas de abertura e validação em aparelhos físicos. O APK atual é de depuração; a assinatura de produção, AAB de release e publicação permanecem pendentes.
