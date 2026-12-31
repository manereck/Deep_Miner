# Decisão 013 — Direção e escopo da release 1.4.0

**Estado:** aprovada; release renumerada de 1.3.0 para 1.4.0 pela decisão 014  
**Data:** 2026-12-30  
**Relacionado:** [RELEASE_1.4.0_PLAN.md (histórico)](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/RELEASE_1.4.0_PLAN.md)

## Contexto

A próxima expansão deve ampliar exploração e sobrevivência, aprofundar a interação com a base e preparar a organização de um catálogo maior de itens. O jogo não deve migrar para uma experiência centrada em combate.

## Decisões

1. A região **Golden** será a região mais profunda disponível na 1.4.0; a profundidade máxima da mina será expandida para acomodá-la.
2. Ouro terá função principal de fabricação. A venda não é sua finalidade central.
3. A base terá armazenamento centralizado.
4. A produção será feita em forjas temporizadas, com combustível opcional conforme a receita.
5. O jogador começa com uma forja e pode desbloquear mais duas por melhorias, até o limite de três. Cada forja executa um processo por vez.
6. As forjas consomem e entregam materiais por meio do armazenamento central.
7. Perigos ambientais terão avisos prévios legíveis, permitindo reação do jogador.
8. Estruturas serão muito raras; algumas terão distribuição exclusiva por região.
9. Recompensas de estruturas serão mistas, com componente principal garantido e extras variáveis.
10. Cristais de buff e dinamites podem aparecer em Golden, mas em frequência muito inferior às suas fontes regulares.
11. O planejamento de produção e evolução da base será uma única fase.

## Consequências

- A geração procedural precisa ser expandida e versionada sem invalidar silenciosamente regiões e saves existentes.
- O save precisa registrar desbloqueios e processos temporizados sem duplicar entradas ou saídas.
- O catálogo atual deve ser estendido, não substituído por um sistema paralelo.
- A UI deve separar HUD essencial de inventário completo e telas de produção.
- Inimigos convencionais, chefes e combate completo permanecem fora do escopo da 1.4.0.
- Valores numéricos de profundidade, receitas, tempos, combustível, raridade e dano continuam pendentes de balanceamento.

## Fonte de detalhamento

[RELEASE_1.4.0_PLAN.md (histórico)](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/RELEASE_1.4.0_PLAN.md) contém fases, contratos técnicos, critérios de aceite, testes e parâmetros ainda não aprovados.
