# Progression — Deep Miner

**Estado:** regras atuais da baseline 1.1.0 e expansão planejada 1.2.0 claramente separadas.

## 1. Princípios

A progressão combina recursos carregados durante a expedição com recursos protegidos na base. A expedição cria risco; o retorno converte coleta em progresso permanente.

## 2. Estado atual documentado (1.1.0)

- Itens documentados: cobre e ferro, além de equipamentos/melhorias.
- Picareta básica e picareta de cobre.
- Botas reforçadas reduzem dano de queda em 25%, conforme decisão 005.
- Valores de referência (não há venda): cobre 5; ferro 12.
- Derrota perde metade de cada item carregado, arredondada para cima, conforme decisão 005.
- Melhorias permanentes e recursos protegidos permanecem separados dos recursos carregados.

Consultar `decisions/005-release-1.1.0-content.md` para os valores de conteúdo da release.

## 3. Mudanças planejadas para 1.2.0

### Mochila
- A mochila substitui a coleta sem limite.
- Capacidade medida por peso total.
- Cada item define peso por unidade.
- Coleta que excederia a capacidade é bloqueada integralmente.
- Recursos são transferidos automaticamente para o armazenamento protegido ao retornar à base.
- Melhorias da mochila podem aumentar a capacidade; números e custos serão balanceados.

### Iluminação
- O jogador começa com alcance de visão reduzido.
- Melhorias de lampião compradas/desbloqueadas na base aumentam o alcance.
- Iluminação não substitui detecção de recursos.

### Cristais e buffs
- Recursos cristalinos têm peso unitário menor que minérios comuns de referência.
- Depósitos cristalinos podem conceder múltiplas unidades.
- Cristal de Foco: velocidade de mineração temporária.
- Cristal de Impulso: velocidade de movimento e impulso/altura de pulo temporários.
- Luvas: permitem levar um cristal, com peso normal; sem elas, ou sem espaço, o efeito é imediato.
- Duração, potência, raridade e acúmulo ainda precisam de balanceamento.

### Áreas independentes
- Cavernas Cristalinas e uma segunda área de tema ainda em definição.
- Nenhuma deve ser requisito de desbloqueio da outra.

## 4. Regras que exigem teste

- O depósito automático não pode duplicar recursos.
- A mochila cheia não pode perder drops silenciosamente.
- A morte/resgate deve aplicar a regra de perda somente ao que estiver carregado.
- Buffs devem expirar corretamente e não quebrar requisitos de ferramenta, física ou colisões.
- Peso e valor dos cristais precisam ser balanceados para não tornar outras rotas irrelevantes.

## 5. Valores ainda não aprovados

Capacidade inicial, níveis de mochila, pesos individuais, duração e intensidade dos buffs, custos de upgrades e valores de venda da nova área são parâmetros de balanceamento. Não tratá-los como decisões finais.

## 6. Persistência atual (1.1.0)

`SaveService`, `user://save.json`, schema 4 (desde a 1.2.0-alpha.1): itens da base, níveis das melhorias e recorde de profundidade, com validação, backup e migração. A expedição ativa (mapa, posição, carga) não é salva.

## 7. Mochila (1.2.0-alpha.2, valores provisórios)

Cobre pesa 4 e ferro 7. Capacidade 100, ampliável para 150, 225 e 325 por 20, 40 e 80 de cobre da base. Valores nos `.tres` de itens e melhorias.

## 8. Carvão e quartzo (1.2.0-alpha.5, provisório)

Lampião nível 2: 20 cobre e 10 carvão. Nível 3: 12 ferro e 20 carvão. O quartzo das Cavernas Cristalinas ainda não tem uso definido.

## 9. Ajuste 1.2.0-alpha.10 (provisório)

Picareta: 15 de cobre, depois 18 de ferro. Mochila: 20 de cobre, depois 12 e 24 de ferro. Ferro solta 1 ou 2 por bloco. Substitui os custos de mochila citados acima.

## 10. Blocos ricos (1.3.0-alpha.3, provisório)

Carvão, cobre, ferro e sucata: 8% dos blocos soltam 3. A média por bloco sobe de 1,5 para 1,62 (+8%).

## 11. Lingotes e ouro (1.4.0-alpha.1, provisório)

Custo por nível, em lingotes: picareta 8 de cobre, 9 de ferro e 10 aços; mochila 10 de cobre, 6 e 12 de ferro e 12 de ouro; botas 6 de ferro e 4 de ouro; lampião 10 de cobre com 10 carvões e 6 de ferro com 20 carvões; luvas 20 quartzos e 4 lingotes de ouro; amuleto 30 e 60 quartzos e 6 lingotes de ouro; bússola 2 de ouro. Substitui os custos das seções 7 a 9. O save passou ao schema 5 e guarda também a mina atual. Tempos da forja e demais regras: decisão 017.
