# Fase 2 — Exploração conectada

## Objetivo
Transformar a prévia do vilarejo em uma área 2D percorrível. O jogador precisa sentir que as estruturas desenhadas e sustentadas pelos moradores alteram o espaço físico, não apenas uma ilustração.

## Entregas
- [x] Personagem top-down baseado em CharacterBody2D.
- [x] Colisão de personagem, limites do mundo e obstáculos das casas.
- [x] Câmera 2D acompanhando o personagem.
- [x] Movimento com WASD e setas.
- [x] Controles direcionais por toque na interface.
- [x] Rio bloqueado por colisão física.
- [x] Ponte abre somente quando a crença da ponte está positiva.
- [x] Portão do bosque abre somente quando a crença do bosque está positiva.
- [x] Estrada, ponte, vila, rio e bosque representados na cena explorável.
- [x] Fragmento de memória interativo e coletável uma vez por sessão.
- [x] Retorno à margem segura se a realidade apagar uma passagem atrás do jogador.
- [x] Testes headless para regras de rota e coleta única.
- [ ] Validar a cena no editor Godot.
- [ ] Testar toque, desempenho e escala em Android físico.
- [ ] Gerar APK de desenvolvimento.

## Regras da exploração
1. O jogador começa na margem oeste, próximo à vila.
2. O rio é uma barreira física. A abertura só é liberada pela crença atual da ponte.
3. O portão da mata é outra barreira física. Só abre quando o bosque existe.
4. O fragmento de memória fica no interior do bosque e exige interação próxima.
5. Se um rumor deixa de ter saldo positivo, a respectiva passagem fecha. Para evitar um bloqueio irrecuperável, o personagem retorna à margem segura quando estava além da passagem.

## Arquitetura
- `player.gd`: CharacterBody2D, colisão, teclado e direções por toque.
- `exploration_world.gd`: mundo, colliders dinâmicos, câmera (no player), renderização e interações.
- `route_rules.gd`: regras compartilhadas de acesso ao rio e à mata.
- `game_state.gd`: estado da memória descoberta, sem servidor ou IA.

## Limitações conhecidas
O mundo usa formas 2D desenhadas por código como arte provisória. O tipo de elemento desenhado ativa um marco fixo na cena; as coordenadas exatas do traço no mapa ainda não são projetadas sobre a geometria mundial. A exploração está em uma única área/cena; não há transições entre múltiplas cenas, animações de sprites, áudio ou salvamento persistente nesta fase.
