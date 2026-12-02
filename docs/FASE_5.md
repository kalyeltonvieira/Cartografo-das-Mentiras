# Fase 5 — Preparação mobile e acessibilidade

## Entregas implementadas
- [x] Menu de pausa dimensionado para toque, com opção de continuar a jornada.
- [x] Botão Voltar do Android abre/fecha o menu de pausa.
- [x] Tamanho do texto configurável em 100%, 115% e 130%.
- [x] Contraste reforçado para textos, botões e linhas do mapa.
- [x] Vibração tátil opcional em ações selecionadas, limitada a dispositivos Android.
- [x] Modo de economia de bateria com limite de 30 FPS; padrão limitado a 60 FPS.
- [x] Alvos de toque ampliados nos controles direcionais e ferramentas.
- [x] Margens laterais adaptadas em telas estreitas.
- [x] Preferências persistidas em arquivo separado do progresso.
- [x] Salvamento periódico da posição do jogador durante a exploração.
- [x] Teste automatizado de persistência e validação das preferências.

## Arquivos locais
- Progresso: `user://cartografo_save.json`.
- Preferências: `user://cartografo_settings.cfg`.

As configurações de acessibilidade não alteram o arquivo de progresso e continuam disponíveis ao iniciar novamente no mesmo dispositivo.

## Validação e limites
A automação testa a lógica do jogo e a leitura/gravação das preferências. Ainda é necessário testar navegação, áreas seguras, vibração e desempenho em aparelhos Android reais.

Esta fase não inclui arte final, animações ilustradas, trilha/efeitos sonoros, assinatura de APK/AAB nem publicação. Esses itens permanecem no checklist da próxima etapa de produção.
