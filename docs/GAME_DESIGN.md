# Game Design — Deep Miner

**Versão jogável** — 1.5.0-alpha.1.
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
- Elevador: existe em toda mina; precisa ser interagido no fundo para aparecer como melhoria na loja. Após conserto, funciona nos dois sentidos em outras minas na 1.4.0; na 1.5.0 será uma melhoria do ciclo, sujeita ao reset ancestral.
- Bússola consumível aponta para a estrutura com saque mais próxima durante 60 s; B usa a bússola. Se não houver alvo, não é gasta.

## 5. Apresentação e controles auxiliares

HUD fixa com vida, peso e ferramenta; avisos, buffs e indicadores contextuais quando necessários. Inventário completo no E. F3 mostra desempenho; F4 abre modo desenvolvedor isolado; L reduz escurecimento; F11 alterna tela cheia; Esc pausa, ajuda, volumes e relatório local de estatísticas e caminhos.

Pixel art de 16×16, escala inteira de câmera e UI separadas. Estilo misterioso e colorido. Arte, som e interface foram aceitos pelo responsável para esta release; validação externa permanece pendente.

## 6. Persistência e invariantes

A mina, posição, vida, carga, cristais, buffs, mapa explorado, estruturas, depósito, descobertas, melhorias e forjas são persistidos (schema 6). Rachaduras parciais e pavios acesos não são retomados: dinamite volta apagada. Ver [ARCHITECTURE.md](ARCHITECTURE.md).

- UI apresenta e envia intenções; não concede recursos.
- Mineração valida alcance, ferramenta, resistência e capacidade; recompensa única.
- Geração e visibilidade são separadas do estado real do mundo.
- Depósito, produção, saque e derrota não podem duplicar nem apagar recursos indevidamente.
- Não alterar regras, custos ou pilares sem ADR/aprovação. Regra vigente e números: [PROGRESSION.md](PROGRESSION.md), ADR 017 e changelog.

## 7. Aceite e manutenção

O responsável aprovou o balanceamento e a apresentação atuais e confirmou fechamento/reabertura do jogo. Evidências, limitações da sessão e testes complementares estão em [RELEASE_1.4.0.md](releases/RELEASE_1.4.0.md). Mudanças futuras requerem planejamento e validação próprios.

## 8. Entregas e próximos passos da 1.5.0

**Terminologia:** melhoria do ciclo persiste entre expedições e minas comuns; legado/melhoria ancestral persiste entre Rebirths. Somente o segundo é permanente após o reset da 1.5.0. Valores de equipamentos, custos e atributos ficam em PROGRESSION; este documento é autoridade para regras de gameplay.

Na [alpha.1](releases/RELEASE_1.5.0-alpha.1.md) a mina alcança 150 blocos. A mochila permite descartar recursos por quantidade. A compra do primeiro instrumento libera a leitura de profundidade no F3 e o máximo no inventário. O menu de pausa oferece Salvar e sair. A [ADR 018](decisions/018-release-1.5.0-content.md) e o [plano](releases/RELEASE_1.5.0_PLAN.md) descrevem também funcionalidades futuras.

- **Dois ciclos:** expedição/retorno/derrota na mesma mina continuam preservando progressão comum; Rebirth voluntário é um reset maior, apenas no Santuário I. Não confundir derrota ou N de teste com Rebirth.
- **Inventário e UI:** descartar quantidade selecionada (1 inicial, tudo por ação explícita), confirmação inexistente, destruir recursos sem objeto no chão, proteger equipamentos essenciais. Medidores comprados em profundidade → horizontal → região, aparecem apenas quando adquiridos. Na alpha.2, a bússola terá uma melhoria para detectar as quatro estruturas novas; manter uso consumível como baseline até validar variante.
- **Regiões/desafio:** Golden preservada; Volcanic 90–120 com gradiente e dificuldade ambiental; Forgotten 120–150 com escuridão e desmoronamentos anunciados. Lava/vapor são perigos distintos; botas e traje reduzem dano, sem imunidade. Entrada vulcânica permite obter recursos antes do trecho intenso. Iluminação ancestral e ferramenta Aço Tungstênio opcionais.
- **Produção:** metalurgia global atualiza até três forjas, ainda com tempo e carvão opcional. Cada elevador pode obter terminal para operar a mesma produção central sem depósito remoto.
- **Santuário:** consulta a qualquer visita; ativação exige apenas materiais protegidos e confirmação do reset. Exibir custo, recompensa por conquista e consequências. Compras da árvore apenas durante a operação, depois da recompensa e antes da nova mina.
- **Legado:** Essência Ancestral e melhorias adquiridas não se perdem, sem redistribuição, saldo acumula. Árvore de cinco ramos com revelação gradual. Base só consulta melhorias adquiridas após primeiro Rebirth. Histórico permite herdar equipamento já adquirido, respeitando predecessores. Nova mina recebe heranças e parâmetros de geração; nenhuma mudança do mapa ativo.
- **Validação:** regra de mineração por bloco (inclusive múltipla); quantidade de recursos suficiente sem estruturas opcionais; mesmo número de Rebirths no Santuário I nunca aumenta profundidade/custos. Regras de proteção e arqueologia não adicionam combate.
- **Estatísticas:** evolução do relatório HTML local preserva caminhos e mapa de calor, acrescenta histórico de ciclos/Rebirth, Essências, marcos, recursos, perigos, produção e comparação entre jogadores. Não interfere no gameplay, não revela estruturas desconhecidas, nem libera nós futuros da árvore. Coleta por funcionalidade nas alphas.1–3 e relatório consolidado na alpha.4; betas focadas em testes e balanceamento.
- **Apresentação:** preservar estilo pixel art e HUD já aceitos. Identidade por paleta, sinais e silhuetas; não usar cor como único alerta. Telas e novos controles devem manter leitura e feedback de erro.

Valores em [PROGRESSION.md](PROGRESSION.md), geração em [WORLD_GENERATION.md](WORLD_GENERATION.md) e transação em [ARCHITECTURE.md](ARCHITECTURE.md). A 1.5.0 não tem duração de ciclo-alvo fixa.
