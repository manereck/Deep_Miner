# Índice de decisões (ADRs)

ADRs preservam contexto, motivação e decisões na data em que foram tomadas. Os estados abaixo guiam **consulta atual**; não alteram a decisão histórica. Em caso de dúvida sobre comportamento implementado, consultar as fontes operacionais descritas no [README](../../README.md#documentos). O [plano 1.5.0](../releases/RELEASE_1.5.0_PLAN.md) e ADR 018 descrevem o escopo aprovado. Consulte o [fechamento da alpha.1](../releases/RELEASE_1.5.0-alpha.1.md) para as entregas realizadas. Não inferir pendências novas de decisões históricas.

| Decisão | Estado de consulta | Observação |
|---|---|---|
| [001-gameplay-baseline.md](001-gameplay-baseline.md) | Fundação de design; contexto vigente, detalhes evoluíram | GDD define visão atual; não usar pendências originais como trabalho ativo. |
| [002-technology-pending.md](002-technology-pending.md) | Vigente | Godot 4.8 e GDScript tipado; o nome do arquivo é histórico, decisão não está pendente. |
| [003-mvp-gaps-and-scale.md](003-mvp-gaps-and-scale.md) | Histórica / parcialmente substituída | Escala/apresentação evoluíram pela ADR 016, mochila pela 006. |
| [004-expedition-rules.md](004-expedition-rules.md) | Substituída em regras de jogo | Consultar 005, 006, 012 e 017; R removido e save mudou. |
| [005-release-1.1.0-content.md](005-release-1.1.0-content.md) | Histórica | Receitas e perda mudaram; Progression é autoridade de valores. |
| [006-expedition-backpack.md](006-expedition-backpack.md) | Base de contrato, evoluída | Peso e atomicidade vigentes; 018 planeja descarte manual. |
| [007-visibility-and-lantern.md](007-visibility-and-lantern.md) | Base de contrato, evoluída | Shader substituiu iluminação nativa (016); valores atuais em Progression. |
| [008-crystal-caverns-and-buffs.md](008-crystal-caverns-and-buffs.md) | Histórica / evoluída | Capacidade/buffs/save atualizados pelas decisões posteriores. |
| [009-independent-expedition-areas.md](009-independent-expedition-areas.md) | Base de contrato | Áreas intermediárias independentes; geração atual em World Generation. |
| [010-crystal-carry-weight-upgrades.md](010-crystal-carry-weight-upgrades.md) | Referência histórica | Sem upgrades de peso de cristais; Progression define estado atual. |
| [011-world-chunks.md](011-world-chunks.md) | Base técnica, evoluída | Separação de estado/carregamento; dimensão e métricas históricas. |
| [012-death-penalty-and-playtest.md](012-death-penalty-and-playtest.md) | Histórica / substituída em parte | 017 e Progression para perda/elevador; 018 planeja novos amuletos. |
| [013-release-1.3.0-direction.md](013-release-1.3.0-direction.md) | Histórica (renumerada 1.4) | 014 e 017 consolidam a entrega. |
| [014-release-order.md](014-release-order.md) | Histórica | Roadmap atual define 1.5. |
| [015-presentation-style.md](015-presentation-style.md) | Direção de arte de referência | 016 e Game Design detalham apresentação implementada. |
| [016-presentation-implementation.md](016-presentation-implementation.md) | Histórica, aceita na 1.4 | Consultar fechamento e Game Design para implementação vigente. |
| [017-release-1.4.0-content.md](017-release-1.4.0-content.md) | Registro de conteúdo da baseline 1.4 | Consultar docs operacionais e fechamento; 018 não é código implementado. |
| [018-release-1.5.0-content.md](018-release-1.5.0-content.md) | Vigente para planejamento 1.5 | Plano ativo; não confundir alvo com implementação. |

Documentos e planos encerrados: [histórico documental](../HISTORY.md).
