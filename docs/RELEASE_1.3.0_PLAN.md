# Release 1.3.0 — Apresentação: HUD, arte e som

**Estado:** plano histórico da apresentação implementada nas alphas.1–3 (decisão 016 e changelog); apresentação aceita pelo autor em 31/12/2026 e consolidada na 1.4.0. Testes históricos em `TEST_REPORT_1.3.0.md`; não presumir uma tag final 1.3 separada.
**Baseline:** 1.2.0

## 1. Objetivo
Tornar o jogo legível e agradável para quem nunca o jogou. O estilo mistura mistério e cor: escuridão profunda com minérios, cristais e luzes vivos. Não há mecânicas novas; as únicas adições de cenário são a grama e as montanhas.

## 2. Escopo
### HUD e inventário
- HUD fixa só com vida, peso/capacidade e ferramenta. Cristal guardado, efeitos e avisos aparecem quando existem.
- A tecla **E** abre a tela de inventário em qualquer lugar e **pausa o jogo**. Mostra categorias, nome, ícone, quantidade, peso e saldo da base.
- Dentro da base, a mesma tela tem a aba da loja. Fora dela, não é possível comprar.
- Loja organizada por categorias, mostrando nível atual, efeito do próximo e custo.
- Telas de ajuda, morte, estatísticas e confirmação no mesmo estilo.

### Arte em pixel art (produzida pelo assistente)
- Minerador: parado, andando, pulando, caindo e minerando.
- Blocos em 16×16, com rachaduras de dano; dinamite acesa e explosão.
- Base, céu e fundos da mina, das Cavernas Cristalinas e do Complexo.
- Ícones de itens e melhorias.

### Iluminação em pixels
- A luz e a borda da escuridão passam a ser desenhadas em quadradinhos menores que o bloco, com poucos degraus de intensidade.
- Proposta inicial: célula de luz de 4×4 pixels de arte (16 por bloco) e 4 ou 5 degraus, a ajustar vendo o resultado.
- Muda só a aparência: o que o jogador percebe e pode minerar continua calculado por bloco, e nada oculto pode ser revelado.

### Superfície
- **Grama** nos blocos da primeira linha de terreno. É visual: o bloco continua se comportando como terra e a grama some com ele.
- **Montanhas** nos dois cantos do mapa, que podem ser cavadas. Ver seção 2.1.

### Som
Sons criados no projeto ou de bibliotecas gratuitas (preferência por licença CC0).

- Passos, pulo, queda, picareta, bloco quebrando, coleta, recusa, compra, cristal, pavio, explosão e morte.
- Ambiente por região (opcional).
- Volume de efeitos e de ambiente, salvo entre sessões.

### Céu
O céu precisa ser alto o bastante para o jogador nunca ver o limite de cima, mesmo no topo de uma montanha, pulando, com o visor e em qualquer resolução aprovada.

- Proposta técnica: estender o céu para cima da linha 0 (limite da câmera, paredes laterais e névoa), sem mover a superfície nem mudar as profundidades da geração.
- Margem inicial: 24 linhas de céu acima da superfície (hoje são 8), a conferir com a altura final das montanhas.

### 2.1 Montanhas
Mudam a geração (nova versão do gerador; seeds antigas passam a gerar mapas diferentes).

Regras:
- Sempre é possível subir e descer: degraus de no máximo 3 blocos, que é o alcance do pulo.
- Não podem atrapalhar a base nem bloquear a descida.
- Hoje tudo acima da superfície é tratado como céu e fica sempre visível. O interior das montanhas precisa de regra própria.

Aprovado:

- Altura de até 6 blocos.
- Interior oculto, como o subsolo; o contorno externo aparece contra o céu.
- Terra e pedra, com um pouco de carvão. Quantidade a definir em teste, sem virar fonte fácil ao lado da base.

## 3. Fora do escopo
Forjas, Golden, estruturas, perigos ambientais, elevador, itens novos e mudanças de balanceamento. Correções de bugs continuam permitidas.

## 4. Regras técnicas
- Arte e som apenas observam o domínio (sinais e estado); não alteram regras.
- Texturas e ícones referenciados pelos `Resource`s existentes (`BlockDefinition`, `ItemDefinition`).
- Preferências (volume, escurecimento) em arquivo próprio, sem mudar o save de progresso.
- Origem e licença de todo arquivo de arte e som registradas em documento de créditos.
- A névoa e a mira continuam sem revelar o que não está visível.

## 5. Etapas
1. Definições fechadas (seção 7).
2. Câmera para várias resoluções.
3. HUD, inventário e loja.
4. Grama e montanhas (gerador e testes).
5. Arte dos blocos e do minerador; base, fundos e ícones.
6. Iluminação em pixels.
7. Sons e opções de volume.
8. Validação, desempenho e release.

## 6. Critérios de aceite e testes
- Textos legíveis, sem sobreposição e pixels uniformes em 1280×720, 1366×768, 1440×810, 1920×1080 e 2560×1440, em janela e tela cheia, e em uma tela 21:9.
- Cada bloco é reconhecível sem depender só da cor, inclusive com o lampião no nível inicial.
- Pixels uniformes, sem tremor, com a câmera parada e em movimento, com e sem o visor.
- Montanhas: altura máxima de 6, interior oculto e só terra, pedra e carvão.
- Montanhas: em muitas seeds, há caminho de subida e descida e a base fica livre.
- O limite do céu nunca aparece, testado no ponto mais alto, com visor, em 21:9 e na maior área visível.
- A luz em pixels não revela blocos ocultos e é medida no FPS.
- Grama some ao minerar o bloco.
- Cada evento listado tem um som; o volume zero silencia e é lembrado.
- Testes automatizados atuais aprovados e save anterior carregado sem perda.
- FPS comparado com a 1.2.0 no computador do autor.
- Uma pessoa que nunca jogou consegue minerar, voltar e comprar sem explicação.
- Aparência e som são validados pelo autor; o assistente não consegue ouvir os sons.

## 7. Definições

Aprovadas: estilo misterioso e colorido; arte pelo assistente; sons do projeto ou gratuitos; inventário no E com pausa; várias resoluções.

### Pendentes
**Câmera (aprovada).** Em vez do zoom fixo de 1,5×, o jogo escolhe pelo tamanho da janela quantos pixels da tela cada pixel de arte ocupa, sempre um número inteiro:

| Janela | Escala | Área visível |
|---|---|---|
| 1280×720 | 4× | 320×180 |
| 1366×768 | 4× | 341×192 |
| 1440×810 | 4× | 360×202 |
| 1920×1080 | 6× | 320×180 |
| 2560×1440 | 8× | 320×180 |

- Regra: altura da janela dividida por 180, arredondada para baixo. O visor usa 225 no lugar de 180.
- Telas largas veem mais para os lados.
- O carregamento de chunks passa a usar a área visível real; com o visor em 1440p ela ultrapassa os 480 pixels atuais.
- A HUD escala separadamente da câmera.

**Montanhas (aprovadas):** ver seção 2.1.
