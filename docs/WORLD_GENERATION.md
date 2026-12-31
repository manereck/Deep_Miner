# World Generation — Deep Miner

**Estado:** documentação da geração atual da 1.1.0 e requisitos planejados para a 1.2.0.

## 1. Responsabilidade

O módulo `Generation` cria terreno, depósitos, cavernas, áreas e posicionamento inicial de estruturas a partir de seed, versão do gerador e parâmetros. Não controla o jogador nem executa mineração durante o jogo.

## 2. Invariantes

- Mesma seed, versão do gerador e parâmetros devem reproduzir o mesmo resultado.
- A geração deve respeitar limites e evitar áreas inacessíveis/softlocks.
- Recursos raros devem ter distribuição controlada.
- Conteúdo de áreas especiais deve ser configurável por dados.
- A versão do gerador deve ser incrementada quando uma mudança altera o resultado de uma mesma seed.

## 3. Geração documentada na 1.1.0

A documentação da release descreve:
- Mina-base de 60×68 blocos.
- Superfície na linha 8.
- Pedra por volta da linha 30 (±2 por coluna).
- 16 cavernas por passeio aleatório, fora das 5 primeiras linhas.
- 55 veios de cobre.
- Gerador v2 adiciona cerca de 30 veios de ferro de 2 a 4 blocos, sobre pedra a partir da linha 35, aplicados depois do cobre.

Esses parâmetros devem ser confirmados contra o código antes de serem tratados como descrição executável definitiva.

## 4. Requisitos da 1.2.0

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

## 5. Não prometer ainda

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
