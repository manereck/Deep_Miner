# Release 1.5.0 — Plano de produção

**Projeto:** Deep Miner  
**Data:** 2026-12-31  
**Estado** — [Alpha.1 encerrada em 02/01/2027](RELEASE_1.5.0-alpha.1.md). Próxima etapa prevista para a alpha.2.

**Versão executável** — 1.5.0-alpha.1 com Godot 4.8, GDScript tipado, gerador v13 e schema 6.
**Decisão:** [ADR 018](../decisions/018-release-1.5.0-content.md).

## 1. Objetivo

Atualização grande, de foco misto (conteúdo, qualidade de vida e progressão sistêmica). Manter o ciclo inicial aceito na 1.4.0; expandir a mina até profundidade 150 e transformar a chegada ao fundo em um objetivo recorrente: Rebirth voluntário, com recompensa permanente. A experiência deve alternar exploração relaxante e desafio ambiental, sem tornar combate o centro do jogo.

Regras de gameplay vigentes continuam em [GAME_DESIGN.md](../GAME_DESIGN.md); valores e receitas-alvo em [PROGRESSION.md](../PROGRESSION.md); geração em [WORLD_GENERATION.md](../WORLD_GENERATION.md); contratos técnicos em [ARCHITECTURE.md](../ARCHITECTURE.md). Os valores novos são referências iniciais de balanceamento, mesmo quando aprovados para testes. Não constituem evidência de implementação ou de teste.

## 2. Escopo aprovado

| Sistema | Entrega |
|---|---|
| Mundo | Golden preservada; Volcanic Depths (90–120), Forgotten Depths (120–150), mina finita com profundidade máxima 150 |
| Mineração | Tungstênio, obsidiana, pedra ancestral, cristal ancestral; picaretas Tungstênio e Aço Tungstênio (esta última opcional) |
| Produção | Melhoria global das forjas existentes (inclusive desbloqueadas depois), receitas novas, terminais nos dois elevadores |
| Equipamentos | Botas vulcânicas, traje térmico, amuleto de obsidiana, mochila 600 e iluminação ancestral opcional |
| Exploração | Três medidores sequenciais; uma melhoria da bússola; quatro estruturas especiais opcionais |
| Perigos | Lava e vapor na Volcanic; escuridão e desmoronamentos telegrafados na Forgotten |
| Qualidade de vida | Descarte imediato por quantidade, sem confirmação ou objeto no chão |
| Rebirth | Santuário I, custo fixo em armazenamento, reset completo do ciclo, repetir ilimitadamente |
| Legado | Essências, conquistas, árvore de cinco ramificações, escolhas permanentes, equipamentos herdados |
| Estatísticas | Coleta confiável por ciclo, histórico de Rebirth, métricas de economia/exploração/produção e relatório HTML offline completo na alpha.4 |
| Compatibilidade | Campanha nova sem aviso. Remover o save e o backup ativo da 1.4.0 após gravar a 1.5. |

### 2.1. Descarte e instrumentos
- Inventário permite selecionar recurso e quantidade (inicialmente 1; selecionar tudo por ação explícita). Descartar executa imediatamente, sem confirmação e sem spawn de item. Validar estoque real e liberar peso; não destruir ferramentas, chave ou melhorias essenciais. Cristais e outros itens especiais respeitam seus contratos de armazenamento. A regra de golpe final só autoriza quebra quando o drop cabe; após descartar, a mineração volta a funcionar.
- Medidores adquiridos em ordem: profundidade (em tiles a partir da referência de superfície), horizontal (tiles a partir da referência da base, negativo à esquerda e positivo à direita), região atual. Cada indicador aparece apenas após desbloqueio; não alterar controles vigentes sem necessidade.
- Revisar amuletos: retenção 0/15/30/45/60% (último nível obsidiana), teto de retenção total 80% com bônus ancestrais. Manter arredondamento e proteção de depósito compatíveis com regra de derrota; validar unidades inteiras e extremos.

### 2.2. Mundo, UI e identidade
- Volcanic: pedra da região muda gradualmente do alaranjado ao vermelho escuro entre profundidades 90–120; mesma resistência em todas as variações, sem item novo por cor. Lava e vapor aumentam de frequência com profundidade. Primeiro trecho acessível com picareta de aço e sem equipamentos térmicos para colher materiais das proteções; trechos fundos exigentes, sem bloqueio artificial ou imunidade total. Jatos avisam antes de ativar. Sem barra de temperatura, rochas instáveis ou combate nesta região.
- Forgotten: rochas escuras, azul/roxo/cinza, ruínas, câmaras, luz de cristais, escuridão forte; desmoronamento precedido por poeira/som/indicação visual, com tempo de reação. Sem novos pisos frágeis. Iluminação ancestral é opcional, nunca requisito rígido do santuário.
- Tungstênio precisa de aço para extração; materiais ancestrais exigem tungstênio (ou melhor). Obsidiana serve proteção, infraestrutura e pagamento do santuário; não há picareta de obsidiana. Evitar toda receita circular.
- Pedra ancestral serve construção/restauração e infraestrutura; **não** é pagamento direto do Santuário I. Cristal ancestral serve energia, iluminação e santuário; não pode converter diretamente em Essências. Fragmento ancestral e enxofre não fazem parte do escopo.
- Estruturas especiais: posto de mineração abandonado, depósito vulcânico, câmara ancestral e gruta de cristais. Cada tipo pode faltar em uma seed. Recursos essenciais existem fora delas; não depender de saque aleatório para desbloquear Rebirth.
- Uma única melhoria da bússola permite apontar para todas as quatro novas estruturas, preservando alvos existentes. A bússola da 1.4 é consumível (60 s); proposta técnica inicial: desbloquear variante/receita melhorada de uso único, manter duração e regra de não consumir sem alvo elegível até teste. Sem segundo detector ou mapa de coordenadas exatas.

### 2.3. Produção e transporte
- Melhoria global de metalurgia comprada uma vez por ciclo, mesmo com somente uma forja. Todas as forjas já desbloqueadas e futuras recebem receitas avançadas. Máximo de três estações; receitas convencionais continuam. Produção com tempo, carvão opcional e sem progresso offline.
- Golden permanece com elevador existente; Forgotten tem elevador próprio, fixo e descoberto fisicamente antes da restauração. Cada terminal de produção remota exige melhoria individual após restauração. Permite consultar progresso, iniciar/gerenciar/cancelar receitas das mesmas forjas centrais e usar seus insumos já protegidos. Não cria slots extras, não deposita carga nem retira materiais remotamente; saídas e devoluções vão ao depósito da base.
- Acesso remoto ao armazenamento, equipamentos posicionáveis e construção livre ficam fora da release.

## 3. Rebirth e persistência do legado

### 3.1. Fluxo
1. Encontrar o Santuário I na Forgotten Depths.
2. Consultar materiais disponíveis no depósito, conquistas, recompensa prevista, árvore e efeitos do reset. Pode sair sem executar.
3. Confirmar Rebirth voluntariamente, com todos os materiais necessários disponíveis (nenhum outro marco obrigatório de ativação; ferramentas/ambiente impõem progressão natural).
4. Receber 5 Essências base mais bônus elegíveis (até 12); saldo anterior permanece. Abrir fase de aquisição ancestral, exclusiva da operação de Rebirth, antes de gerar a próxima mina. Comprar nós válidos ou continuar guardando saldo. Aplicar a operação de forma recuperável, sem duplicar recompensa/custo após fechar o jogo.
5. Reiniciar o ciclo inteiro: mina/seed, mochila, depósito, ferramentas, equipamento, medidores, melhorias comuns, elevadores, terminal, forja/insumos/processos, descoberta operacional, cristais, buffs e conquistas do ciclo. Gerar próxima mina com parâmetros ancestrais e aplicar somente heranças adquiridas. Preservar configurações, legado, saldo, histórico de equipamento realmente adquirido, contagem de ciclos e estatísticas gerais; distinguir registros por ciclo.
6. Repetir Santuário I indefinidamente, sem ampliar a mina por Rebirth. Derrotas e expedições comuns não executam Rebirth. N/mundo de testes não deve permitir pagamento repetido nem acesso a compras/recompensas no modo normal.

### 3.2. Custo de ativação aprovado para testes

| Material (depósito) | Quantidade |
|---|---:|
| Lingote de cobre | 15 |
| Aço | 16 |
| Lingote de ouro | 12 |
| Obsidiana | 30 |
| Cristal ancestral | 10 |

Custo fixo dentro do Santuário I, sem crescimento automático por número de Rebirths. Nenhum tungstênio, pedra ancestral ou fragmento como requisito direto. A picareta de Aço Tungstênio é opcional. Novas versões podem ajustar a economia e acrescentar outros níveis de santuário, sem atrelar a profundidade ao número de vezes que o jogador repetiu o nível I.

### 3.3. Conquistas

| Marco do ciclo | Essências extras |
|---|---:|
| Elevador Golden restaurado | 1 |
| Elevador Forgotten restaurado | 1 |
| Metalurgia avançada | 1 |
| Picareta Tungstênio | 1 |
| Picareta Aço Tungstênio | 2 |
| Mochila vulcânica | 1 |
| Encontrar uma câmara ancestral | 2 |
| Iluminação ancestral | 1 |
| Três forjas desbloqueadas | 1 |
| Ciclo sem morrer | 1 |
| **Total adicional máximo** | **12** |

5 base + 0–12 bônus = 5–17 Essências. Cada conquista só contabiliza uma vez por ciclo; equipamento herdado elegível conta. Câmara pode não existir, portanto 17 não é garantido. Derrota invalida somente o bônus sem morte, não obriga reiniciar. Não premiar materiais excedentes nem gerar Essência por mineração direta. Estatísticas do modo dev não alimentam legado.

### 3.4. Árvore permanente
- Cinco ramos: mineração, exploração, preparação, sobrevivência, produção. Custos iniciais e níveis candidatos em PROGRESSION. Compras definitivas, sem redistribuição; saldo acumula indefinidamente. Não há exclusão mútua entre ramos.
- Revelar novos nós conforme avanço/pré-requisitos; no santuário pode consultar nós revelados mesmo sem Rebirth, comprar somente na fase de aquisição após recompensa e antes de reinício. Na base, apenas após primeiro Rebirth: consultar bônus e nós já adquiridos e saldo, sem compra ou lista de nós futuros.
- Heranças exigem histórico de aquisição e pré-requisitos da árvore; não contam a simples visualização de uma receita como aquisição. Não conceder equipamentos futuros ainda não adquiridos pelo jogador.
- Mineração múltipla de até 2/3 blocos, cara, mantém regras por alvo (alcance, visibilidade/obstrução, ferramenta, resistência e mochila) e determinismo de drops. Não duplicar saque nem quebrar atrás de parede.
- Melhorias de geração afetam próxima mina, não modificam snapshot ativo. Limitar abundância e frequência ao espaço e invariantes de geração. Limite combinado de retenção do amuleto: 80%.

### 3.5. Estatísticas e relatório (escopo aprovado)

Preservar o relatório local único, offline, com identidade visual pixel art, caminhos, mapa de calor, comparação de rotas e métricas já existentes. Evoluir a coleta junto de cada funcionalidade (alphas.1–3); consolidar a apresentação na alpha.4, não deixar implementação de funcionalidades para a beta.

| Área | Dados a registrar e apresentar |
|---|---|
| Histórico | Totais da linha 1.5, ciclo atual e ciclos concluídos; recordes; sessões, minas geradas/carregadas distintas, expedições e resultados, versão e modo |
| Mineração e economia | Blocos e recursos por região/ferramenta, mineração manual vs explosões, alcance vertical/horizontal, taxas por minuto ativo de mineração; quantidade por material coletado, depositado, processado, consumido em receitas/melhorias, perdido, descartado e entregue ao santuário; saldo atual |
| Exploração e sobrevivência | Primeira visita e tempo por região, expedições, profundidade média, danos e mortes por perigo, dano mitigado por proteção, descobertas de estruturas únicas vs saques e restaurações, bússola (uso/alvo), aquisição de medidores; não expor localização de estruturas ainda não descobertas |
| Produção e transporte | Lingotes por receita, duração, tempo ativo/ocioso por forja, simultaneidade, carvão, metalurgia avançada, operações por terminal; viagens por elevador e direção, restaurações e retornos por elevador |
| Rebirth | Histórico de ciclos e santuário (nível separado da contagem), custo efetivamente debitado, Essências base/bônus por conquista, saldo e gastos, melhorias adquiridas por ramo/nível e ordem, equipamentos herdados, primeira aquisição de ferramentas e demais marcos, tempo/expedições/mortes por ciclo e recordes |
| Comparações | Evolução entre ciclos, tempos até cada região/equipamento/elevador/santuário, eficiência antes/depois de upgrades, comparação de relatórios completos entre jogadores; filtros por jogador, versão, ciclo, mina, região, resultado e modo; explicitar a cobertura de cada filtro |

Na alpha.4, organizar o HTML em Visão geral, Expedições, Recursos, Rebirth e Comparações (incluindo produção, estruturas, perigos e desempenho nas áreas apropriadas); gráficos de evolução, linha do tempo e distribuição de Essências por ramo. Manter visualização de trajetos e calor com dimensões e regiões reais. Importação/exportação voluntária de dados locais, incluindo estatísticas completas e caminhos (aceitar dados antigos como históricos quando compatíveis; nunca misturar com a nova campanha ou importar progresso). Sem servidor, telemetria externa ou biblioteca remota necessária. Dados de jogadores fictícios só em testes/demonstrações explicitamente rotulados. O HTML não concede recompensas, revela nós ancestrais ainda indisponíveis nem substitui as regras do jogo.

Contratos de consistência, privacidade, persistência e retenção em [ARCHITECTURE.md §14.5](../ARCHITECTURE.md#145-estatísticas-por-ciclo-e-relatório-offline); métricas de balanceamento em [PROGRESSION.md §6.4](../PROGRESSION.md#64-métricas-adicionais). A linha 1.4 permanece arquivada separadamente; Rebirth preserva histórico e recordes dentro da 1.5, não carrega inventário antigo.

## 4. Fora do escopo
- Alteração ampla da economia inicial até Golden; combate, inimigos, chefes; construção livre e objetos posicionáveis; barra térmica.
- Armazenamento remoto pelos elevadores; quarta forja; duas melhorias de bússola; mochila 800; fragmento ancestral, enxofre, novos explosivos.
- Aumento automático da mina por Rebirth; Santuário II, novas camadas e equipamentos posteriores; geração infinita.
- Meta fixa de duração de ciclo; números finais de balanceamento sem playtest.
- Importação de progresso da 1.4.0 no novo ciclo.

## 5. Fases de produção

| Versão | Escopo e dependência | Gate de saída |
|---|---|---|
| 1.5.0-alpha.1 | Fundação: expansão/snapshot do mapa, novo perfil/save, descarte, medidores, amuletos; unificar ciclo de vida de expedições, IDs/versão/modo, dimensões do mapa e métricas de descarte/instrumentos | 150 de profundidade sem erro; regressão 1.4, descarte/peso, instrumentos sequenciais, backup e versão futura protegida; caminhos e resumos coerentes e retenção aplicada |
| 1.5.0-alpha.2 | Agrupa antigas etapas 2 e 3: Volcanic + Forgotten; rochas/arte, riscos, quatro estruturas, materiais/receitas, forjas globais, picaretas, equipamento, mochila, bússola e luz; coleta de métricas desses sistemas | Geração determinística e alcançável, sem dependência circular; perigos sinalizados; custos/efeitos, produção e registros de recursos/perigos/estruturas testados |
| 1.5.0-alpha.3 | Agrupa antigas etapas 4 e 5: dois elevadores e terminais, santuário, fluxo Rebirth, conquistas/árvore/legado completo; histórico de ciclos, Essências, marcos, heranças e transporte | Ciclos sucessivos; persistência e recuperação sem duplicação; reset e heranças corretos; compras exclusivas; histórico reconciliado com estado autoritativo |
| 1.5.0-alpha.4 | Consolidação das estatísticas: relatório HTML offline, navegação, mapas, gráficos de ciclos, comparação de jogadores e importação/exportação completa; correções restantes da auditoria de dados | Escopo funcional completo; critérios de relatório, compatibilidade, isolamento, consistência e testes da seção 6 atendidos |
| 1.5.0-beta.1, beta.2, beta.3… | Exclusivamente validação da atualização completa, regressões e playtests, correções de bugs, desempenho, ajustes de balanceamento, builds e documentação de fechamento | Repetir quantas betas forem necessárias; nenhuma funcionalidade inédita planejada; todos os bloqueadores resolvidos e aceite do responsável antes do lançamento |
| 1.5.0 | Publicação após aceite, commit e tag | Tag no commit correto; versão executável e documentos coerentes |

A alpha.4 é o último marco de implementação planejado (feature complete); as betas não têm quantidade fixa. Se uma validação revelar necessidade de alteração de escopo, reavaliar explicitamente com o responsável em vez de introduzir conteúdo novo como correção.

A versão da aplicação e o changelog acompanham cada alpha implementada. A tag 1.5.0 depende do aceite final.

## 6. Plano de validação

Por decisão do responsável no fechamento da alpha.1, a beta concentrará a campanha limpa completa, a auditoria dos registros dessa campanha e a validação manual da build independente. Acompanhar a [lista de pendências da beta](RELEASE_1.5.0-alpha.1.md#pendências-da-beta) antes da publicação oficial.

- Reexecutar os 24 scripts de testes da 1.4 (18 unitários, 6 integração) com isolamento de saves e importar/inicializar Godot 4.8; estender testes conforme implementação. Não contabilizar resultados antigos como novos.
- Gerar pelo menos 1.000 seeds em amostras de configuração normal/ancestral; comparar mesma seed/configuração/versão, checar dimensões, bandas, sobreposição, recursos suficientes, estruturas fixas e optionalidade. Incluir seed sem cada estrutura rara, segurança da entrada vulcânica e acesso de retorno.
- Inventário cheio e descarte parcial/total, peso exato, itens protegidos, tentativa inválida; mineração múltipla com bloqueios, alcance, resistência e capacidade insuficiente.
- Amuleto todos os níveis, teto combinado e arredondamento; lava/vapor e sinal de desmoronamento; iluminação e bússola com/sem alvo; medidores nas fronteiras.
- Forja convencional/avançada e melhoria antes/depois de forjas extras, carvão/cancelamento/fechar jogo, acesso via base/elevadores, não duplicação de instâncias, sem depósito remoto.
- Usar arquivos simulados da 1.4 para validar a remoção dos slots antigos e a nova campanha sem importação. Validar proteção de schema futuro e recuperação de backups da 1.5. Snapshot 150, posição, perigos, elevador, saque e produção.
- Santuário custo exato/insuficiente, recursos apenas no depósito, consulta sem compra, confirmação/saída, recompensa única, saldo acumulado, compras inválidas, heranças e reset. Testar interromper e reabrir antes/durante/depois de cada fase, inclusive fase de compras. Múltiplos ciclos no mesmo nível, nenhuma inflação dos custos, nova seed e parâmetros de geração.
- Modo dev isolado; nenhuma tecla de teste, reset de mina, morte ou recarregamento concede Essências indevidas.
- Estatísticas: testar saída sem expedição válida, retorno, derrota, saída do jogo e retomada, recarga de mina e modo dev; correspondência por ID entre resumo e caminho, resultados sem retorno, nenhuma duplicação, janela de retenção e totais históricos. Validar fronteiras de regiões/mapa 150, coordenadas, distâncias de elevador sem linha fictícia de caminhada, mapas de calor com dimensões diferentes, indicadores de tempo e FPS amostrado.
- Conciliar recursos por item com mutações reais (perda, descarte, fabricação e Rebirth); registrar estruturas únicas e ações de saque separadamente; comparar tempo de forja/uso de terminais e eventos de ciclo. Testar histórico e saldo de Essências com interrupção de Rebirth, compra e reinício; registros de recompensa/compras sem duplicação, sem usar stats como fonte de autoridade.
- Alpha.4: gerar HTML com dados vazios, sintéticos e sessões reais isoladas, múltiplas versões/seeds/ciclos e mapas de tamanhos diferentes; verificar filtros, legendas, totais, gráficos, importação repetida/arquivo inválido/schema desconhecido e modo dev. Verificar visual no navegador desktop e viewport estreito, sem rede, sem erros JavaScript; dados importados não executam HTML/script nem alteram save. Cobrir arquivo de histórico 1.4 separado e ausência de campos históricos (não inferir zero).
- Playtests com responsável e idealmente novato: coleta e retorno, tempo no ciclo e evolução entre ciclos (sem duração-alvo), custos de equipamento, distribuição/raridade, perigos sem frustração, frequência de morte, balanço de Essências e estratégias. Registrar versão/seed/configuração e comparar com baseline normal.
- Bloqueadores: perda/duplicação de save/itens, softlock, caminho/recursos impossíveis, recompensa repetível indevidamente, perda de progresso permanente, proteção excedendo teto, regressão grave, ausência de aceite, falha de build/teste crítico.

## 7. Pendências de parametrização

**Risco de esgotamento de recursos finitos (revisão documental):** garantir a quantidade inicial gerada não basta se o jogador consumir materiais em receitas opcionais, perder carga ao morrer ou descartar itens. Antes de concluir alpha.3, definir e aprovar uma política de recuperação que não conceda Essências sem pagamento, não destrua o legado e torne possível progredir após esgotamento real de insumos obrigatórios. Não há mecanismo específico aprovado nesta revisão; não implementar uma solução nova por inferência. Cobrir morte/descarte/consumo e ausência das estruturas opcionais nos testes do santuário. A garantia de recursos iniciais também precisa contemplar os custos do caminho obrigatório de equipamentos e processamento, não apenas o pagamento final.

Pesos de itens novos; durações de receitas, vida de blocos e DPS final, probabilidades e dimensões das estruturas, frequência/dano/cooldown de riscos, custo de medidores, duração/alcance da bússola aprimorada, valores e pré-requisitos completos da árvore. PROGRESSION registra referências iniciais; WORLD_GENERATION registra critérios sem fixar distribuição ainda não testada. A decisão de não estabelecer duração-alvo continua válida.

## 8. Definição de concluído
Após alpha.4, todas as funcionalidades aprovadas (incluindo relatório) implementadas e documentadas como vigentes, testes e aceites registrados em relatório da versão; alterações de balanceamento e escopo aprovadas e rastreadas; build e versão coerentes; Git revisado e release marcada somente após aceite. Até então, esta página é especificação-alvo.

