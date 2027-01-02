# GDD — Deep Miner

**Versão jogável** — [1.5.0-alpha.1](releases/RELEASE_1.5.0-alpha.1.md).
**Estado:** baseline de visão e escopo inicial aprovado (histórico do MVP); regras vigentes da alpha.1 estão em `GAME_DESIGN.md`, `PROGRESSION.md` e `WORLD_GENERATION.md`. O escopo do MVP abaixo é histórico, não uma lista de limitações atuais.

## 1. Visão geral

Deep Miner é um jogo 2D de plataforma, mineração e exploração com estrutura roguelike. O jogador começa na superfície e realiza expedições cada vez mais profundas. Durante cada expedição, escava o terreno, coleta minérios, encontra cavernas, enfrenta perigos e decide quando continuar ou retornar.

Os recursos protegidos e as melhorias do ciclo permitem fortalecer o minerador entre as expedições. Na 1.4.0, essas melhorias persistem entre minas comuns; na 1.5.0, elas serão reiniciadas pelo Rebirth, ao contrário do legado ancestral. O objetivo central é alcançar profundidades maiores e descobrir o que existe nas regiões subterrâneas. A expansão aprovada da 1.5.0 adiciona um objetivo de longo prazo: alcançar o santuário, reiniciar o ciclo voluntariamente e construir um legado ancestral que torna novas minas diferentes e mais recompensadoras. Ainda não implementado.

## 2. Fantasia do jogador

O jogador deve sentir que é um minerador explorando um subsolo desconhecido: abrir o próprio caminho, avaliar riscos, escolher o que carregar, descobrir passagens e decidir se vale a pena continuar descendo.

## 3. Pilares de design

1. **Exploração vertical:** a progressão principal acontece em profundidade.
2. **Mineração manual:** o jogador escolhe blocos e executa a ação de quebrá-los.
3. **Descoberta:** cavernas, recursos, estruturas e eventos dão variedade às expedições.
4. **Risco e recompensa:** continuar explorando pode render mais, mas aumenta o risco de perder recursos.
5. **Progressão entre expedições:** melhorias do ciclo tornam futuras expedições mais capazes.
6. **Legado ancestral (alvo 1.5.0):** progressão persistente entre Rebirths, especialização por ordem de aquisição e expansão futura por novas regiões, sem exigir combate.

## 4. Gênero e apresentação

- Gênero: plataforma 2D com mineração e elementos roguelike.
- Câmera: lateral.
- Arte: pixel art estilizada, com silhuetas claras e leitura visual simples.
- Mundo: vertical e explorável, com regiões subterrâneas distintas.
- Jogador: um minerador com ferramentas e equipamentos evolutivos.
- Tecnologia: Godot 4.8 com GDScript tipado (decisão aprovada; ver `decisions/002-technology-pending.md`).

## 5. Estrutura da experiência

1. Preparar o equipamento na superfície.
2. Iniciar uma expedição.
3. Descer, explorar e escavar.
4. Coletar recursos e administrar espaço/capacidade.
5. Encontrar pontos de retorno, lojas ou cavernas opcionais.
6. Escolher entre continuar descendo ou retornar.
7. Encerrar a expedição por retorno ou derrota.
8. Converter parte dos ganhos em melhorias do ciclo.
9. Iniciar uma nova expedição.

Na 1.5.0 está aprovado um segundo laço acima das expedições: explorar até Forgotten Depths → pagar Santuário I e receber Essências → escolher melhorias permanentes → reiniciar mina e progresso de ciclo → explorar novamente com legado. O jogador pode continuar o ciclo atual antes de decidir reiniciar.

## 6. Escopo do primeiro MVP

O primeiro MVP deve provar o ciclo principal, não representar o jogo completo.

### Incluído
- Um personagem jogável.
- Movimentação lateral, pulo e queda.
- Mineração manual de blocos adjacentes.
- Terreno composto inicialmente por terra e pedra.
- Um minério coletável: cobre.
- Inventário básico.
- Mundo vertical procedural simples e reproduzível por seed.
- Uma estrutura especial de retorno ou serviço.
- Uma forma de encerrar a expedição e voltar à base.
- Uma melhoria permanente.
- Registro da profundidade máxima.

### Fora do MVP
- Chefes e grandes confrontos.
- Vários biomas completos.
- Muitas classes de ferramentas.
- Árvore de habilidades extensa.
- História elaborada e diálogos complexos.
- Multiplayer.
- Sistemas avançados de crafting.
- Grande variedade de inimigos e eventos.

## 7. Direção de experiência

O jogo deve ser fácil de compreender, mas oferecer decisões relevantes. O jogador deve entender por que uma ferramenta melhor ajuda, por que uma região é perigosa e o que pode perder ao continuar.

A dificuldade deve crescer por profundidade e por combinação de obstáculos, não apenas por aumentar a resistência dos blocos.

## 8. Fonte da verdade e documentos complementares

Este arquivo é a **fonte da verdade para visão, pilares, experiência e escopo histórico do MVP**. Expansões aprovadas posteriormente são registradas nas ADRs e no plano ativo; mudanças entregues no changelog. Não duplicar especificações operacionais detalhadas. Ver o [índice documental](../README.md#documentos) e o [histórico](HISTORY.md).

- `GAME_DESIGN.md`: contratos e regras operacionais de gameplay. Deve permanecer compatível com os pilares e o escopo deste GDD; em caso de divergência sobre visão/pilares, prevalece este GDD; para escopo de releases posteriores consultar ADRs e roadmap.
- `ARCHITECTURE.md`: decisões técnicas, módulos, dados, fluxo de sistemas e persistência.
- `WORLD_GENERATION.md`: regras de geração do mundo.
- `PROGRESSION.md`: economia, morte e melhorias.
- `ROADMAP.md`: fases e critérios de entrega.

O escopo-alvo e suas fases estão no [plano 1.5.0](releases/RELEASE_1.5.0_PLAN.md) e na [ADR 018](decisions/018-release-1.5.0-content.md); nenhum desses objetivos deve ser apresentado como implementado antes de sua alpha.

Questões de balanceamento ainda abertas devem ser registradas no documento de sistema correspondente, sem alterar silenciosamente os pilares aprovados.
