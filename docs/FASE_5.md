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

## Correção de orientação e proporção (0.5.1)
Após o primeiro teste instalado no emulador, foi identificado que a configuração Android estava em retrato e a resolução-base era 1280 × 800. O APK foi corrigido para iniciar diretamente em paisagem:
- Resolução-base 1280 × 720 (16:9).
- Orientação Android fixa em paisagem.
- Stretch em `canvas_items` com aspecto `expand`, preservando proporções e aproveitando telas mais largas sem barras laterais.
- Layout responsivo em duas colunas na orientação horizontal.
- Código de versão Android incrementado para permitir atualizar a instalação existente.

## Arquivos locais
- Progresso: `user://cartografo_save.json`.
- Preferências: `user://cartografo_settings.cfg`.

As configurações de acessibilidade não alteram o arquivo de progresso e continuam disponíveis ao iniciar novamente no mesmo dispositivo.

## Validação e limites
- [x] Godot 4.3: importação e análise do projeto.
- [x] Inicialização headless da cena principal.
- [x] Testes completos de crenças, evidências, capítulos e persistência.
- [x] Testes de preferências da Fase 5.
- [x] Teste automatizado de orientação paisagem, viewport 16:9 e atualização de versão Android.
- [x] APK 0.5.1 exportado, instalado e aberto no emulador Android.
- [x] Captura real do emulador confirmada em 3120 × 1440, com a interface ocupando o quadro horizontal.

Ainda é necessário testar navegação, áreas seguras, vibração e desempenho em aparelhos Android físicos.

Esta fase não inclui arte final, animações ilustradas, trilha/efeitos sonoros, assinatura de produção nem publicação. Esses itens permanecem no checklist da próxima etapa de produção.
