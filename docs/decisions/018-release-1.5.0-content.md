# Decisão 018 — Expansão e progressão ancestral (1.5.0)

**Data:** 2026-12-31  
**Estado** — Planejamento aprovado. [Alpha.1 encerrada](../releases/RELEASE_1.5.0-alpha.1.md). As demais etapas seguem planejadas.
**Substitui:** apenas para a 1.5.0, decisões de escopo de longo prazo deixadas abertas pela ADR 017. Não altera a baseline executável 1.4.0 ou o histórico.

## Contexto
A 1.4.0 foi aceita pelo responsável, que realizou o commit de fechamento e tag `v1.4.0` (confirmados no GitHub). A progressão até Golden foi considerada satisfatória. O objetivo agora é expandir verticalmente e oferecer motivo para continuar jogando após chegar ao fundo, sem descaracterizar a mineração manual.

## Decisões
1. Foco misto, escopo grande, exploração e desafio ambiental, sem combate novo. Profundidade 150, Volcanic Depths (90–120) e Forgotten Depths (120–150). Volcanic apresenta gradiente laranja/vermelho, mesma resistência, lava/vapor crescentes; Forgotten apresenta escuridão/desmoronamentos. Santuário I e segundo elevador fixos; quatro estruturas raras podem faltar.
2. Tungstênio e obsidiana; pedra e cristal ancestral (sem fragmento); liga aço+tungstênio. Duas picaretas, Aço Tungstênio opcional. Botas/traje térmicos fortemente necessários nas profundezas, amuleto de obsidiana, mochila 600, iluminação ancestral opcional. Amuletos 15/30/45/60% de retenção, máximo combinado 80%.
3. Melhoria global das três forjas, comprável com uma estação, preservando receitas convencionais. Terminal remoto por elevador, sem depósito remoto. Uma melhoria da bússola detecta todas as novas estruturas. Medidores em sequência profundidade/horizontal/região, descarte por quantidade imediato sem confirmação nem item no chão.
4. Rebirth voluntário e ilimitado no Santuário I, pago somente do depósito: 15 cobre, 16 aço, 12 ouro (lingotes), 30 obsidianas, 10 cristais ancestrais. Sem escalonamento por ciclo. 5 Essências base + até 12 por conquistas; heranças contam, recompensa única por marco/ciclo.
5. Reset completo do ciclo, legado preservado. Árvore com cinco ramos, compras durante o Rebirth, saldo acumulável e escolhas definitivas. Base consulta adquiridos após primeiro Rebirth; santuário revela nós gradualmente. Heranças exigem histórico de compra. Mina não aumenta a cada Rebirth; em futuras versões, regiões podem ser inseridas antes da Forgotten e níveis do santuário avançam no conteúdo.
6. Revisão da alpha.1 aprovada pelo responsável. Iniciar campanha nova sem aviso e sem importar a 1.4.0. Remover o save principal e a cópia ativa da 1.4.0 depois de gravar a 1.5. Preservar a proteção de versões futuras e os backups normais da 1.5.
7. Revisão aprovada em 31/12/2026: quatro alphas (fundação, expansão, Rebirth, consolidação do relatório de estatísticas). A coleta acompanha as alphas.1–3; alpha.4 fecha o escopo funcional. Betas numeradas (beta.1, beta.2, beta.3…) conforme necessidade de testes, correções e balanceamento, sem conteúdo novo planejado. Custos e valores iniciais servem a testes; sem meta fixa de duração do ciclo.
8. Estatísticas são parte do escopo da 1.5.0: preservar dados cumulativos e por ciclo, histórico do Rebirth e dos gastos de Essências, marcos, métricas de recursos, perigos, estruturas, produção e transporte; evoluir o HTML offline com filtros, gráficos e comparação completa entre jogadores. Corrigir inconsistências dos registros atuais; preservar a linha 1.4 apenas como histórico separado. Stats não autorizam progressão/recompensas e não enviam dados a servidores.

## Consequências
- Definição de permanente passa a distinguir upgrades de ciclo (persistem entre expedições) de legado (persiste entre Rebirths).
- Evoluir contratos de save e geração, economia e UI de forma explícita. Não fingir que as regras 1.5 já existem na 1.4.
- Não expandir escopo com combate, construção posicionável, armazenamento remoto, mochila 800, detector separado ou Santuário II nesta release.
- Plano e critérios em [RELEASE_1.5.0_PLAN.md](../releases/RELEASE_1.5.0_PLAN.md); valores iniciais em [PROGRESSION.md](../PROGRESSION.md), geração em [WORLD_GENERATION.md](../WORLD_GENERATION.md).
