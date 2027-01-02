# World Generation — Deep Miner

**Baseline vigente:** 1.4.0, gerador v12. Os requisitos e as versões anteriores abaixo são históricos.

## Estado atual (v12)

| Elemento | Configuração |
|---|---|
| Mina | 120×158 tiles de 16×16 (150 blocos abaixo da superfície); superfície na linha 8; pedra na linha 30 ±2 |
| Céu | 32 linhas acima da superfície; montanhas nos cantos, até 6 blocos de altura |
| Cavernas comuns | 32; 110 veios de cobre, 60 de ferro e 130 de carvão (tentativas de geração) |
| Cavernas Cristalinas | 42×34, início linha 24; quartzo, 10 cristais de cada tipo |
| Complexo Abandonado | 42 colunas, início linha 30; sucata, 6 salas e 12 dinamites |
| Golden | início linha 67 (profundidade aproximadamente 60); 16 cavernas, 4 salões, 57 veios de ouro e 18 de ferro; até 2 cristais de cada tipo e 2 dinamites |
| Elevador | sala fixa 16×5 (x=52, y=81) e poço; aparece em todas as minas |
| Estruturas | acampamento: chance 50%, profundidade 20–55; cofre: 25%, profundidade 40–89, com chave próxima |
| Chunks | 16×16; margem de carga 1 e retenção 2 |

Quantidades de veios e chances são parâmetros do gerador, não garantias de rendimento de cada mina. As áreas intermediárias ficam em lados opostos e têm descoberta independente. A v12 vale para novas minas; o snapshot do save preserva o mundo anterior. Para alterações de algoritmo, incrementar VERSION e testar determinismo, distribuição, acesso e retomada.


## 1. Responsabilidade

O módulo `Generation` cria terreno, depósitos, cavernas, áreas e posicionamento inicial de estruturas a partir de seed, versão do gerador e parâmetros. Não controla o jogador nem executa mineração durante o jogo.

## 2. Invariantes

- Mesma seed, versão do gerador e parâmetros devem reproduzir o mesmo resultado.
- A geração deve respeitar limites e evitar áreas inacessíveis/softlocks.
- Recursos raros devem ter distribuição controlada.
- Conteúdo de áreas especiais deve ser configurável por dados.
- A versão do gerador deve ser incrementada quando uma mudança altera o resultado de uma mesma seed.

## 3. Histórico — geração documentada na 1.1.0

A documentação da release descreve:
- Mina-base de 60×68 blocos.
- Superfície na linha 8.
- Pedra por volta da linha 30 (±2 por coluna).
- 16 cavernas por passeio aleatório, fora das 5 primeiras linhas.
- 55 veios de cobre.
- Gerador v2 adiciona cerca de 30 veios de ferro de 2 a 4 blocos, sobre pedra a partir da linha 35, aplicados depois do cobre.

Esses parâmetros devem ser confirmados contra o código antes de serem tratados como descrição executável definitiva.

## 4. Histórico — requisitos da 1.2.0

### Cavernas Cristalinas
- Área com identidade visual e distribuição de cristais própria.
- Depósitos cristalinos configurados por `Resource`/dados.
- Drop múltiplo configurável por depósito.
- Recursos com peso unitário inferior aos minérios comuns de referência.
- Cristais consumíveis podem ser encontrados como drops ou recompensas, conforme decisão de conteúdo posterior.

### Segunda área independente
- Tema final ainda em aberto.
- Deve ter recursos, estruturas e recompensas próprias.
- Não pode exigir item ou desbloqueio exclusivo das Cavernas Cristalinas.
- Pode ser encontrada antes ou depois das Cavernas Cristalinas.

### Seleção/ordem das áreas
- Seed determina de forma reproduzível quais áreas aparecem e onde.
- A ordem de descoberta não pode impor ordem obrigatória de progressão.
- Testar cenários em que Área A aparece primeiro e Área B aparece primeiro.
- Não colocar a única fonte de um requisito essencial de uma área dentro da outra.

## 5. Histórico — limites da 1.2.0

A 1.2.0 não exige mundo infinito. O mapa será ampliado e carregado por chunks (decisão 011), e as duas regiões ficam na mesma mina, ligadas por passagens naturais.

## Gerador v3 (1.2.0-alpha.3)

120×68 tiles; 32 cavernas, 110 veios de cobre e até 60 de ferro, a mesma densidade da v2. Carregamento por chunks conforme a decisão 011.

## Gerador v4

Carvão: 130 veios em terra e pedra. Cavernas Cristalinas: área de 40×34 a partir da linha 24, do lado esquerdo ou direito conforme a seed, com salões e veios de quartzo.

## Gerador v7 (1.3.0-alpha.1)

Montanhas nos dois cantos: 14 a 19 blocos de largura, até 6 de altura e degraus de até 2 (o pulo alcança 3). Terra por fora, pedra por dentro e de 2 a 4 blocos de carvão no interior de cada uma. `surface_rows` dá a primeira linha de terreno por coluna. O sorteio é separado: o subsolo é o mesmo da v6.

## Gerador v8 (1.3.0-alpha.3)

A primeira camada de terreno, onde nasce a grama, é sempre terra: antes, veios de carvão e cobre podiam subir até ela. O resto do mapa de cada seed é o mesmo da v7.

## Gerador v9 (1.4.0-alpha.1)

A mina passa de 68 para 98 linhas. Golden vai da linha 67 até o fundo: rocha própria, 16 cavernas, 30 veios de ouro e no máximo 2 de cada cristal e 2 dinamites. A sala do elevador ocupa sempre o mesmo lugar (16×5, linha 81). `StructurePlanner` decide o acampamento, o cofre e a chave. Tudo usa sorteios próprios: fora das estruturas, a parte antiga de cada seed é a mesma da v8, salvo cristais que estavam no lugar de uma estrutura e são recolocados em outro ponto da caverna.

## Gerador v10 (1.4.0-alpha.2)

Golden passa a 50 veios de ouro (eram 30) e ganha 16 de ferro (`golden_iron_ore`). A forma das cavernas e tudo acima de Golden continuam iguais aos da v9.

## Gerador v11 (1.4.0-alpha.2)

As Cavernas Cristalinas e o Complexo passam de 40 para 42 colunas e encostam na parede do mundo. Isso muda o sorteio dentro deles, e o mapa de cada seed é outro nessas áreas.

## Gerador v12 (1.4.0-alpha.2)

Golden ganha quatro salões, um por quarto da largura: 19 a 27 blocos de largura e até 8 de altura, com pontas no teto e uma coluna. Eles nunca tocam a sala do elevador. Os veios sobem para 57 de ouro e 18 de ferro, para compensar a rocha aberta. Acima de Golden nada muda.

## Geração-alvo 1.5.0 (não implementada)

A versão do gerador será incrementada na alpha que alterar resultados. Profundidade máxima jogável 150 tiles (não confundir altura do array, índice de linha e profundidade relativa); largura 120 e tile 16×16 como referência de continuidade. A altura física deve ser derivada da convenção de superfície e validada contra as bordas.

| Região | Profundidade de design | Conteúdo |
|---|---|---|
| Regiões atuais | até ~60 | preservar jogabilidade/áreas e distribuição de baseline quando possível |
| Golden | ~60–90 | manter identidade e elevador existente |
| Volcanic Depths | 90–120 | tungstênio, obsidiana, lava e vapor |
| Forgotten Depths | 120–150 | pedra e cristal ancestral, desmoronamentos, escuridão |

Definir regra única de fronteira (por exemplo [90,120) e [120,150] no domínio de profundidade); testar limite inferior/superior, não sobrepor tile entre regiões. Fixar pontos da Golden/segundo elevador/Santuário I e assegurar alcance físico. Novas regiões podem ser introduzidas abaixo de Volcanic e antes de Forgotten em futuras releases; santuário permanece região final daquele conteúdo, não cresce por contador de Rebirth.

### Variação vulcânica
Cor gradativa laranja (90–100), vermelho-alaranjado (100–110), vermelho profundo (110–120), com transição não perfeitamente horizontal; mesma dureza e drop de pedra. Variação visual determinística e independente de distribuição. Mais lava/vapor em profundidade, área inicial segura para obter obsidiana e tungstênio; avisos, rotas/alternativas exploráveis, sem bloqueio obrigatório de equipamento antes de obter materiais.

### Estruturas opcionais e fixas
| Estrutura | Região | Conteúdo | Frequência candidata |
|---|---|---|---|
| Posto de mineração abandonado | Volcanic | recursos processados/variados, sem forja avançada funcional | 0–2 |
| Depósito vulcânico | Volcanic | concentração de tungstênio/obsidiana/ouro | 0–4 |
| Câmara ancestral | Forgotten | pedra/cristal/recompensa e conquista de descoberta | 0–2 |
| Gruta de cristais | Forgotten | concentração de cristais/luz visual | 0–3 |
| Elevador Forgotten | Forgotten | transporte/terminal | exatamente 1 |
| Santuário I | Forgotten | Rebirth | exatamente 1 |

Os máximos são referências, não garantia de contagem ou taxa. A decisão final permite ausência de cada tipo opcional; substitui a proposta anterior de mínimos garantidos. Distribuir horizontalmente sem sobrepor estruturas fixas ou ocupar zonas inviáveis. Evitar colocar fontes únicas de progressão em estruturas opcionais. Validar recursos suficientes para custo do santuário e uma rota viável de ferramentas/proteções em cada seed; reserva determinística/realocação dentro de limites se geração aleatória falhar. Considerar custos de infraestrutura opcionais sem reduzir a quantidade essencial a zero. Bússola aprimorada consulta estruturas presentes e elegíveis, nunca aponta para estrutura inexistente.

### Legado e testes
Separar sorteios de faixas, estruturas e minério para limitar regressão de seeds antigas; registrar versão, seed e parâmetros de geração ancestrais no snapshot. Abundância e raridade só afetam novas minas, com limites de espaço e invariantes; mesma entrada produz mesma mina. Aumentar capacidade da serialização independente do tamanho 120×98 antigo. Revisar limites de chunks, posição e câmera; verificar profundidade/fim da mina nos relatórios. Testes >=1.000 seeds e cenários extremos conforme [plano](RELEASE_1.5.0_PLAN.md). Não adotar valores de distribuição não testados como configuração vigente.

### Gerador v13 — base da expansão 1.5 (alpha.1)

A altura passa de 98 para 158 linhas, com profundidade jogável máxima 150. Golden termina na linha 97 (prof. 90); Volcanic ocupa linhas 98–127 (prof. 91–120) e Forgotten 128–157 (prof. 121–150). A extensão usa pedra provisória, sem novos minérios, estruturas ou perigos. Os sorteios e limites das regiões anteriores não mudam. Saves experimentais v5 são arquivados e ampliados sem regenerar os primeiros 90 blocos; o formato v6 registra as dimensões. O perfil da versão oficial continua separado.
