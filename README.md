# Cartógrafo das Mentiras

**Aventura narrativa e puzzle 2D para Android — Godot 4 + GDScript**

> Neste vilarejo, aquilo em que você acredita pode existir. Mas aquilo que você esquece nunca deveria ter existido.

## Estado do projeto
- **Fase atual:** 5 — Preparação mobile e acessibilidade (protótipo)
- **Versão:** 0.5.1-prototype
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

## Preferências e salvamento
Progresso: `user://cartografo_save.json` (formato versão 4).
Preferências: `user://cartografo_settings.cfg`.
Os dois arquivos ficam locais no dispositivo e não exigem conexão.

## Limitações atuais
O traço do mapa ainda ativa marcos predefinidos no mundo, em vez de projetar a geometria exata. A arte, animações e áudio continuam provisórios. APK/AAB assinado, configuração final de exportação, testes em aparelhos Android físicos e publicação permanecem pendentes.
