# Changelog

Mudanças relevantes por versão. Planejamento não é funcionalidade implementada.

## [1.5.0-alpha.1] — 2027-01-02

[Fechamento da alpha e validações transferidas para a beta](releases/RELEASE_1.5.0-alpha.1.md).

- Mina com 150 blocos de profundidade, descarte por quantidade, salvamento e botão Salvar e sair.
- Três instrumentos sequenciais e retenção revisada dos amuletos. A leitura de profundidade no F3 e o máximo no inventário dependem do primeiro instrumento.
- Caminhos e resumos compartilham o ID da expedição. Retomar a mina preserva o percurso e os totais acumulados.
- Correção da animação de caminhada quando o personagem pressiona uma parede.
- Campanha nova em pasta própria. No Windows, após gravar a 1.5, o jogo remove sem aviso o save e o backup ativo da 1.4.0 identificados na pasta padrão anterior.

## Planejamento inicial da 1.5.0

### Documentação
- Reorganização da documentação ativa: planos e relatórios encerrados preservados por links a commit histórico, índices de histórico e ADRs, releases/testes em pastas próprias; captura antiga retirada da árvore ativa. Sem mudanças de jogo.

- Revisão aprovada do planejamento de estatísticas: coleta por ciclo, expansão do relatório offline e quarta alpha; betas reservadas a validação e correções/balanceamento. Somente documentação.

### Planejado (não implementado)
- Plano da atualização 1.5.0 e ADR 018 aprovados; baseline jogável 1.4.0 mantida.
- Duas regiões até profundidade 150, novos materiais/equipamentos/forjas, estruturas e perigos, terminal remoto, descarte e instrumentos.
- Rebirth voluntário ilimitado no Santuário I, Essências, conquistas, árvore ancestral e heranças.
- Quatro alphas planejadas, seguidas de betas numeradas conforme necessário.
- Alpha.4: consolidação de estatísticas e relatório HTML offline; histórico de Rebirth, métricas completas e comparação entre jogadores/ciclos. Coleta incremental nas alphas.1–3.
- Nenhuma entrega de código, arte, save, gerador ou balanceamento executável neste registro. Ver [plano](releases/RELEASE_1.5.0_PLAN.md).

## [1.4.0] — 2026-12-31 (fechamento aprovado)

Consolida a apresentação da linha 1.3 e os recursos das alphas da 1.4, com balanço atual aceito pelo responsável. Commit de release `5121abe` e tag `v1.4.0` confirmados posteriormente no GitHub.

### Consolidado
- Golden, produção temporizada em até três forjas, armazenamento central, equipamentos e novas receitas.
- Acampamento, cofre, chave, elevador e exploração contínua com geração v12.
- HUD, inventário, áudio, arte, estatísticas e caminhos; modo desenvolvedor isolado.
- Persistência da mina ativa, processos de forja e descoberta, com schema 5.

### Corrigido e validado
- Proteção de saves futuros: não recuperar/sobrescrever o principal de schema futuro por backup antigo; proteger backup futuro quando não há principal válido.
- Testes de regressão e documentação atualizada. Sem alterações de conteúdo, custos, dano, gerador ou schema em relação à alpha estabilizada.
- Aceite do responsável: progressão, mochila, forjas, acesso a Golden, recursos, equipamentos, interface/gráficos/sons e reabertura de jogo; nenhum bug lembrado na sessão.

### Adiado
- Desmoronamentos gerais, terreno instável anunciado, sala de desafio e troca de mina paga. Não são parte da 1.4.0.
- Evidências adicionais de migração com save real, teste com novatos, matriz manual de forjas/estruturas e validação de exportação ficam registradas no documento de release. Ver [RELEASE_1.4.0.md](releases/RELEASE_1.4.0.md).


## [1.4.0-alpha.2] — histórico da alpha

### Adicionado
- **Modo desenvolvedor** (F4): voar e atravessar paredes, não tomar dano, ver o mapa todo, minerar e forjar na hora, mochila sem limite, itens, nível de cada melhoria e atalhos para a base, Golden, acampamento, cofre e chave. Roda em uma cópia do save, refeita cada vez que é ligado; o jogo normal não muda.
- **Forjas na base**: uma por forja que o jogador tem, à esquerda da oficina, acesas e com fumaça enquanto trabalham.
- Forja: botão para pôr carvão no meio do trabalho, botão para cancelar e caixa para digitar a quantidade.
- **Forja pela frente**: E na frente de uma forja abre direto a tela dela. Pela casa também continua dando.
- **Loja que se abre aos poucos**: itens, receitas e melhorias só aparecem depois que o jogador pega o material pela primeira vez. Saves antigos mantêm o que já conheciam.
- **Salões de Golden**: quatro cavernas grandes por mina, com pontas no teto e colunas.
- **Elevador quebrado na base**: antes do conserto ele já aparece ao lado da casa, com uma placa, e explica o que falta.
- **Acampamento que desmorona**: a peça que perde o chão se desfaz. O baú leva junto o que não foi pego, e a fogueira para de curar e de iluminar.
- **Rádio de cristal** (15 quartzos e 10 sucatas): a forja avisa que terminou em qualquer lugar da mina.
- Visor nível 2: mostra uma área maior ainda, por 5 aços, 10 lingotes de ouro e 50 sucatas.
- Mochila nível 4: carrega 450 e custa 12 lingotes de ouro.
- Ferro em Golden: cerca de 36 blocos por mina, com desenho próprio sobre a ardósia.
- **Esc → Ver relatório** (antes "Ver caminhos"): a página ganhou o visual do jogo e passou a ter todas as estatísticas, junto com os caminhos. Continua sendo um arquivo só, sem internet.

### Alterado
- Golden tem mais ouro: em média 113 blocos por mina (eram 68). Gerador v12; o resto da mina de cada seed não muda. Só vale para minas novas.
- Dinamite: blocos mais duros resistem mais. Terra e pedra quebram como antes (até 20 blocos em volta), parede antiga até 12 e rocha de Golden até 8.
- O carvão da forja é contado por unidade. Trabalhos salvos na 1.4.0-alpha.1 continuam valendo.
- Golden 25% menos resistente: rocha 18 (era 24), ouro 22,5 (era 30) e ferro 20,25. Com a picareta de aço, a rocha quebra em 1,1 s.
- Sem o Rádio de cristal, a forja só avisa que terminou para quem está em cima, entre as forjas e o elevador.
- O visor nível 1 custa 5 lingotes de cobre, 10 de ferro e 25 sucatas (eram só as sucatas).
- O elevador só entra na loja depois que o jogador mexe nele lá embaixo; antes bastava chegar perto.

### Removido
- Tecla R (resgate): era para testes, e o modo desenvolvedor leva de volta à base sem perder nada. Os resgates antigos continuam nas estatísticas.

### Corrigido
- As Cavernas Cristalinas e o Complexo Abandonado paravam 2 blocos antes da parede do mundo. Agora vão até ela (gerador v11). Nas minas salvas, só o fundo é corrigido.
- O som de recusa não tocava ao bater em um minério que pede picareta melhor.

## [1.4.0-alpha.1]

### Adicionado
- **Golden**, região nova abaixo do antigo fundo da mina, com ouro.
- **Forja** na base: lingotes de cobre, ferro e ouro, e aço. Carvão opcional para acelerar. Até três forjas.
- **Elevador de Golden**: conserte uma vez e ele liga a base ao fundo em qualquer mina.
- **Acampamento abandonado**, com fogueira que cura e baú, e **cofre do tesouro**, trancado, com a chave por perto.
- Picareta de aço, amuleto nível 3, luvas nível 2, botas nível 2 e bússola de uso único (tecla B).
- A mina é salva: ao abrir o jogo, você continua exatamente de onde parou.
- Loja: passar o mouse sobre o ícone de um preço mostra o nome do item.
- Som de fundo de Golden e sons da forja, do baú, da chave e do elevador.

### Alterado
- Preços em lingotes, no lugar de cobre e ferro brutos.
- Dano de queda gradual: 12 por bloco depois do quinto.
- Dinamite com 50 a mais de dano.
- Mina com 98 linhas (gerador v9). Para uma mesma seed, a parte antiga só muda onde há acampamento ou cofre.

### Save
- Schema 5, com código de verificação. Saves da 1.3.0 são migrados e o original fica guardado em `save.json.v4`.

## [1.3.0-alpha.3] — 2026-12-31

### Adicionado
- O minério mostra no bloco quantas unidades vai soltar, com 8 desenhos para cada quantidade. Para isso, o sorteio passou a acontecer quando a mina é criada; mesma seed e célula, mesma quantidade.
- Blocos ricos: carvão, cobre, ferro e sucata têm 8% de chance de soltar 3 (provisório). O quartzo continua de 2 a 4.
- Som de passo por material: terra, grama, madeira, pedra, minério, carvão, metal e cristal.

### Alterado
- Superfície sem vento: só aves e grilos espaçados.
- Minerador com pernas mais curtas, mais detalhe e sombra, e animações mais suaves; agora as pernas andam enquanto ele minera.
- A picareta inicial tem aparência de madeira. O nome não mudou.
- Caverna sem ruído contínuo: quase silêncio, gotas e pedrinhas com eco leve. O complexo das sucatas soa como uma oficina antiga: zumbido suave e, de vez em quando, uma engrenagem; antes o som era grave demais para ouvir.
- Cristal de Impulso com a mesma linguagem do Cristal de Mineração, em forma de seta para cima.
- Ferro e cobre com aparência de minério bruto, no bloco e no ícone.
- Loja: a descrição usa a fonte e a escala do jogo, e os textos foram reescritos.
- Ver caminhos: a comparação aceita a rota total de uma mina, versão ou jogador, com médias e ritmo por minuto.

### Corrigido
- Carvão e cobre não nascem mais na camada da grama (gerador v8; o resto do mapa de cada seed não muda).

## [1.3.0-alpha.2] — 2026-12-31

### Adicionado
- Registro do caminho de cada expedição: por onde passou e quando, o que cavou, danos, onde terminou e o terreno na saída. Fica em `save_caminhos.jsonl` (últimas 200), só no computador, e é zerado com "Apagar progresso" (sobra uma cópia `.before-reset`).
- **Esc → Ver caminhos** abre uma página no navegador, sem internet: mapa dos lugares mais usados, comparação de duas expedições e tabela. Dá para juntar o arquivo de outra pessoa.
- O relatório copiado ganhou uma linha por caminho: distância, lateral, % repetido, % da volta pelo mesmo caminho e tempo parado.

### Corrigido
- A profundidade (inventário, F3, recorde e estatísticas) mostrava um bloco a menos com o jogador parado no chão.
- Voltar das montanhas com carga passa a contar como expedição; antes a profundidade 0 a descartava.

### Atenção
- Ao exportar o jogo, inclua `*.html` nos recursos: a página usa `assets/reports/caminhos.html`.

## [1.3.0-alpha.1] — 2026-12-30

### Adicionado
- Pixel art de blocos (com rachaduras), minerador, base, céu, fundos, ícones, dinamite acesa e explosão, e fonte própria.
- Tela de inventário no **E**, em qualquer lugar, com o jogo pausado: categorias, quantidade, peso e saldo da base. Na base, a loja por categorias mostra nível, efeito do próximo e custo.
- Iluminação em pixels, grama e montanhas mineráveis nos dois cantos (gerador v7; o subsolo das seeds não muda).
- Sons de ação, ambiente por região e volumes de efeitos e ambiente, lembrados entre sessões.
- F11 alterna a tela cheia.

### Alterado
- HUD fixa só com vida, peso e ferramenta. Cristal, efeitos e avisos aparecem quando existem; profundidade e seed ficam no inventário e no F3.
- Câmera e interface em escalas inteiras, conforme a janela; céu maior.
- O escurecimento reduzido (L) passa a ser lembrado.

### Pendente
- Validação de som, aparência e desempenho pelo autor. Ver [TEST_REPORT_1.3.0.md (histórico)](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/TEST_REPORT_1.3.0.md).

## [1.4.0] — Planejamento histórico (antes 1.3.0; decisão 014)

> Registro do planejamento original; ver alphas.1–2 e ADR 017 para o que de fato foi implementado e adiado.

### Planejado
- Golden como região mais profunda, com expansão da profundidade máxima da mina e ouro voltado à fabricação.
- Base com armazenamento central e até três forjas independentes, desbloqueadas por melhorias.
- Processos temporizados com combustível opcional e persistência após salvar/carregar.
- Estruturas muito raras, algumas exclusivas por região, com recompensas mistas.
- Cristais de buff e dinamites com aparição muito rara em Golden.
- Desmoronamentos e terreno instável com avisos prévios; armadilhas adicionais condicionadas à estabilidade.
- Catálogo de itens, inventário e HUD organizados para suportar mais conteúdo.

## [1.2.0] — 2026-12-30

Fecha a linha de alphas abaixo, sem mudança de comportamento em relação à `1.2.0-alpha.12`. Testes em [TEST_REPORT_1.2.0.md (histórico)](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/TEST_REPORT_1.2.0.md).

## [1.2.0-alpha.12] — 2026-12-29

### Balanceamento
- Cristal de Impulso reduz o dano de queda pela metade enquanto ativo (provisório).

## [1.2.0-alpha.11] — 2026-12-29

### Alterado
- Morte e resgate perdem 100% da carga; o amuleto de quartzo reduz para 75% e 50% (30 e 60 de quartzo).
- Lampião melhorado enxerga um bloco para dentro das paredes.

## [1.2.0-alpha.10] — 2026-12-29

### Balanceamento (a partir do relatório do autor: 79 de cobre e 3 de ferro em 6:38)
- Picareta de ferro (18 de ferro, dano 11).
- Mochila: níveis 2 e 3 passam a custar ferro (12 e 24).
- Bloco de ferro solta 1 ou 2.

### Corrigido
- Estatísticas ignoram saídas da base sem descer.

## [1.2.0-alpha.9] — 2026-12-29

### Adicionado
- Estatísticas salvas à parte (`save_stats.json`), zeradas com "Apagar progresso", e botão para copiar o relatório. Ficam só no computador.

## [1.2.0-alpha.8] — 2026-12-29

### Corrigido
- Sucata (amarela) e parede antiga (lisa, não solta nada) agora são fáceis de distinguir.
- Aviso na tela a cada coleta.

## [1.2.0-alpha.7] — 2026-12-29

### Adicionado
- Complexo Abandonado (gerador v6) com sucata, paredes antigas e dinamite.
- Capacete (15 de sucata) e visor, que afasta a câmera (25 de sucata).

### Provisório
- Pavio de 2,5 s; quebra raio de 2,5 tiles e fere até 3,5 (60 a 20 de dano). Minérios sobrevivem à explosão.

## [1.2.0-alpha.6] — 2026-12-29

### Adicionado
- Cristais de Impulso e de Mineração, luvas (F usa o cristal) e escolha do cristal na loja.
- Gerador v5: 10 cristais de cada tipo nas Cavernas Cristalinas.

### Provisório
- Efeitos de 30 s; impulso: velocidade ×1,3 e pulo ×1,35; mineração ×1,6; peso 3; luvas por 20 de quartzo.
- Reusar o mesmo cristal reinicia o tempo; tipos diferentes funcionam juntos.

## [1.2.0-alpha.5] — 2026-12-29

### Adicionado
- Carvão e quartzo; Cavernas Cristalinas (região e minério, ainda sem consumíveis).
- Custos com vários itens.

### Corrigido
- Céu escurecia depois de explorado; blocos na diagonal ficavam ocultos.
- Blocos mais claros e minérios com pintas.

### Provisório
- Gerador v4. Carvão e quartzo pesam 2. Lampião: 20 cobre + 10 carvão; 12 ferro + 20 carvão.
- O quartzo ainda não tem uso.

## [1.2.0-alpha.4] — 2026-12-29

### Adicionado
- Percepção limitada, áreas exploradas mapeadas, lampião com luz e sombras, melhoria do lampião e tecla L para clarear.
- A mira não aparece sobre o que não está visível.

### Alterado
- Câmera com zoom de 1,5×.

### Provisório
- Percepção de 5, 7 e 9 tiles; custos 25 e 50 de cobre. A tecla L não é salva.

## [1.2.0-alpha.3] — 2026-12-29

### Adicionado
- Carregamento por chunks, contador de desempenho (F3) e testes.

### Alterado
- Mina com 120×68 tiles e gerador v3; a densidade de cavernas e minérios foi mantida. Seeds antigas geram mapas novos.

## [1.2.0-alpha.2] — 2026-12-29

### Adicionado
- Mochila por peso, golpe final recusado quando não cabe, upgrade de capacidade e aviso.
- Depósito e cura ao entrar na base; `E` só abre a loja.
- Loja com rolagem.

### Balanceamento (provisório, a validar)
- Pesos: cobre 4, ferro 7. Capacidade 100, 150, 225 e 325; custos 20, 40 e 80 de cobre.

## [1.2.0-alpha.1] — 2026-12-29

### Corrigido
- Leitor do save: ferro e botas seriam zerados numa mudança de schema.

### Alterado
- Save no schema 4, com itens e melhorias por id; migra as versões 1 a 3.
- `ItemCatalog` e `UpgradeCatalog`; melhorias com níveis definidos em `.tres`.
- O drop é sorteado antes do golpe final e pode ser recusado (ainda sem limite de carga).

## [1.2.0] — Registro histórico da validação anterior à release

- As funcionalidades estão registradas nas entradas alpha.1 a alpha.11 acima.
- A conclusão depende de build, testes, desempenho, validação manual e auditoria de release.
- Não tratar a lista de alphas como confirmação de que todos os critérios finais foram aprovados.

## [1.1.0] — 2026-12-28

Release: estabilização (save e validações), ferro, picareta de cobre, botas reforçadas e loja da base.
Valores do balanceamento confirmados após o teste do autor. Ver [TEST_REPORT_1.1.0.md (histórico)](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/TEST_REPORT_1.1.0.md).

## [1.1.0-beta.2] — 2026-12-28

### Adicionado
- Loja da base (`E`), alimentada por `UpgradeDefinition`; aviso do dano de queda.

### Balanceamento
- Botas: redução de 40% para 25%; com 40%, nenhuma queda matava com vida cheia.
- Teclas U e B removidas.

## [1.1.0-beta.1] — 2026-12-28

### Adicionado
- `ItemDefinition`, ferro, gerador v2, picareta de cobre como requisito e botas reforçadas.
- Contorno roxo para bloco que exige ferramenta melhor.

### Alterado
- Save no schema 3, com migração das versões 1 e 2; derrota atinge cobre e ferro.
- `MineralDefinition` removido.

## [1.0.2] — 2026-12-28

### Adicionado
- Botão "Apagar progresso", com confirmação, na tela de ajuda; guarda cópia do save anterior.
- Decisão 005 com o conteúdo aprovado para a 1.1.0.

## [1.0.1] — 2026-12-28

### Corrigido
- Save com envelope versionado, validação, arquivo temporário, backup, migração da versão 1 e preservação de arquivos inválidos ou futuros.
- Requisito de ferramenta aplicado, com resultados explícitos de mineração.
- Validação de drops e inventário; recorde de profundidade gravado durante o jogo.

### Testes
- Novos testes de save e mineração; geração em 1000 seeds. Ver [TEST_REPORT_1.0.1.md (histórico)](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/TEST_REPORT_1.0.1.md).
- Sessão manual do autor pendente.

## [1.1.0] — Planejamento histórico

### Planejado
- Fase 7 de estabilização da 1.0.0 antes da expansão.
- Correções prioritárias de persistência, validação da mineração, inventário/economia, geração procedural e consistência documental.
- Primeiro incremento de conteúdo: ferro, ferramenta de cobre, requisitos de mineração e economia integrada.

> Esta seção registra planejamento, não funcionalidades implementadas.

## [1.0.0] — Baseline declarada pelo responsável

### Estado
- O responsável informa que esta é a versão atual do jogo.
- O ZIP analisado ainda contém `project.godot` com `config/version="0.9.1"`; sincronização e validação da build estão listadas na Fase 7.
- Não foram presumidos testes executados nesta revisão documental.

## [0.9.1] — 2026-12-28

### Corrigido
- Quedas altas agora matam e mostram a tela de morte.
- Textos pixelados: a escala passou a `canvas_items` e a fonte aumentou.
- Plataforma indestrutível na base, para não perder o acesso.

## [0.9.0] — 2026-12-28

### Adicionado
- Painel com barra de vida, avisos temporários, tela de ajuda e pausa (Esc).
- Teste do ciclo de depósito, melhoria e derrota.

### Balanceamento
- Valores da decisão 004 mantidos após o teste do autor na 0.8.0.

### Pendente
- Sessão completa jogada pelo autor para declarar o MVP (1.0.0).

## [0.8.0] — 2026-12-28

### Adicionado
- Base com depósito, dano de queda, derrota com perda parcial, resgate, melhoria da picareta e save versionado (decisão 004).

### Alterado
- R deixou de ser volta gratuita; N só funciona na base.

## [0.7.0] — 2026-12-28

### Adicionado
- Gerador v1 com seed, terra, pedra, cavernas e veios de cobre; cena `mine.tscn`.
- Atalhos provisórios R (voltar à superfície) e N (nova mina).

## [0.6.0] — 2026-12-28

### Adicionado
- Mineração segurando o botão esquerdo, com bloco escurecendo.
- Drops, inventário sem limite e contador de cobre.
- Regra contra minerar bloco escondido.

## [0.5.0] — 2026-12-28

### Adicionado
- Mira com o mouse, alcance de 2 tiles e contorno no bloco apontado, com teste unitário.

## [0.4.0] — 2026-12-28

### Adicionado
- `Resource`s de terra, pedra, minério de cobre e cobre.
- `WorldGrid` (estado dos blocos) e `WorldView` (visual e colisão).
- Área de mineração na sala de teste e teste unitário do mundo.

## [0.3.1] — 2026-12-28

### Corrigido
- Sala de teste: obstáculos e plataformas mais baixos e próximos; o percurso antigo tinha saltos impossíveis.
- Teste de integração agora percorre os quatro degraus.

## [0.3.0] — 2026-12-28

### Adicionado
- Projeto Godot 4.8: minerador provisório, sala de teste, plataformas, câmera e testes.
- Decisão 003 (escala 480×270, tile 16, dano de queda, inventário sem limite, plataformas).

### Alterado
- `hardness` removido do contrato de bloco.
- Arquitetura, game design, progressão, roadmap e README atualizados.

### Validação
- Controles testados pelo autor após a correção 0.3.1.

## [0.2.0] — 2026-12-28

### Alterado
- Decisão 002 aprovada: Godot 4.8 + GDScript tipado.
- `ARCHITECTURE.md` atualizado com convenções da stack, `Resource`s tipados, separação de lógica pura, módulos `Enemies`, `Structures` e `UI`, contratos de dados, fluxo de mineração e invariantes de persistência.
- `GDD.md` definido como fonte da verdade para visão, pilares e escopo do MVP.
- `GAME_DESIGN.md` reposicionado como especificação operacional complementar, sem duplicar a visão do GDD.
- README e roadmap alinhados à tecnologia aprovada.

## [0.1.0] — 2026-12-28

### Adicionado
- Conceito inicial e pilares de Deep Miner.
- Definições iniciais de gameplay.
- Estrutura documental e arquitetura proposta.
- Proposta de geração procedural híbrida.
- Diretrizes iniciais de progressão e perda parcial.
- Roadmap do MVP.

### Decisões registradas
- Pixel art e câmera lateral.
- Mineração manual.
- Movimentação híbrida: movimento livre com mineração baseada em blocos.
- Retorno combinado: elevadores/pontos, consumíveis e caminhos físicos.
- Mundo híbrido: exploração contínua com regiões reconhecíveis.
- Morte com perda parcial de recursos.
