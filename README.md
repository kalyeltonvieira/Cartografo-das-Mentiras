# Cartógrafo das Mentiras

**Aventura narrativa e puzzle 2D para Android — Godot 4 + GDScript**

> Neste vilarejo, aquilo em que você acredita pode existir. Mas aquilo que você esquece nunca deveria ter existido.

## Estado do projeto
- **Fase atual:** 1 — Fundamentos jogáveis
- **Versão:** 0.1.0-prototype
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
- Selecione Estrada, Ponte ou Bosque.
- Arraste mouse ou dedo sobre o mapa para desenhar.
- Use Apagar e toque perto de um traço para removê-lo.
- Use Desfazer para retirar o último elemento.
- Converse com moradores para revelar testemunhos.

## Regra de crença da Fase 1
Cada testemunho favorável soma +1; cada testemunho contrário soma -1. Só contam os moradores com quem o jogador já conversou.

| Condição | Resultado |
|---|---|
| Sem apoio favorável | Não materializa |
| Saldo positivo menor que 2 | Existe, mas está instável |
| Saldo igual ou maior que 2 | Existe e está estável |
| Saldo zero ou negativo | Desaparece |

## Fase 1
- Mapa interativo por toque/mouse, grade e rosa dos ventos.
- Ferramentas de estrada, ponte, bosque e borracha.
- Quatro NPCs com depoimentos contraditórios.
- Sistema de crenças determinístico e local.
- Prévia do vilarejo com estruturas materializadas.
- Caderno de campo, desfazer e testes da lógica.

## Estrutura
```text
scenes/       Cena principal
scripts/      Estado, mapa, mundo e interface
data/         Dados da vila
tests/        Testes da mecânica
docs/         Decisões e roadmap
```

## Roadmap
- **Fase 1:** fundamentos jogáveis.
- **Fase 2:** exploração 2D, personagem, colisões e rotas.
- **Fase 3:** memória, credibilidade, evidências e mentiras intencionais.
- **Fase 4:** capítulos, progressão, salvamento, áudio e tutorial.
- **Fase 5:** otimização Android, testes em aparelhos e publicação.

A prévia da vila nesta fase ainda não é uma área de exploração controlável. O APK e a validação em dispositivo físico continuam pendentes.
