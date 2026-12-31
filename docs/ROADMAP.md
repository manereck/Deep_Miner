# Roadmap — Deep Miner

**Baseline:** 1.1.0 concluída conforme declaração do responsável.
**Concluída:** 1.2.0.
**Linha em teste:** 1.4.0 (`1.4.0-alpha.2`) — Golden, forja, elevador e estruturas, sobre a 1.3.0 (HUD, arte e som).

## Concluído

- **1.0.0 — MVP:** ciclo inicial de mineração e expedição.
- **1.0.1 — Estabilização:** correções e ajustes de base.
- **1.1.0 — Primeira expansão:** ferro, ferramentas, botas e ajustes de economia/save conforme changelog e plano da release.

## 1.2.0 — Expansão de exploração e expedição

### Fase 12 — Consolidação documental e auditoria
- Sincronizar documentação com o estado entregue da 1.1.0.
- Confirmar build, testes e save real.
- Fechar decisões de design pendentes.
- Critério: nenhum documento apresenta proposta antiga como estado atual sem identificação.

### Fase 12B — Fundação técnica e correção de save
- Corrigir migração de save 1.1.0 preservando cobre, ferro, botas, picareta e recorde.
- Generalizar itens/economia/melhorias e resolver contrato de drops.
- Estado: implementada; falta a validação manual.

### Fase 13 — Mochila e armazenamento
- Mochila por peso.
- Coleta atômica bloqueada quando exceder capacidade.
- Descarregamento automático na base.
- Migração de save e UI de carga.
- Critério: testes de capacidade, retorno, morte e migração aprovados. O golpe final é bloqueado sem destruir o bloco quando o drop não cabe; o drop fica preservado para a próxima tentativa.
- Estado: implementada; falta a validação manual.

### Fase 13B — Mundo ampliado e chunks
- Separar geração, estado, carregamento e visibilidade (decisão 011).
- Critério: estado preservado ao recarregar e desempenho medido.
- Estado: implementada; falta medir quadros por segundo no computador do autor.

### Fase 14 — Visibilidade e lampião
- Visão inicial limitada.
- Lampião com luzes/oclusores 2D Godot, integrados ao carregamento de chunks.
- Visão/percepção separada da luz física; regiões fora do alcance ficam ocultas.
- Oclusão e apresentação legível.
- Critério: mapa não fica todo visível e melhorias alteram o alcance de forma verificável.
- Estado: implementada; falta a validação visual e de desempenho.

### Fase 15 — Cavernas Cristalinas
- Recursos leves.
- Drops múltiplos.
- Cristal de Foco e Cristal de Impulso.
- Upgrade de luvas para transporte/ativação manual de um cristal; sem upgrades de peso.
- Critério: peso, coleta, armazenamento, morte e buffs validados em conjunto.
- Estado: implementada (região, minério, consumíveis e luvas); falta a validação manual.

### Fase 16 — Complexo Abandonado
- Região artificial/industrial conectada fisicamente às Cavernas Cristalinas no mesmo mundo.
- Criar recursos, estruturas e recompensas próprias; mecânicas específicas permanecem a definir.
- Garantir descoberta independente e preservar estado dos chunks.
- Critério: qualquer área pode aparecer primeiro sem softlock.
- Estado: implementada; falta a validação manual.

### Fase 17 — Integração e release
- Balanceamento.
- Testes de regressão e sessões manuais.
- Atualização do changelog e documentação.
- Critério: build e todos os testes aprovados; saves migrados; riscos documentados.


## Fechamento da 1.2.0
- [ ] Sessão final e desempenho confirmados pelo autor.
- [x] Relatório de testes da 1.2.0 e documentos atualizados.
- [x] Versão `1.2.0` no projeto e tag `v1.2.0`.

## 1.3.0 — Apresentação: HUD, arte e som
**Estado:** implementada em `1.3.0-alpha.1`; falta a validação do autor. Ver `RELEASE_1.3.0_PLAN.md`.
- [x] Definir estilo, origem da arte e dos sons e inventário.
- [x] Aprovar a câmera.
- [x] Aprovar os detalhes das montanhas.
- [x] Céu maior, sem limite visível.
- [x] Câmera para várias resoluções.
- [x] HUD, inventário e loja por categorias.
- [x] Grama e montanhas mineráveis.
- [x] Pixel art do minerador, blocos, base, fundos e ícones.
- [x] Iluminação em pixels.
- [x] Sons e controle de volume.
- [ ] Teste com quem nunca jogou, desempenho e release.

## 1.4.0 — Golden, produção e sobrevivência

**Estado:** fases 1 a 4 e 6 implementadas em `1.4.0-alpha.1`, em teste (decisão 017). A fase 5 ficou de fora. Falta o balanceamento com jogadores. Ver `RELEASE_1.4.0_PLAN.md`.

### Fase 1 — Fundação de itens
- Expandir e validar o `ItemCatalog` existente, com IDs estáveis e categorias.
- Definir ouro, lingotes, aço e itens necessários às receitas.
- Validar compatibilidade com saves existentes.

### Fase 2 — Base e produção
- Armazenamento central como fonte única para as estações.
- Uma forja inicial e até duas adicionais desbloqueadas por melhorias.
- Processos temporizados, combustível opcional e estado persistente.
- Cada forja executa uma receita por vez; sem fila automática.

### Fase 3 — Expansão vertical e Golden
- Expandir a profundidade máxima e posicionar Golden como região mais profunda.
- Introduzir ouro e baixa frequência de cristais de buff/dinamites.
- Preservar determinismo, chunks e acessibilidade.

### Fase 4 — Estruturas e recompensas
- Estruturas muito raras, com elegibilidade regional.
- Recompensa principal garantida e extras variáveis.
- Persistência do saque e validação de acessibilidade.

### Fase 5 — Perigos ambientais
- Desmoronamentos e terreno instável com telegraph visual/sonoro.
- Armadilhas adicionais somente se os sistemas prioritários estiverem estáveis.

### Fase 6 — Interface e integração
- Telas de depósito e forja sobre o inventário da 1.3.0.
- Evitar exibir permanentemente todos os recursos no HUD.

### Fase 7 — Balanceamento, auditoria e release
- Testes de regressão, saves, geração, produção, perigos e desempenho.
- Build validada e changelog restrito ao que foi entregue.

## Possíveis expansões futuras (não comprometidas)

- Elevadores e pontos de retorno (adiados explicitamente para atualização futura).
- Inimigos e perigos ambientais.
- Crafting mais profundo.
- Eventos subterrâneos.
- Mais biomas e estruturas.
- Sistema de missões/objetivos.

Itens desta seção não fazem parte do escopo obrigatório da 1.2.0 sem aprovação posterior.

## Pendências herdadas da 1.1.0
- [ ] Testar expedições curtas, médias e longas.
- [ ] Medir tempo até a primeira melhoria e profundidade alcançada.
