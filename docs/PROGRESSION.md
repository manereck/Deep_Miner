# Progression — Deep Miner

**Baseline:** 1.4.0; valores atuais em `resources/upgrades/`, `resources/items/`, `resources/recipes/` e ADR 017. Aceitos para esta release pelo responsável; ajustes futuros exigem evidências e aprovação.

## 1. Economia e morte

Mochila por peso, depósito protegido automático ao retornar. Capacidade inicial 100; melhorias permanentes. Cada item tem peso configurado; coleta de drop inteiro ou nenhuma. Cristais portáteis contam peso, mas ativam na hora quando não cabem. Não há venda implementada: os materiais pagam melhorias e receitas.

Derrota perde 100% de cada recurso carregado sem amuleto; níveis de amuleto reduzem perda a 75%, 50% e 25%, arredondada para cima. Recursos preservados ficam na mochila no renascimento; depósito anterior e melhorias não são afetados. Cristais portáteis e buffs são perdidos; a chave retorna ao lugar.

Dano por queda: 0 até 5 blocos, 12 por bloco inteiro adicional; sem proteção, vida cheia é perdida a partir de 14 blocos. Botas e cristal de impulso reduzem dano. Capacete reduz dano recebido de dinamites em 50%.

## 2. Equipamentos e custos atuais

| Melhoria | Níveis/efeitos (base → upgrades) | Custos sucessivos |
|---|---|---|
| Picareta | dano/s 4 → 7 → 11 → 16 | 8 lingotes de cobre; 9 de ferro; 10 aços |
| Mochila | 100 → 150 → 225 → 325 → 450 | 10 lingotes de cobre; 6 de ferro; 12 de ferro; 12 de ouro |
| Botas | dano de queda 100% → 75% → 50% | 6 lingotes de ferro; 4 de ouro |
| Amuleto | carga perdida 100% → 75% → 50% → 25% | 30 quartzos; 60 quartzos; 6 lingotes de ouro |
| Lampião | alcance 5 → 7 → 9 tiles | 10 lingotes de cobre + 10 carvões; 6 lingotes de ferro + 20 carvões |
| Luvas | 0 → 1 → 2 cristais portáteis | 20 quartzos; 4 lingotes de ouro |
| Capacete | dano de explosão 100% → 50% | 15 sucatas |
| Visor | altura mínima vista 180 → 225 → 300 pixels | 5 lingotes de cobre + 10 de ferro + 25 sucatas; 5 aços + 10 lingotes de ouro + 50 sucatas |
| Forja extra | 1 → 2 → 3 estações | 5 aços; 5 lingotes de ouro |
| Elevador | quebrado → reparado permanente | 20 carvões + 10 lingotes de cobre + 10 de ferro + 5 de ouro; descoberta prévia |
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

Histórico da 1.1/1.2: consulte os planos correspondentes, changelog e decisões 005–017. Não aplicar custos antigos em minério bruto nem regras antigas de perda de metade.
