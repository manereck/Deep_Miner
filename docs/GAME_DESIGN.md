# Game Design — Deep Miner

**Baseline operacional:** 1.4.0 — aceite do responsável; valores vigentes da release.
**Hierarquia:** o [GDD](GDD.md) define visão e pilares. Este arquivo descreve o jogo atual; ADRs e changelog preservam a evolução. Valores refletem a configuração vigente, aceita na sessão do responsável; seguem sujeitos a ajustes futuros mediante evidência.

## 1. Ciclo e experiência

Preparar na base → explorar e minerar → administrar carga, vida e caminhos → retornar/depositar ou sofrer derrota → produzir materiais e melhorar equipamentos → explorar novamente.

Exploração, mineração manual, descoberta e risco/recompensa continuam centrais. Não há combate/inimigos implementados. Perigos gerais de teto e terreno instável foram adiados; o acampamento já perde peças quando o piso de suporte é retirado.

## 2. Movimentação e mineração

- Deslocamento livre em plataforma 2D; A/D ou setas, Espaço/W/↑ para pular, S/↓ + pulo para atravessar plataformas. Soltar cedo encurta o salto.
- Mouse aponta, botão esquerdo segurado minera. Alcance de dois tiles (32 px) do centro à borda do bloco; não atravessa outro bloco. Mira só é apresentada sobre blocos visíveis.
- Dano persistente durante a sessão por instância. A picareta inicial causa 4/s; níveis e requisitos estão em [PROGRESSION.md](PROGRESSION.md).
- Definições de bloco guardam ID, vida máxima, requisito, drops e apresentação. Estado mutável é separado; o drop é determinado pela seed e célula.
- Golpe final recusado quando o drop inteiro não cabe; preserva o bloco e o drop. Consumíveis cristalinos são exceção: quando não podem ser guardados, ativam na hora.
- Dinamite acende com golpe e explode após pavio; efeito depende da dureza do terreno. Minérios, sucata e cristais são poupados de quebra direta pela explosão. Capacete reduz o dano ao jogador.

## 3. Expedição e base

- Mochila medida por peso, sem descarte automático. Inventário protegido da base é distinto da carga.
- Entrar na base deposita recursos automaticamente e cura. A derrota por queda tem precedência sobre a cura. E não executa depósito.
- E abre inventário (pausa a mina); na base acessa a loja e produção. Diante de uma forja ou estrutura, E interage diretamente.
- Loja e receitas aparecem conforme o jogador descobre seus materiais. Descobertas não se perdem ao morrer; saves antigos deduzem descobertas.
- Forja consome do depósito central e devolve cada unidade pronta; até três processos independentes. Continua com o jogo aberto, inclusive menus e expedições; não progride offline.
- N na base gera outra mina. A tecla continua provisória para testes; não foi definido um ciclo definitivo de troca de mina. R (resgate) foi removida.
- Derrota retorna à base da mesma mina; perde carga conforme o amuleto, perde cristais portáteis e buffs. Equipamentos e recursos protegidos permanecem.

## 4. Mundo e descoberta

Uma mina contínua, gerada por seed: superfície, terra/pedra, Cavernas Cristalinas, Complexo Abandonado e Golden. As duas áreas intermediárias são acessíveis independentemente e trocam de lado conforme seed. Ver [WORLD_GENERATION.md](WORLD_GENERATION.md).

- Lampião limita percepção, explorado fica mapeado e escurecido; nunca visto fica oculto. Shader pixelado é apresentação, não fonte das regras.
- Cristais de Mineração e de Impulso geram buffs temporários. Sem luvas ativam imediatamente; com luvas podem ser guardados e usados com F. O estoque da base é separado.
- Acampamento: fogueira cura e ilumina; baú oferece recursos. Remover o chão de suporte destrói a peça correspondente e o conteúdo não retirado do baú.
- Cofre: chave próxima, parede e piso indestrutíveis, recompensa persistente. Chave carregada retorna ao local se o jogador morrer.
- Elevador: existe em toda mina; precisa ser interagido no fundo para aparecer como melhoria na loja. Após conserto permanente, funciona nos dois sentidos em outras minas.
- Bússola consumível aponta para a estrutura com saque mais próxima durante 60 s; B usa a bússola. Se não houver alvo, não é gasta.

## 5. Apresentação e controles auxiliares

HUD fixa com vida, peso e ferramenta; avisos, buffs e indicadores contextuais quando necessários. Inventário completo no E. F3 mostra desempenho; F4 abre modo desenvolvedor isolado; L reduz escurecimento; F11 alterna tela cheia; Esc pausa, ajuda, volumes e relatório local de estatísticas e caminhos.

Pixel art de 16×16, escala inteira de câmera e UI separadas. Estilo misterioso e colorido. Arte, som e interface foram aceitos pelo responsável para esta release; validação externa permanece pendente.

## 6. Persistência e invariantes

A mina, posição, vida, carga, cristais, buffs, mapa explorado, estruturas, depósito, descobertas, melhorias e forjas são persistidos (schema 5). Rachaduras parciais e pavios acesos não são retomados: dinamite volta apagada. Ver [ARCHITECTURE.md](ARCHITECTURE.md).

- UI apresenta e envia intenções; não concede recursos.
- Mineração valida alcance, ferramenta, resistência e capacidade; recompensa única.
- Geração e visibilidade são separadas do estado real do mundo.
- Depósito, produção, saque e derrota não podem duplicar nem apagar recursos indevidamente.
- Não alterar regras, custos ou pilares sem ADR/aprovação. Regra vigente e números: [PROGRESSION.md](PROGRESSION.md), ADR 017 e changelog.

## 7. Aceite e manutenção

O responsável aprovou o balanceamento e a apresentação atuais e confirmou fechamento/reabertura do jogo. Evidências, limitações da sessão e testes complementares estão em [RELEASE_1.4.0.md](RELEASE_1.4.0.md). Mudanças futuras requerem planejamento e validação próprios.
