# Cartógrafo das Mentiras

**Aventura narrativa e puzzle 2D para Android — Godot 4 + GDScript**

> Neste vilarejo, aquilo em que você acredita pode existir. Mas aquilo que você esquece nunca deveria ter existido.

## Estado do projeto
- **Fase atual:** 3 — Narrativa sistêmica
- **Versão:** 0.3.0-prototype
- **Engine:** Godot 4 + GDScript
- **Plataforma-alvo:** Android (desenvolvimento também no desktop)
- **Offline:** sim; sem contas, servidor ou IA generativa

## Executar
1. Instale Godot 4.
2. Importe `project.godot` no Godot Project Manager.
3. Execute com F6/F5.

Testes headless:
```bash
godot --headless --path . --script res://tests/test_belief_system.gd
```

## Controles
**Mapa:** selecione Estrada, Ponte ou Bosque e desenhe com mouse ou dedo. Converse com os moradores para revelar testemunhos.

**Exploração:** abra EXPLORAR, caminhe com WASD/setas ou controles direcionais de toque. Aproxime-se de um brilho e pressione E ou Investigar para recolher uma evidência.

**Confronto:** depois de encontrar o livro do embarcadouro, selecione Tomé e use “Confrontar Tomé com as provas”.

## Fase 1 — Fundamentos
- Mapa interativo, ferramentas de estrada, ponte, bosque e borracha.
- Quatro NPCs com depoimentos contraditórios.
- Sistema determinístico de crenças, caderno e desfazer.

## Fase 2 — Exploração conectada
- Área top-down, personagem, câmera e colisões.
- Rio e bosque abertos apenas por elementos desenhados e sustentados.
- Fragmento de memória interativo.

## Fase 3 — Narrativa sistêmica
- Credibilidade individual e testemunhos ponderados.
- Evidências físicas que corroboram ou refutam afirmações.
- Mentira deliberada de Tomé e confronto narrativo.
- Salvamento automático local: `user://cartografo_save.json`.
- Persistência de testemunhos, mapa, evidências, reputação e confrontos.

## Regra de crença
Cada depoimento contribui com credibilidade / 100. Uma evidência corroboradora acrescenta 0,42 ao tipo de lugar relacionado. Uma afirmação comprovadamente falsa deixa de contar. Ainda é necessário ao menos um testemunho favorável e saldo positivo para materializar um elemento.

## Estrutura
```text
scenes/       Cena principal, jogador e mundo explorável
scripts/      Estado, mapa, jogador, rotas e mundo
data/         Dados da vila e catálogo de evidências
tests/        Testes da mecânica, rotas e persistência
docs/         Decisões e roadmap
```

## Roadmap
- **Fase 1:** fundamentos jogáveis.
- **Fase 2:** exploração 2D, personagem, colisões e rotas.
- **Fase 3:** memória, credibilidade, evidências e mentiras intencionais.
- **Fase 4:** capítulos, progressão, salvamento, áudio e tutorial.
- **Fase 5:** otimização Android, testes em aparelhos e publicação.

**Limitações atuais:** o traço do mapa ainda ativa marcos predefinidos no mundo em vez de projetar sua geometria exata; a persistência é local ao dispositivo. A validação em Android físico e a exportação APK/AAB ainda estão pendentes.
