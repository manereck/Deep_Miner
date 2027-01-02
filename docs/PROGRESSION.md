# Progression — Deep Miner

**Versão 1.5.0-alpha.1** — Os recursos de melhorias, itens e receitas definem os valores em uso. A seção 6 inclui também referências para as próximas alphas.

## 1. Economia e morte

Mochila por peso, depósito protegido automático ao retornar. Capacidade inicial 100; melhorias do ciclo (persistentes na 1.4.0, resetadas pelo Rebirth planejado, salvo heranças). Cada item tem peso configurado; coleta de drop inteiro ou nenhuma. Cristais portáteis contam peso, mas ativam na hora quando não cabem. Não há venda implementada: os materiais pagam melhorias e receitas.

Sem amuleto, a derrota consome toda a carga. O jogo arredonda a quantidade preservada para baixo por recurso. Ela fica na mochila e o depósito e as melhorias permanecem intactos. Cristais portáteis e buffs são perdidos. A chave retorna ao lugar.

Dano por queda: 0 até 5 blocos, 12 por bloco inteiro adicional; sem proteção, vida cheia é perdida a partir de 14 blocos. Botas e cristal de impulso reduzem dano. Capacete reduz dano recebido de dinamites em 50%.

## 2. Equipamentos e custos atuais

| Melhoria | Níveis/efeitos (base → upgrades) | Custos sucessivos |
|---|---|---|
| Picareta | dano/s 4 → 7 → 11 → 16 | 8 lingotes de cobre; 9 de ferro; 10 aços |
| Mochila | 100 → 150 → 225 → 325 → 450 | 10 lingotes de cobre; 6 de ferro; 12 de ferro; 12 de ouro |
| Botas | dano de queda 100% → 75% → 50% | 6 lingotes de ferro; 4 de ouro |
| Amuleto | retenção de 0% → 15% → 30% → 45% | 30 quartzos, 60 quartzos e 6 lingotes de ouro |
| Amuleto de obsidiana | 60% no nível 4, disponível apenas para testes até a alpha.2 | 10 obsidianas e 4 lingotes de ouro |
| Instrumentos | profundidade → horizontal → região | 5 lingotes de cobre, 5 de ferro e 5 de ouro |
| Lampião | alcance 5 → 7 → 9 tiles | 10 lingotes de cobre + 10 carvões; 6 lingotes de ferro + 20 carvões |
| Luvas | 0 → 1 → 2 cristais portáteis | 20 quartzos; 4 lingotes de ouro |
| Capacete | dano de explosão 100% → 50% | 15 sucatas |
| Visor | altura mínima vista 180 → 225 → 300 pixels | 5 lingotes de cobre + 10 de ferro + 25 sucatas; 5 aços + 10 lingotes de ouro + 50 sucatas |
| Forja extra | 1 → 2 → 3 estações | 5 aços; 5 lingotes de ouro |
| Elevador | quebrado → reparado (persistente na 1.4.0) | 20 carvões + 10 lingotes de cobre + 10 de ferro + 5 de ouro; descoberta prévia |
| Rádio de cristal | aviso da forja só na base → na mina toda | 15 quartzos + 10 sucatas |

Picareta de cobre permite minerar ferro; picareta de ferro permite minerar ouro; aço acelera a mineração. A rocha comum de Golden não exige picareta especial. A luz melhorada revela um bloco dentro das paredes. Visor não aumenta a luz.

## 3. Recursos (peso por unidade)

| Recurso | Peso |
|---|---:|
| Carvão | 2 |
| Quartzo | 2 |
| Cobre bruto | 4 |
| Ferro bruto | 7 |
| Ouro bruto | 8 |
| Sucata | 3 |
| Lingote de cobre | 6 |
| Lingote de ferro | 10 |
| Lingote de ouro | 12 |
| Aço | 12 |

Carvão, cobre, ferro e sucata têm blocos ricos (8% com 3 unidades, provisório); quartzo tem 2–4 unidades. Quantidades por depósito são determinadas pela seed e célula. Cristais de Mineração e Impulso duram 30 s; o mesmo tipo renova e tipos diferentes podem coexistir. Peso de cristal portátil 3, sem redução por upgrade. Mineração ×1,6; Impulso: movimento ×1,3, altura de pulo ×1,35 e dano de queda ×0,5.

## 4. Produção

| Receita | Entrada | Duração por unidade | Com carvão |
|---|---|---:|---:|
| Cobre | 2 cobres brutos | 5 s | 3,33 s |
| Ferro | 2 ferros brutos | 8 s | 5,33 s |
| Ouro | 2 ouros brutos | 12 s | 8 s |
| Aço | 2 lingotes de ferro | 15 s | 10 s |
| Bússola | 2 lingotes de ouro | instantânea | não aplicável |

Carvão opcional: um por unidade, tempo reduzido a 2/3. Pode ser adicionado durante o processo; mantém o progresso proporcional da unidade atual. Cancelar deixa a unidade atual terminar, devolvendo insumos e combustível das demais. Produto pronto vai direto ao depósito. Uma receita por forja; quantidade selecionável, sem fila. Produção avança somente enquanto o jogo está aberto (inclusive menus e expedição); estado preservado no save. A bússola tem uso único.

Loja e receitas desbloqueiam sua exibição por descoberta dos materiais; conhecer minério conta para seu lingote. Não voltar a ocultar após morte.

## 5. Acompanhamento de balanceamento futuro

- Tempo e expedições até primeira picareta, mochila e primeira chegada a Golden.
- Frequência de retornos, enchimento da mochila e mortes por causa.
- Tempo efetivamente esperando na forja e produção simultânea durante exploração.
- Utilidade de carvão, duas/três forjas e rádio.
- Ganhos com Golden e cofre versus custo de acesso/retorno, custo total de equipamentos.
- Efeito do elevador sobre exploração e variedade; testar antes/depois de consertar.
- Comparar runs com versão, seed, tempo jogado, condições iniciais e modo normal equivalentes; não fixar novos valores antes da aprovação.

Histórico da 1.1/1.2: consulte o [índice histórico](HISTORY.md), changelog e decisões 005–017. Não aplicar custos antigos em minério bruto nem regras antigas de perda de metade.

## 6. Progressão-alvo 1.5.0 — referências para balanceamento

Na alpha.1, os instrumentos e a retenção do amuleto seguem a seção 2. As outras receitas e os bônus ancestrais são propostas para as etapas seguintes do [plano](releases/RELEASE_1.5.0_PLAN.md).

### 6.1. Equipamentos, produção e receitas

Todos os metais na tabela são lingotes, salvo minério explicitamente bruto.

| Melhoria/receita | Efeito ou resultado | Custo inicial |
|---|---|---|
| Forja avançada global | todas as atuais e futuras, máximo 3 | 10 aços + 6 ouros |
| Tungstênio | 1 lingote | 2 minérios brutos de tungstênio |
| Aço Tungstênio | 1 lingote da liga | 1 tungstênio + 1 aço |
| Picareta Tungstênio | 24 DPS, permite materiais ancestrais | 8 tungstênios |
| Picareta Aço Tungstênio | 34 DPS, opcional | 10 ligas |
| Botas vulcânicas | redução de contato com lava sugerida 60% | 8 obsidianas + 4 aços |
| Traje térmico | redução de dano de vapor sugerida 70% | 12 obsidianas + 6 tungstênios |
| Amuleto de obsidiana | 60% de retenção | 10 obsidianas + 4 ouros |
| Mochila vulcânica | 450 → 600, exige predecessor | 8 obsidianas + 8 tungstênios |
| Iluminação ancestral | nível adicional opcional; alcance a testar | 4 cristais ancestrais + 4 tungstênios |
| Bússola aprimorada (sugestão) | uma melhoria; todas as estruturas novas e alvos válidos existentes | 4 ouros + 3 tungstênios |
| Terminal Golden | produção remota, sem depósito | 6 cobres + 4 aços + 3 ouros |
| Elevador Forgotten | transporte, descoberta prévia | 10 aços + 6 tungstênios + 12 obsidianas + 20 pedras ancestrais |
| Terminal Forgotten | produção remota, sem depósito | 4 tungstênios + 12 pedras ancestrais + 2 cristais ancestrais |
| Medidor de profundidade | primeiro instrumento, em blocos desde a superfície | 5 lingotes de cobre (teste) |
| Medidor horizontal | exige anterior, zero na base, negativo à esquerda e positivo à direita | 5 lingotes de ferro (teste) |
| Identificador regional | exige anterior, mostra o nome da região na HUD | 5 lingotes de ouro |

Proteções térmicas não são imunidade nem exigem barra térmica; preservar efeitos existentes das botas nos níveis anteriores. Revisar se botas vulcânicas serão extensão cumulativa do nível anterior ao implementar. Amuletos: 15%, 30%, 45%, 60% de **retenção** (perdas correspondentes 85%, 70%, 55%, 40%); sem amuleto 0% de retenção. Teto total de retenção 80%. Carvão continua opcional; novas receitas devem ser mais demoradas, tempos a medir. Loja respeita descoberta e pré-requisitos. Pesos/resistências exatas novos ainda pendentes. Tungstênio é minerável com aço, materiais ancestrais com tungstênio; obsidiana acessível antes da proteção.

### 6.2. Custo do santuário e recompensa
15 lingotes de cobre, 16 aços, 12 lingotes de ouro, 30 obsidianas e 10 cristais ancestrais (equivalentes a pelo menos 30 cobres brutos, 64 ferros brutos, 24 ouros brutos antes dos demais gastos). Custo fixo do Santuário I. Recompensa 5 base + até 12 por conquistas; tabela de conquistas e fluxo no [plano de release](releases/RELEASE_1.5.0_PLAN.md#33-conquistas).

### 6.3. Árvore ancestral — nó inicial, níveis candidatos e custos

Custos iniciais aprovados como referência, em Essências; níveis/efeitos são propostas para as alphas (não todos aprovados independentemente). Escalonamento sugerido para nó simples de 5 níveis: 2/4/7/11/16 caso custo inicial 2; definir tabela explícita por nó. Dependências superiores exigem predecessores. Revelação progressiva.

| Ramo | Nó | Níveis / efeito inicial candidato | Custo inicial |
|---|---|---|---:|
| Mineração | Força ancestral | 5, +5% DPS/nível | 2 |
| Mineração | Alcance estendido | 3, +1 tile/nível | 4 |
| Mineração | Extração eficiente | 5, +5 pontos percentuais de chance extra/nível | 3 |
| Mineração | Mineração múltipla | 2, até 2 e 3 blocos, validação por bloco | 25 / 50 |
| Exploração | Mundo abundante | 5, +10% abundância relativa/nível; limitar | 3 |
| Exploração | Veios ricos | 3, chance de depósitos ricos | a definir |
| Exploração | Descobridor ancestral | 3, chance de estruturas | 4 |
| Exploração | Sorte subterrânea | 3, recompensas especiais | a definir |
| Exploração | Visão subterrânea | 3, iluminação | a definir |
| Preparação | Ferramentas herdadas | 3, cobre → ferro → aço | 3 / 6 / 12 |
| Preparação | Mochila herdada | 2, níveis iniciais | 4 |
| Preparação | Iluminação herdada | 2, níveis iniciais | a definir |
| Preparação | Instrumentos herdados | 3, medidores em sequência | a definir |
| Preparação | Infraestrutura herdada | 2, estações de forja | a definir |
| Preparação | Transporte herdado | Golden restaurado | a definir |
| Sobrevivência | Vitalidade | 5, +5% vida/nível | 2 |
| Sobrevivência | Queda amortecida | 3, -10% dano/nível | 2 |
| Sobrevivência | Agilidade | 3, +5% velocidade/nível | a definir |
| Sobrevivência | Impulso | 3, altura de salto | a definir |
| Sobrevivência | Resistência ambiental | 3, reduzir dano regional | a definir |
| Sobrevivência | Proteção ancestral | 3, +5 p.p. de retenção/nível, máximo total 80% | a definir |
| Produção | Metalurgia | 5, -5% tempo/nível | 3 |
| Produção | Combustível eficiente | 3, melhorar carvão | a definir |
| Produção | Negociação | 3, desconto em custos materiais (não há dinheiro/venda implementados) | a definir |
| Produção | Fabricação eficiente | 3, economia de ingredientes, sem duplicação | a definir |
| Produção | Produção avançada | 1, processamento em lote; detalhar relação com quantidade atual | a definir |

Não há compromisso de terminar todos os níveis antes de testar os primeiros. Os cinco ramos, compras exclusivas no Rebirth, não redistribuição, saldo acumulado e heranças com histórico são decisões aprovadas. Preços, pré-requisitos e limites finais devem ficar configuráveis, com IDs estáveis; nunca reduzir preço gerando recurso/receita negativa. Não criar dinheiro como sistema separado neste escopo.

### 6.4. Métricas adicionais
Usar os registros aprovados no [plano 1.5.0](releases/RELEASE_1.5.0_PLAN.md#35-estatísticas-e-relatório-escopo-aprovado) para balancear sem fixar duração-alvo. Métricas de decisão:
- Progressão: duração e expedições por ciclo, tempos até regiões, ferramentas/proteções, mochila 600, elevadores e santuário; comparar recordes e curvas entre ciclos.
- Economia: taxa de blocos/recursos por minuto ativo de mineração, distribuição por região, consumo real em receitas e melhorias, perda por morte, descarte e pagamento; comparar recursos gerados, coletados e usados sem confundir transferências entre mochila e depósito com geração.
- Sobrevivência e exploração: dano e mitigação por perigo/equipamento, mortes por região, descobertas únicas e raridade de estruturas, uso da bússola e dos medidores.
- Produção: utilização das forjas, duração por receita, combustível, simultaneidade, metalurgia e terminais, viagens por elevador.
- Legado: Essências base e bônus por conquista, gastos e saldo, popularidade dos ramos, ordem de compras e heranças, eficiência antes/depois; conquista opcional ausente não conta como falha obrigatória do ciclo.
Comparar modo, versão, seed/configuração e estado de legado equivalentes quando avaliar causalidade; diferenças entre jogadores e seeds não provam efeito isolado de um upgrade. Não usar estatísticas agregadas como requisitos de compra/recompensa. Coleta nas alphas.1–3, relatório consolidado na alpha.4; betas de validação, correções e balanceamento.
