# Histórico documental — Deep Miner

Este índice preserva o acesso à documentação retirada da árvore ativa durante a limpeza equilibrada, aprovada pelo responsável após o merge do plano 1.5.0. Os links apontam para o commit imutável [a52a8eae](https://github.com/manereck/Deep_Miner/commit/a52a8eae0aaef6f3b96719da4d721ebf95437030), que continha todos os arquivos abaixo antes da reorganização. **Não são instruções atuais de implementação.** Nenhuma tag ou commit histórico foi reescrito. Não é necessário restaurar esses arquivos para trabalhar na 1.5.0.

| Arquivo preservado no Git | Contexto |
|---|---|
| [RELEASE_1.1.0_PLAN.md](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/RELEASE_1.1.0_PLAN.md) | Plano histórico de ferro, ferramentas e estabilização (1.1.0). |
| [RELEASE_1.2.0_PLAN.md](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/RELEASE_1.2.0_PLAN.md) | Plano histórico de mochila, iluminação, biomas e consumíveis (1.2.0). |
| [RELEASE_1.3.0_PLAN.md](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/RELEASE_1.3.0_PLAN.md) | Plano histórico de apresentação, arte, áudio e HUD (1.3.0). |
| [RELEASE_1.4.0_PLAN.md](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/RELEASE_1.4.0_PLAN.md) | Plano original da expansão Golden; partes adiadas no fechamento 1.4.0. |
| [PRE_EXPANSION_AUDIT.md](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/PRE_EXPANSION_AUDIT.md) | Auditoria anterior à expansão, com contexto da 1.0.0. |
| [PRE_RELEASE_AUDIT_1.2.0.md](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/PRE_RELEASE_AUDIT_1.2.0.md) | Auditoria pré-produção da 1.2.0; checklists históricos. |
| [TEST_REPORT_1.0.1.md](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/TEST_REPORT_1.0.1.md) | Evidências de estabilização da 1.0.1. |
| [TEST_REPORT_1.1.0.md](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/TEST_REPORT_1.1.0.md) | Evidências de teste da 1.1.0. |
| [TEST_REPORT_1.2.0.md](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/TEST_REPORT_1.2.0.md) | Evidências de teste da 1.2.0. |
| [TEST_REPORT_1.3.0.md](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/TEST_REPORT_1.3.0.md) | Evidências históricas da apresentação 1.3.0-alpha.1. |
| [PHASE_8_PROPOSAL.md](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/PHASE_8_PROPOSAL.md) | Proposta redundante, substituída pela ADR 005; mantida apenas no Git. |
| [1.3.0.png](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/images/1.3.0.png) | Captura histórica da 1.3.0; retirada da árvore ativa a pedido do responsável. |

## Referências atuais

- [Plano 1.5.0](releases/RELEASE_1.5.0_PLAN.md), [último fechamento](releases/RELEASE_1.4.0.md) e [evidências de teste mais recentes](testing/TEST_REPORT_1.4.0-alpha.2.md).
- [Changelog](CHANGELOG.md): histórico de alterações entregues; seções planejadas são rotuladas.
- [Decisões](decisions/README.md): contexto, estado e substituições.
- [Mapa documental](../README.md#documentos): fontes de verdade por assunto.

## Procedimento a cada release

1. Durante planejamento, registrar escopo/critério no plano ativo e decisões em ADRs; distinguir alvo de implementação.
2. Em cada alpha, manter documentação operacional fiel ao que foi efetivamente entregue, registrar mudanças e evidências de teste.
3. No fechamento, consolidar regras vigentes e relatório de aceite antes da tag. Manter o último fechamento e relatório facilmente acessíveis.
4. Com aprovação do responsável, registrar planos e evidências antigos em links para um commit verificado, atualizar referências e retirar duplicatas da árvore ativa. Não apagar histórico do Git.
