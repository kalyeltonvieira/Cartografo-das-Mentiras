# Cartógrafo das Mentiras

**Aventura narrativa e puzzle 2D para Android — Godot 4 + GDScript**

> Neste vilarejo, aquilo em que você acredita pode existir. Mas aquilo que você esquece nunca deveria ter existido.

## Estado do projeto
- **Fase atual:** 2 — Exploração conectada
- **Versão:** 0.2.0-prototype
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

**Exploração:** abra a aba EXPLORAR. Use WASD/setas no desktop ou os botões direcionais no celular. A tecla E ou o botão Investigar interage com o fragmento no bosque.

## Regra de acesso
- O rio bloqueia a travessia até que o jogador desenhe uma ponte e ela esteja sustentada por testemunhos.
- A passagem para o bosque só abre quando o jogador desenha a mata e ela está sustentada por testemunhos.
- Se a ponte ou a mata perder sustentação enquanto o jogador estiver além da passagem, a realidade o devolve à margem segura para evitar um soft-lock.
- O fragmento no bosque é coletável uma única vez durante a sessão.

## Fase 1 — Fundamentos
- Mapa interativo por toque/mouse.
- Ferramentas de estrada, ponte, bosque e borracha.
- Quatro NPCs com depoimentos contraditórios.
- Sistema determinístico de crenças.
- Caderno de campo, desfazer e testes da lógica.

## Fase 2 — Exploração conectada
- Área 2D explorável com câmera seguindo o personagem.
- Personagem com colisão física (CharacterBody2D).
- Movimento por WASD/setas e controles direcionais de toque.
- Colisor do rio abre apenas quando existe uma ponte desenhada e sustentada.
- Portão da mata abre apenas quando existe uma mata desenhada e sustentada.
- Estrada, ponte, casas, rio, bosque e fragmento de memória no mundo.
- Retorno seguro quando uma passagem desaparece.
- Testes de regras de rota e coleta única.

## Estrutura
```text
scenes/       Cena principal, jogador e mundo explorável
scripts/      Estado, mapa, jogador, rotas e mundo
data/         Dados da vila
tests/        Testes da mecânica e rotas
docs/         Decisões e roadmap
```

## Roadmap
- **Fase 1:** fundamentos jogáveis.
- **Fase 2:** exploração 2D, personagem, colisões e rotas.
- **Fase 3:** memória, credibilidade, evidências e mentiras intencionais.
- **Fase 4:** capítulos, progressão, salvamento, áudio e tutorial.
- **Fase 5:** otimização Android, testes em aparelhos e publicação.

**Limitação de posicionamento:** nesta fase, desenhar o tipo de elemento ativa o marco correspondente na cena; as coordenadas exatas do traço ainda não são convertidas em geometria mundial.\n\n**Validação pendente:** este incremento foi publicado no repositório, mas ainda precisa ser importado/executado no Godot 4 e testado em um dispositivo Android. Nenhum APK foi gerado nesta etapa.
