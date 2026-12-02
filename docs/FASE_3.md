# Fase 3 — Narrativa sistêmica

## Sistemas implementados
- [x] Credibilidade individual de 0 a 100 para cada morador.
- [x] Peso dos testemunhos calculado pela credibilidade atual.
- [x] Evidência física acrescenta corroboração ao tipo de lugar relacionado.
- [x] Uma afirmação refutada deixa de contribuir para o saldo de crença.
- [x] Pedra de amarração prova que a ponte existiu e refuta a negativa de Tomé.
- [x] Livro do embarcadouro prova que Tomé participou dos reparos.
- [x] Mentira deliberada é registrada separadamente de uma lembrança incorreta.
- [x] Confronto narrativo com Tomé desbloqueado pelo livro.
- [x] Fragmento de memória confirma a trilha da avó de Lia e reforça sua credibilidade.
- [x] Evidências aparecem como pontos de investigação no mundo 2D.
- [x] Salvamento JSON local em user://cartografo_save.json.
- [x] Persistência do mapa, testemunhos, reputação, provas, confrontos e caderno.
- [x] Testes para credibilidade, refutação, mentira, confronto e ciclo salvar/carregar.

## Regra de crença ponderada
Cada depoimento contribui com credibilidade / 100. Evidências corroboradoras acrescentam 0,42 ao saldo da categoria. Uma afirmação provada falsa é excluída do cálculo. Um lugar ainda exige ao menos um testemunho favorável e saldo positivo para existir.

- Saldo positivo inferior a 1,25: estrutura instável.
- Saldo igual ou superior a 1,25: estrutura estável.
- Saldo nulo ou negativo: estrutura ausente.

## Primeira mentira sistêmica
Tomé afirma que a ponte nunca existiu. A pedra de amarração prova o contrário e remove o peso dessa negativa. O livro do embarcadouro demonstra que ele participou dos reparos, registrando a mentira como deliberada. Ao confrontá-lo, o jogador descobre que Tomé escondeu a ponte por medo do que retornou naquela noite.

## Persistência
O jogo grava automaticamente alterações relevantes em JSON local. O arquivo é versionado e reconstruído com validação básica; o mapa é restaurado e seus elementos são recalculados com as evidências e depoimentos salvos.

## Limitações
O catálogo de evidências e seus efeitos é determinístico e local. Ainda não há diálogo ramificado complexo, sistema adaptativo de confiança por escolhas, múltiplos finais ou sincronização entre dispositivos. A validação no Android físico permanece pendente.
