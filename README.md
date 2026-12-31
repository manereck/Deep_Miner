# Deep Miner

**Versão executável 1.4.0 — planejamento aprovado da 1.5.0**

Deep Miner é um jogo 2D de plataforma e mineração com progressão roguelike. O jogador explora um mundo subterrâneo, minera blocos manualmente, coleta recursos, descobre regiões e estruturas e investe o que conquista em melhorias persistentes entre expedições. A 1.5.0 acrescentará um legado permanente entre Rebirths.

## Estado do projeto

- **Versão:** 1.4.0 — fechamento aprovado em 31/12/2026; commit de fechamento `5121abe` e tag `v1.4.0` confirmados no GitHub.
- **Apresentação 1.3.x:** aceita pelo responsável e consolidada na 1.4.0, sem retroagir tag.
- **Conteúdo:** Golden, forjas, elevador, estruturas, save da mina, descoberta e modo desenvolvedor.
- **Próxima atualização:** [1.5.0 — plano aprovado](docs/releases/RELEASE_1.5.0_PLAN.md), ainda não implementada. Volcanic Depths e Forgotten Depths, profundidade 150, Rebirth e árvore ancestral; quatro alphas (a quarta consolida as estatísticas e o relatório HTML offline), seguidas de betas de validação, correções e balanceamento conforme necessário.
- **Tecnologia:** Godot 4.8 + GDScript tipado.
- **Direção visual:** pixel art; câmera lateral (side view).
- **Mundo:** exploração subterrânea vertical, com regiões e áreas especiais.

A linha 1.2.0 introduziu, em alphas, mochila por peso, armazenamento automático, chunks, iluminação, Cavernas Cristalinas, Complexo Abandonado, cristais e dinamite. A 1.3.0 cuida de HUD, arte e som; a 1.4.0 leva até Golden, com produção na base e estruturas raras.

> O conteúdo jogável e os controles abaixo descrevem a 1.4.0. O plano da 1.5.0 não altera a versão executável.

## Como rodar

1. No Godot 4.8, **Importar** → selecione `project.godot`.
2. Aperte **F5**. Controles: A/D ou setas; Espaço/W/↑ pulam; S/↓ + pulo desce da plataforma; o mouse aponta o bloco; segure o botão esquerdo para minerar; entrar na base deposita e cura; E abre o inventário (na base, também a loja e a forja) e usa baús, cofre e elevador; B usa a bússola; na base, N gera outra mina; F3 mostra o desempenho; F4 abre o modo desenvolvedor, para testes, que usa uma cópia do save; L reduz o escurecimento; F usa o cristal guardado; F11 alterna a tela cheia; Esc mostra a ajuda, os volumes e pausa.

A arte e os sons são gerados por `tools/generate_art.py` e `tools/generate_audio.py` (ver [CREDITS.md](docs/CREDITS.md)). Só é preciso rodá-los para mudar algo.

Testes (no terminal, na pasta do projeto, depois de importar com Godot 4.8; usar ambiente/save de teste separado):

```
godot --headless --script res://tests/unit/test_player_movement.gd
godot --headless --script res://tests/unit/test_world_grid.gd
godot --headless --script res://tests/unit/test_block_targeting.gd
godot --headless --script res://tests/unit/test_world_generator.gd
godot --headless --script res://tests/unit/test_progress.gd
godot --headless --script res://tests/unit/test_mining_rules.gd
godot --headless --script res://tests/unit/test_save_service.gd
godot --headless --script res://tests/unit/test_backpack.gd
godot --headless --script res://tests/unit/test_chunks.gd
godot --headless --script res://tests/unit/test_visibility.gd
godot --headless --script res://tests/unit/test_crystals.gd
godot --headless --script res://tests/unit/test_explosives.gd
godot --headless --script res://tests/unit/test_stats.gd
godot --headless --script res://tests/unit/test_path_log.gd
godot --headless --script res://tests/unit/test_presentation.gd
godot --headless --script res://tests/unit/test_forge.gd
godot --headless --script res://tests/unit/test_structures.gd
godot --headless --script res://tests/unit/test_mine_save.gd
godot --headless --fixed-fps 60 --script res://tests/integration/test_mine_smoke.gd
godot --headless --fixed-fps 60 --script res://tests/integration/test_resume.gd
godot --headless --fixed-fps 60 --script res://tests/integration/test_dev_mode.gd
godot --headless --fixed-fps 60 --script res://tests/integration/test_room_smoke.gd
godot --headless --fixed-fps 60 --script res://tests/integration/test_camp_fall.gd
godot --headless --fixed-fps 60 --script res://tests/integration/test_discovery.gd
```

## Documentos

A versão executável é 1.4.0; o plano 1.5.0 é aprovado, não implementado. Consulte somente as seções vigentes para comportamento atual e as seções-alvo para a próxima atualização.

| Documento | Fonte de referência |
|---|---|
| [GDD](docs/GDD.md) | Visão, pilares, experiência e limites de escopo |
| [Game Design](docs/GAME_DESIGN.md) | Regras operacionais e fluxo de gameplay |
| [Architecture](docs/ARCHITECTURE.md) | Stack, contratos técnicos, módulos, save e integração |
| [World Generation](docs/WORLD_GENERATION.md) | Regiões, distribuição, geração, estruturas e invariantes |
| [Progression](docs/PROGRESSION.md) | Economia, equipamento, receitas, atributos e valores de balanceamento |
| [Roadmap](docs/ROADMAP.md) | Estado de execução e sequência de versões |
| [Changelog](docs/CHANGELOG.md) | Alterações realmente entregues e planejamento identificado como tal |
| [Credits](docs/CREDITS.md) | Origem de arte, som e fontes |
| [Plano 1.5.0](docs/releases/RELEASE_1.5.0_PLAN.md) | Escopo aprovado, Rebirth, fases e critérios de aceite |
| [Fechamento 1.4.0](docs/releases/RELEASE_1.4.0.md) | Último aceite, evidências e limitações |
| [Testes 1.4.0-alpha.2](docs/testing/TEST_REPORT_1.4.0-alpha.2.md) | Relatório de estabilização, evidência histórica |
| [Índice de ADRs](docs/decisions/README.md) | Decisões vigentes, históricas e substituídas |
| [Histórico documental](docs/HISTORY.md) | Planos, auditorias e relatórios antigos preservados por commit |

Não seguir instruções de planos encerrados ou ADRs substituídas. Em caso de divergência, separar versão executável de escopo-alvo e consultar a fonte temática correspondente; registrar alterações aprovadas, sem adotar regras históricas por engano. O changelog é registro, não catálogo de configuração.

## Princípios de desenvolvimento

1. Separar regras de jogo, apresentação, dados e geração procedural.
2. Preferir sistemas configuráveis por dados em vez de regras duplicadas.
3. Usar GDScript tipado e `Resource`s tipados para definições de conteúdo.
4. Manter lógica de domínio testável sem depender de cenas ou nós.
5. Preservar saves existentes por migrações explícitas e versionadas; quando houver reset incompatível aprovado, avisar e preservar backup (caso da 1.5.0).
6. Não tratar propostas de balanceamento como valores finais sem testes e aprovação.
7. Registrar decisões importantes em ADRs e mudanças no changelog.
8. Não declarar uma versão concluída antes de validar build, testes, migração de save e changelog.

## Convenção de versão

- `1.0.0`: baseline/MVP integrado, conforme declaração do responsável.
- `1.0.1`: estabilização.
- `1.1.0`: ferro, ferramentas, botas, loja e estabilização do save, conforme documentação da release.
- `1.2.0`: mochila, chunks, iluminação, regiões e cristais.
- `1.3.0-alpha.1–3`: apresentação (HUD, arte e som); aceita como parte da 1.4.0, sem tag final específica presumida.
- `1.4.0`: conteúdo e estabilização; fechamento aprovado.
- `1.5.0`: planejamento aprovado; alphas.1–4, beta.1, beta.2, beta.3… conforme necessário para validação, correções e balanceamento; lançamento após aceite. Exceção explícita de compatibilidade de progressão: novo save, backup do anterior.
- Incrementar MINOR para funcionalidades compatíveis; PATCH para correções; MAJOR para mudanças incompatíveis relevantes.
