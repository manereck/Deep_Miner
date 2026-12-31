# Deep Miner 1.4.0 — registro de fechamento

**Data do aceite:** 2026-12-31.
**Estado:** fechamento aprovado pelo responsável; commit de fechamento e tag `v1.4.0` confirmados no GitHub; tag aponta para `5121abe7eb6fe71cb168769a168c8aa4589c792d`.
**Base:** 1.4.0-alpha.2 (main, commit b096b55c48359db8c342381e90c549e0e1d81416), mais o patch de estabilização fornecido anteriormente.
**Versão do projeto:** 1.4.0. **Gerador:** v12. **Save:** schema 5. **Engine:** Godot 4.8.

## Escopo entregue

- Apresentação da linha 1.3 (HUD, inventário, pixel art, áudio, câmera, montanhas, relatórios) aceita e consolidada; não retroagir uma tag 1.3.0 separada.
- Golden, forjas temporizadas, novas receitas/equipamentos, armazenamento central, elevador, acampamento, cofre, chave, bússola, descoberta e modo desenvolvedor.
- Save da mina ativa, processos de produção e proteção de saves futuros corrigida, com teste de regressão.
- Documentação operacional consolidada. Nenhum ajuste de economia, dano, quantidade de recursos, gerador ou schema foi introduzido no fechamento.

## Evidências de validação técnica

Execução local da revisão com versão 1.4.0 no Godot 4.8.stable.official.6b1d9928d, Linux, headless; diretórios de dados isolados e canônicos. Nenhum save real usado ou alterado.

| Verificação | Resultado |
|---|---|
| Importação | saída 0 |
| Inicialização da cena principal, 120 frames a 60 FPS fixos | saída 0 |
| Scripts unitários | 18/18 |
| Scripts de integração | 6/6 |
| Total | 24/24 |
| Geração procedural | teste de 1.000 seeds aprovado |

Testes e casos de corrupção da alpha anteriores documentados em [TEST_REPORT_1.4.0-alpha.2.md](../testing/TEST_REPORT_1.4.0-alpha.2.md). Os casos deliberadamente inválidos podem produzir log de descompressão, sem falha de asserção/saída do teste.

## Aceite manual do responsável

Autor informa que aplicou o pacote anterior, ainda sem commit; testou fechar e reabrir o jogo; aprovou a interface, gráficos, sons e balanceamento vigente. Não relatou situações frustrantes/repetitivas ou bugs lembrados. Autorizou o fechamento oficial em 31/12/2026.

Relatório da sessão (1.4.0-alpha.2):
- 27min34s; FPS médio 1.201, mínimo 826; zero mortes.
- 18 retornos na lista principal, 19 caminhos registrados; profundidade máxima registrada nos caminhos 90.
- 1.081 blocos minerados (contadores por bloco), 660 unidades nos seis recursos coletados.
- Picareta de cobre em 2min25s; ferro em 9min16s; aço em 22min19s; elevador em 27min35s (conforme arredondamento do relatório).
- 14 expedições com carga na lista principal; média de 88,4% da capacidade ocupada nas 14.
- Autor aprovou progressão, mochila, forjas, Golden, distribuição de recursos, equipamentos e estruturas. Sem alteração de balanceamento.

## Limites e pendências registradas

- A execução técnica original foi local. Na revisão de planejamento 1.5.0, o commit e a tag de fechamento foram confirmados; isso não constitui nova execução da suíte nem valida todos os arquivos na máquina do responsável.
- A confirmação de fechar/reabrir não especifica se havia forja ativa; migração de um save antigo real, todos os cenários manuais de 1–3 forjas, cofre e derrota, múltiplas resoluções/tela cheia e teste com jogador novato não foram confirmados nesta sessão. Há cobertura automatizada parcial desses sistemas; manter verificações complementares de manutenção.
- A divergência de 18 retornos versus 19 caminhos merece investigação futura; não foi demonstrado defeito de gameplay ou perda de progresso.
- FPS reportado é da sessão e não mede todos os computadores/seeds; zero mortes de um jogador experiente não prova dificuldade adequada a novatos.
- Antes da distribuição de build ao público, conferir licenciamento, exportação de recursos HTML do relatório e funcionamento na plataforma-alvo.
- Fase 5, sala de desafio e troca de mina paga seguem adiadas; não são bloqueadores acordados desta versão.

## Publicação

1. Commit do patch e documentação de estabilização.
2. Commit dos metadados e documentos de fechamento com `project.godot` configurado em 1.4.0.
3. Após revisão, tag anotada `v1.4.0` no commit de release e push para a branch e tag autorizadas.
4. Não criar tag retroativa da 1.3.0; seu conteúdo foi aceito nesta release.
5. A etapa seguinte foi aprovada: [planejamento 1.5.0](RELEASE_1.5.0_PLAN.md), sem implementação neste pacote. Os passos anteriores registram o procedimento de publicação da época.
