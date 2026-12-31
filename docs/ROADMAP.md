# Roadmap — Deep Miner

**Versão de fechamento:** 1.4.0, aprovada pelo responsável em 31/12/2026. Commit de fechamento `5121abe` e tag `v1.4.0` confirmados no GitHub. Próxima linha 1.5.0 em planejamento aprovado.

## Histórico

| Linha | Estado | Entregas |
|---|---|---|
| 1.0.0–1.0.2 | Concluída | MVP, estabilidade e save |
| 1.1.0 | Concluída | Ferro, picareta, botas, loja e economia |
| 1.2.0 | Concluída declarada/tag | Mochila, chunks, luz, cristais, complexo, dinamite, stats |
| 1.3.0-alpha.1–3 | Aceita e consolidada na 1.4.0 | HUD, inventário, pixel art, escala, áudio, montanhas, caminhos |
| 1.4.0 | Fechamento aprovado | Golden, produção, armazenamento, elevador, acampamento/cofre, save ativo, dev mode e estabilização |

A fase 5 da 1.4 (desmoronamentos gerais e terreno instável anunciado), sala de desafio e troca de mina paga foram adiadas (ADR 017). A linha 1.3 não recebe tag final retroativa neste fechamento.

## Fechamento da 1.4.0

- [x] Auditoria, correção de proteção de save futuro, teste de regressão e consolidação documental na cópia local.
- [x] Autor informou aplicação do pacote anterior; o commit de fechamento está presente no GitHub.
- [x] Aceite manual do responsável: jogabilidade, balanceamento, interface/gráficos/sons e fechamento/reabertura; nenhum bug lembrado.
- [x] Estatísticas da sessão de 27min34s analisadas.
- [x] Versão 1.4.0, changelog, documentação operacional e registro de release preparados.
- [x] Commit de fechamento e tag `v1.4.0` verificados no GitHub; tag aponta para `5121abe7eb6fe71cb168769a168c8aa4589c792d`.

As evidências técnicas e manuais, bem como verificações adicionais ainda não realizadas, estão em [RELEASE_1.4.0.md](releases/RELEASE_1.4.0.md). Publicação da tag confirmada; não equivale a certificação de todos os cenários.

## 1.5.0 — planejamento aprovado

| Marco | Escopo | Estado |
|---|---|---|
| Planejamento | ADR 018, especificação, parâmetros de referência | Aprovado |
| alpha.1 | Fundação do mapa/save, descarte, instrumentos, amuletos; identidade e consistência dos registros de expedição | Pendente |
| alpha.2 | Volcanic + Forgotten, recursos, equipamentos, riscos, estruturas, forjas, bússola e respectivas métricas | Pendente |
| alpha.3 | Elevadores/terminais, santuário, Rebirth, Essências, árvore e histórico de ciclos | Pendente |
| alpha.4 | Consolidação do relatório HTML offline, gráficos, mapas de calor e caminhos, importação/exportação e comparação completa de ciclos/jogadores; último marco funcional | Pendente |
| beta.1, beta.2, beta.3… | Validação da atualização completa, testes técnicos/manuais, correções e balanceamento; repetir conforme necessário, sem quantidade fixa ou conteúdo novo planejado | Pendente |
| 1.5.0 | Fechamento após aceite e tag | Pendente |

Detalhes e critérios: [RELEASE_1.5.0_PLAN.md](releases/RELEASE_1.5.0_PLAN.md), [ADR 018](decisions/018-release-1.5.0-content.md). A experiência de longo prazo está definida: Rebirth voluntário e ilimitado com legado; não há duração-alvo fixa. A 1.4.0 continua a versão jogável até as alphas. Antes de fechar alpha.3, definir a política anti-esgotamento de recursos obrigatórios (morte, descarte e gastos); nenhuma solução nova autorizada nesta limpeza documental. Histórico de planos encerrados em [HISTORY.md](HISTORY.md).

## Além da 1.5.0

Candidatos não comprometidos: camadas entre Volcanic e Forgotten, Santuário II e posteriores, armazenamento remoto, mochila 800, novos equipamentos/recursos, narrativa, itens posicionáveis e combate. Nenhum é escopo da 1.5.0.
