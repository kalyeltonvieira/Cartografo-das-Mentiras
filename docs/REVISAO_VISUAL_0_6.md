# Revisão visual 0.6.0 — Direção de arte e HUD

## Objetivo
Transformar a apresentação do protótipo em uma aventura narrativa em paisagem, legível em tela cheia e com uma identidade visual consistente, preservando as mecânicas, evidências, capítulos, colisões e dados salvos.

## Interface
- [x] HUD escura em verde profundo, com identidade editorial e acento dourado.
- [x] Área principal ampla e painel lateral independente.
- [x] Painel lateral organizado em abas Vozes, Jornada e Mundo.
- [x] Exploração definida como tela inicial do jogo.
- [x] Carta redesenhada em papel cartográfico, com linhas discretas, curvas de nível e ferramentas com maior área de toque.
- [x] Remoção das faixas cinzas padrão do tema nos painéis de carta.
- [x] Estado inicial dos diálogos deixa de contradizer moradores marcados como ouvidos.
- [x] Controles direcionais e ação Investigar sobrepostos ao cenário, sem ocupar uma faixa separada abaixo dele.

## Mundo e personagem
- [x] Vila com casas, telhados, janelas, poço, cercas, caminhos e detalhes de terreno.
- [x] Rio azul-esverdeado com margens, ondas e reflexos.
- [x] Ponte de madeira com tábuas e corrimãos quando materializada.
- [x] Bosque representado por silhuetas de lembrança antes de ser materializado; copas em camadas depois que a crença abre a passagem.
- [x] Pedras, flores, manchas de vegetação e curvas de relevo para reduzir a aparência de grade vazia.
- [x] Personagem redesenhado com roupa de viajante, mochila, lenço, sombra e movimento de caminhada.
- [x] Miniatura do mundo atualizada para refletir estrada, ponte e bosque.
- [x] Ícone próprio em SVG, integrado ao projeto Android.

## Compatibilidade e validação
- Versão Android: **0.6.0**, versionCode **3**.
- Viewport base: **1280 × 720 (16:9)**.
- Orientação inicial: paisagem.
- Expansão: `canvas_items` + `expand`.
- APK de depuração exportado e instalado no emulador Android.
- Captura do emulador confirmada em **3120 × 1440**.
- Importação/parse, boot da cena, crenças/evidências/capítulos, configurações e teste de orientação passaram localmente.

## O que ainda é provisório
O cenário e o personagem ainda usam desenho procedural do Godot, não ilustrações finais ou animação quadro a quadro. Ainda faltam arte final, animações de personagem e ambiente, efeitos sonoros, trilha original, ícone definitivo e validação em aparelhos físicos de diferentes tamanhos/desempenhos. A exportação atual é de depuração, não uma versão de produção assinada.
