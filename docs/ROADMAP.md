# Roadmap — Deep Miner

**Linha publicada no repositório:** 1.4.0-alpha.2 em teste. **Última release concluída declarada:** 1.2.0. A revisão de estabilização local não altera a numeração nem fecha releases por conta própria.

## Histórico

| Linha | Estado | Entregas |
|---|---|---|
| 1.0.0–1.0.2 | Concluída | MVP, estabilidade e save |
| 1.1.0 | Concluída | Ferro, picareta, botas, loja e economia |
| 1.2.0 | Concluída declarada/tag | Mochila, chunks, luz, cristais, complexo, dinamite, stats; sessão final do autor e FPS ainda sem evidência registrada |
| 1.3.0-alpha.1–3 | Implementada, aceite pendente | HUD, inventário, pixel art, escala, áudio, montanhas, caminhos e ajustes de apresentação |
| 1.4.0-alpha.1–2 | Implementada parcialmente, em teste | Golden, produção, armazenamento, elevador, acampamento/cofre, save ativo e dev mode |

Planejamentos e auditorias históricos permanecem nos planos 1.1–1.4, changelog e ADRs. A fase 5 da 1.4 (desmoronamentos gerais e terreno instável anunciado) foi explicitamente adiada, assim como sala de desafio e troca de mina paga (ADR 017). Não bloquear o fechamento da 1.4 pela ausência de conteúdo adiado nem incluí-lo nesta revisão.

## Etapa atual — estabilizar antes de expandir

### P0 — integridade e regressão

- [ ] Aplicar e revisar o patch candidato da proteção de saves futuros (inclui regressão).
- [ ] Reexecutar a suíte completa na branch/build que será publicada e registrar resultado.
- [ ] Validar migração de uma cópia de save real 1.2/1.3, continuar mina da 1.4 e testar guardar/reabrir durante uma forja.
- [ ] Validar que dev mode não afeta arquivo normal; saques não reaparecem; materiais não duplicam; depósito, morte e elevador preservam regras.
- [ ] Corrigir qualquer crash, corrupção, softlock ou perda indevida reproduzível. Não usar save principal para testes.

### P1 — jogabilidade e balanceamento

- [ ] Executar sessão normal com save novo (sem N, F4 ou poderes): primeira picareta → mochila → ferro → Golden → conserto do elevador.
- [ ] Exercitar descoberta independente de regiões, capacidade cheia, cristais, dinamite, morte com/sem amuleto, acampamento, cofre e chave.
- [ ] Testar 1, 2 e 3 forjas; iniciar/cancelar/adicionar carvão, pausar e reabrir; confirmar tempo de produção e avisos do rádio.
- [ ] Registrar relatórios de runs comparáveis. Aprovar mudanças de custos/tempo/dano somente após evidência; nenhuma mudança de balanceamento automática.
- [ ] Testar retorno antes/depois de elevador, renderização/áudio/HUD em resolução alvo, F11, contraste e FPS em jogo normal.
- [ ] Uma pessoa sem instrução externa consegue começar, minerar, retornar e fabricar primeira melhoria.

### P2 — documentação e publicação

- [ ] Revisar documentos consolidados (GDD, Game Design, Architecture, World Generation, Progression, README, Roadmap, Changelog) e registrar mudanças futuras.
- [ ] Checklist de aceite do autor: estabilidade, desempenho, migração, arte, som e balanceamento.
- [ ] Se aprovado, escolher com o responsável a versão/tag final; atualizar project.godot, README, changelog e relatório. Não retroagir tags nem declarar 1.3 ou 1.4 final sem decisão.
- [ ] Confirmar licenciamento e arquivos exportáveis (inclusive HTML do relatório) antes de distribuição.

## Critério de concluído

Build e suíte aprovadas na mesma revisão, save validado, sem bloqueador crítico, aprovação humana e changelog fiel. As evidências da cópia local estão no relatório de estabilização; não representam automaticamente a branch remota.

## Depois da estabilização (não iniciar agora)

Definir experiência de longo prazo, motivo de troca de mina, metas de exploração após Golden e o que diferencia expedições. Perigos ambientais anunciados são a prioridade de discussão posterior; não há versão, conteúdo nem valores novos aprovados. Inimigos e combate não são requisito.
