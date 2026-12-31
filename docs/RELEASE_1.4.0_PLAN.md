# Release 1.4.0 — Plano de produção

**Projeto:** Deep Miner  
**Versão-alvo:** 1.4.0  
**Estado:** plano histórico; fases 1–4 e 6 implementadas nas alphas.1–2, fase 5 adiada; fase 7 com fechamento aprovado em 31/12/2026 (ver RELEASE_1.4.0.md). Regras vigentes em ADR 017, changelog, Game Design e Progression.  
**Baseline histórica de planejamento:** 1.3.0 (apresentação), posteriormente implementada nas alphas.1–3, aceita e consolidada na 1.4.0.  
**Tecnologia:** Godot 4.8 + GDScript tipado.

> Este plano era o da 1.3.0 e passou para a 1.4.0 (decisão 014). A base de inventário e HUD é entregue antes, na 1.3.0; aqui ficam as telas de depósito e forja. Precisa de auditoria técnica antes da implementação.
>
> Este documento conserva o planejamento original; não usar como descrição executável atual. ADR 017 e changelog substituem propostas de receita, combustível, elevador, cancelamento, produção offline, etc. A fase 5 foi adiada e seus critérios não são bloqueadores da linha atual. Evidências de fechamento e pendências residuais estão em RELEASE_1.4.0.md e ROADMAP.md.

## 1. Objetivo da release

A 1.4.0 amplia a exploração vertical e transforma a base em um centro de produção. O jogador poderá alcançar uma nova região, **Golden**, localizada no novo limite profundo disponível, coletar ouro como material de fabricação, processar minérios em até três forjas e enfrentar perigos ambientais anunciados. Estruturas serão descobertas raras e terão recompensas mistas.

A atualização deve aumentar variedade e profundidade sistêmica sem transformar Deep Miner em um jogo centrado em combate. Inimigos convencionais, chefes e combate completo não fazem parte desta release.

## 2. Decisões aprovadas

| ID | Decisão | Estado |
|---|---|---|
| D13-01 | Adicionar a região Golden como a região mais profunda disponível na 1.4.0. | Aprovada |
| D13-02 | Expandir a profundidade máxima da mina para acomodar a nova região. | Aprovada |
| D13-03 | Ouro terá função principal de fabricação (craft), não apenas venda. | Aprovada |
| D13-04 | Forjas executam processos temporizados. | Aprovada |
| D13-05 | Combustível será opcional; não é requisito universal para iniciar uma receita. | Aprovada |
| D13-06 | O jogador começa com uma forja e desbloqueia até duas adicionais por melhorias. | Aprovada |
| D13-07 | Limite máximo de três forjas independentes; cada uma processa uma receita por vez. | Aprovada |
| D13-08 | As forjas usam o armazenamento central como fonte e destino dos materiais. | Aprovada |
| D13-09 | Perigos ambientais devem ser anunciados antes de causar dano ou alterar o terreno. | Aprovada |
| D13-10 | Recompensas de estruturas são mistas: componente principal garantido e extras variáveis. | Aprovada |
| D13-11 | Estruturas serão muito raras e algumas terão distribuição exclusiva por região. | Aprovada |
| D13-12 | Cristais de buff e dinamites podem aparecer em Golden com frequência muito inferior à de suas fontes regulares. | Aprovada |
| D13-13 | Unificar o planejamento de forja e evolução da base em uma única fase. | Aprovada |

## 3. Escopo incluído

### 3.1 Fundação de itens e catálogo

- Expandir o `ItemCatalog` existente; não criar um catálogo paralelo.
- Manter IDs estáveis e únicos para todos os itens.
- Organizar categorias: minérios, combustíveis, materiais processados, materiais recuperados, consumíveis, equipamentos e componentes.
- Separar dados estáticos (`ItemDefinition`/`Resource`) de quantidades e estado do inventário.
- Definições devem comportar nome, ícone, descrição, categoria, peso, valor quando aplicável e propriedades específicas validadas.
- Itens novos previstos: ouro bruto/minério de ouro, lingotes de ouro, lingotes de ferro e cobre caso ainda não existam, aço e componentes que tenham receita aprovada.
- Evitar criar itens sem uso definido na própria release ou em uma progressão futura documentada.

**Aceite:** catálogo valida IDs duplicados, referências ausentes e propriedades inválidas; inventário, drops, loja, armazenamento e save resolvem itens pelo mesmo ID; itens antigos continuam carregando após migração.

### 3.2 Base, armazenamento central e produção

A base passa a oferecer um depósito central consumido pelas estações de produção. O depósito é a autoridade sobre quantidades protegidas; as estações não mantêm cópias independentes dos estoques.

**Forjas**
- Uma forja inicial disponível; duas adicionais são desbloqueadas por melhorias permanentes.
- Máximo de três forjas ativas por campanha.
- Cada forja executa um processo por vez. Não incluir fila automática nesta release.
- O jogador escolhe uma receita, confirma os materiais e inicia o processo.
- Materiais de entrada são debitados atomicamente no início; o produto fica reservado/registrado como resultado pendente e é creditado uma única vez ao concluir/retirar.
- O processo continua enquanto o jogador usa outras telas e deve sobreviver ao fechamento e carregamento do jogo.
- Combustível é opcional: receitas podem declarar consumo de combustível ou não. Quando aplicável, o combustível é debitado de forma explícita e validada. Não implementar bônus de aceleração por combustível sem aprovação posterior.
- A interface deve mostrar estado: disponível, processando, concluído ou bloqueado por dados/materiais.
- Cancelamento, se implementado, deve ter regra explícita de reembolso; não permitir duplicação por cancelar/recarregar. Preferência de escopo: não oferecer cancelamento após início na 1.4.0, salvo necessidade técnica.

**Receitas iniciais previstas**

| Receita | Entradas | Saída | Observação |
|---|---|---|---|
| Fundir cobre | Minério de cobre | Lingote de cobre | Proporção e tempo pendentes de balanceamento |
| Fundir ferro | Minério de ferro | Lingote de ferro | Proporção e tempo pendentes de balanceamento |
| Fundir ouro | Minério de ouro | Lingote de ouro | Ouro é material de fabricação |
| Produzir aço | Lingote de ferro + carvão | Aço | Receita inicial proposta; confirmar custos e proporção no balanceamento |

A liga de cobre e ferro fica fora do escopo obrigatório até existir aplicação concreta. A lista de receitas pode ser reduzida se a auditoria do catálogo mostrar que lingotes já existem ou que determinada cadeia não agrega gameplay.

**Aceite:** no máximo uma produção por forja; nenhuma receita inicia sem materiais; recursos são debitados uma vez; resultado é concedido uma vez; processos simultâneos em forjas distintas não compartilham estado; salvar/carregar não pausa indevidamente, reinicia nem duplica processos; três forjas respeitam o limite e desbloqueios.

### 3.3 Expansão vertical e Golden

- Aumentar a profundidade máxima da mina e reservar a faixa mais profunda para Golden.
- Golden deve ser alcançável por exploração física contínua a partir das regiões anteriores; não deve substituir ou apagar regiões existentes.
- A expansão deve preservar a identidade e a distribuição funcional dos recursos das regiões anteriores.
- Definir os limites exatos de profundidade após auditar dimensões atuais, chunks, coordenadas e desempenho. Não fixar um número arbitrário neste documento.
- Golden terá identidade visual própria, com veios dourados, cavernas profundas e geologia reconhecível.
- Ouro é o recurso principal. Cobre, ferro e quartzo podem ocorrer em menor presença, conforme a necessidade de continuidade de recursos.
- Cristais de buff e dinamites podem aparecer como achados raros; suas chances devem ser substancialmente menores que nas regiões/fontes regulares. A nova região não pode se tornar o método dominante de farm desses consumíveis.
- Blocos de Golden podem exigir maior resistência/ferramenta, mas a regra deve ser comunicada visualmente e não pode criar bloqueio sem ferramenta obtenível.
- A geração deve ser determinística por seed, versão do gerador e parâmetros, conforme `WORLD_GENERATION.md`.

**Aceite:** Golden aparece abaixo de todas as regiões atuais; existe caminho válido até ela; não há softlock por requisito de ferramenta/recurso; a expansão mantém carregamento por chunks; recursos e estruturas mantêm posições/estados corretos ao descarregar e recarregar chunks; desempenho é medido em mapas representativos.

### 3.4 Estruturas raras e recompensas

Famílias candidatas:
- **Abandonadas:** postos de mineração ou instalações antigas, com materiais recuperados e suprimentos.
- **Tesouro:** depósitos escondidos e cofres, com ouro e materiais especiais.
- **Desafio:** salas com armadilhas ou acesso condicionado, com recompensa mais valiosa.

As famílias são uma direção de conteúdo, não uma exigência de implementar todas se a produção ficar excessiva. Algumas estruturas serão exclusivas de regiões específicas; a tabela de elegibilidade por região deve ser explícita.

**Regras:**
- Frequência muito baixa, controlada por parâmetros de geração.
- Distância mínima entre estruturas e limite por região/faixa de profundidade.
- Recompensa mista: ao menos uma recompensa principal garantida e uma ou mais recompensas secundárias sorteadas por tabela.
- Saque de uma estrutura é persistente e não reaparece ao recarregar o chunk ou o save.
- Estruturas não podem obstruir rotas obrigatórias, nascer em espaço inválido ou criar softlock.
- Estruturas podem se repetir, mas a geração deve aplicar limites para preservar raridade. Unicidade global por seed não é requisito nesta release.

**Aceite:** testes em múltiplas seeds confirmam raridade e espaçamento; distribuição regional é respeitada; recompensas principais sempre aparecem; extras respeitam chances e quantidades; saque não duplica; estruturas permanecem acessíveis.

### 3.5 Perigos ambientais anunciados

Prioridade de implementação:
1. Desmoronamento de teto/parede.
2. Terreno instável que cede após aviso ou condição legível.
3. Armadilhas ambientais adicionais, apenas se os dois primeiros sistemas estiverem estáveis.

**Contrato de perigo:**
- Estado de preparação/aviso identificável visualmente e, quando apropriado, por áudio.
- Janela de reação antes do efeito.
- Resolução explícita: dano, alteração de blocos ou ambos.
- Área afetada e momento do efeito devem ser legíveis; não causar dano sem aviso prévio válido.
- O jogador deve ter uma resposta possível (sair da área, alcançar posição segura ou evitar o gatilho).
- Geração deve evitar situações inevitáveis, como ativação imediatamente sobre o jogador, bloqueio de rota única ou dano inevitável ao entrar em um chunk.
- Evitar cadeia infinita de desmoronamentos e custo excessivo de atualização de chunks.

Não implementar inimigos convencionais, combate completo ou chefes nesta release.

**Aceite:** testes de telegraph, janela de reação, dano, colisão e alteração do terreno; nenhum perigo é ativado sem fase de aviso; geração em várias seeds não produz softlocks nem dano inevitável de entrada.

### 3.6 Interface e HUD

- Reutilizar o inventário e a HUD entregues na 1.3.0, acrescentando as categorias novas.
- Buffs ativos e alertas de perigo aparecem de forma contextual e temporária.
- Não exibir permanentemente todos os recursos coletados; detalhes completos ficam no inventário.
- Telas de armazenamento e forja devem apresentar saldos do depósito central, receitas, requisitos, estado do processo e resultado.
- UI apenas apresenta estado e envia comandos; não concede itens, altera saldos ou controla timers como autoridade.
- Manter leitura clara em resolução e escala de pixel art usadas pelo projeto.

**Aceite:** todas as novas categorias e receitas podem ser consultadas; alertas não encobrem informações essenciais; estados da forja e depósito refletem o domínio; navegação e escala são verificadas em resolução-alvo.

## 4. Fora do escopo

- Inimigos convencionais, chefes e combate completo.
- Mais de uma nova região.
- Elevadores e novos pontos de retorno, salvo decisão posterior.
- Sistema amplo de missões/quests.
- Árvore extensa de crafting ou dezenas de receitas sem função.
- Liga metálica cobre-ferro sem aplicação definida.
- Fila de produção por forja.
- Aceleração de produção por combustível.
- Mundo infinito.
- Reescrita completa dos sistemas de inventário, chunks ou geração se a expansão incremental for suficiente.

## 5. Fases de produção e dependências

### Fase 1 — Fundação de itens
- Auditar `ItemCatalog`, `ItemDefinition`, categorias, pesos e IDs atuais.
- Definir itens novos e referências de receita.
- Validar compatibilidade de save e dados antigos.
- **Saída:** catálogo validado e lista de conteúdo aprovada.

### Fase 2 — Base e produção
- Consolidar depósito central como fonte única de recursos protegidos.
- Implementar estado de forja e até três instâncias desbloqueáveis.
- Implementar receitas, timers independentes, combustível opcional e persistência.
- Integrar UI de forja e armazenamento.
- **Saída:** produção confiável em uma, duas e três forjas; testes de save e transação aprovados.

### Fase 3 — Expansão vertical e Golden
- Auditar dimensões e gerador atuais.
- Expandir profundidade, parâmetros e limites de chunks.
- Criar identidade visual, depósitos de ouro e distribuição de recursos/consumíveis.
- **Saída:** Golden explorável e determinística, sem quebrar regiões anteriores.

### Fase 4 — Estruturas e recompensas
- Definir famílias, elegibilidade regional e limites de frequência.
- Implementar colocação, interação, tabelas de recompensa e persistência de saque.
- **Saída:** estruturas raras acessíveis, recompensas mistas e sem duplicação.

### Fase 5 — Perigos ambientais
- Implementar desmoronamento e terreno instável com telegraph.
- Adicionar armadilhas adicionais apenas se couberem sem comprometer estabilidade.
- **Saída:** perigos legíveis, evitáveis e testados com geração procedural.

### Fase 6 — Interface e integração
- Organizar inventário, HUD, armazenamento e forja.
- Revisar hierarquia visual e feedback de eventos.
- **Saída:** todos os sistemas acessíveis e compreensíveis sem sobrecarregar o HUD.

### Fase 7 — Balanceamento, auditoria e release
- Balancear ouro, receitas, tempos, combustível, upgrades, raridade de estruturas e perigos.
- Executar testes unitários, integração, regressão, migração e sessões manuais.
- Medir desempenho em mapas expandidos e chunks.
- Atualizar changelog e documentação com o que realmente foi entregue.
- **Saída:** build validada, relatório de testes, saves compatíveis ou migração documentada e nenhuma pendência crítica aberta.

## 6. Requisitos transversais de arquitetura

- Reutilizar módulos `Data`, `Economy`, `Progression`, `World`, `Generation`, `Structures` e `UI` definidos em `ARCHITECTURE.md`.
- Se necessário, adicionar um domínio `Production`/`Forge` para regras de receita, temporização e estado de produção; não colocar lógica de produção na cena da UI.
- `Economy` continua autoridade sobre transações e quantidades. O sistema de produção solicita débitos/créditos atômicos.
- `Progression` controla desbloqueio de forjas e registra níveis/IDs de upgrades.
- `World` mantém estado de blocos, regiões e estruturas; `Generation` determina o estado inicial de forma determinística.
- Perigos em runtime devem ter estado próprio e contrato de evento; a geração só posiciona/configura instâncias, não executa dano.
- Definições de receita, perigos, estruturas e recompensas devem ser dados tipados e validados, evitando tabelas duplicadas em scripts de UI.
- Persistência serializa IDs, estados e tempos/deltas necessários, nunca referências de nós ou recursos de cena.

## 7. Persistência, saves e versionamento

A implementação deve primeiro inspecionar o schema real em uso na build 1.3.0 (em 1.2.0-alpha.12 é o schema 4). Não assumir que o schema descrito em documentos antigos ainda corresponde ao código atual.

Dados que precisam persistir:
- Itens e quantidades do armazenamento central.
- Níveis/desbloqueios das três forjas.
- Estado de cada processo: receita, estado, instante de início/tempo restante e resultado pendente, usando uma representação robusta para reinício do jogo.
- Estado de saque das estruturas persistentes.
- Versão do gerador e dados necessários para preservar chunks/regiões existentes, conforme arquitetura atual.

Regras:
- Criar migração explícita e testada a partir do schema efetivamente entregue na 1.3.0.
- Migração deve ser idempotente, validada e com backup conforme o `SaveService` existente.
- Não duplicar entrada ou saída de forja após salvar, carregar, concluir ou interagir repetidamente.
- Se a expansão do gerador exigir nova versão, incrementar a versão do gerador e documentar o comportamento para mundos existentes. Não regenerar silenciosamente regiões já exploradas.
- Se um mundo antigo não puder receber Golden de forma segura, definir uma política explícita (compatibilidade, migração controlada ou novo mundo), antes da implementação.

## 8. Plano de testes e critérios de release

### Testes unitários
- Catálogo: IDs, categorias, pesos, receitas e referências inválidas.
- Economia: débito/crédito atômico e prevenção de saldo negativo.
- Forja: temporização, combustível opcional, limite de três, desbloqueios e conclusão única.
- Save: migração, estado de processos, resultado pendente e recuperação após reinício.
- Geração: Golden na faixa profunda, distribuição de ouro, raridade e elegibilidade regional.
- Estruturas: espaçamento, acesso, recompensa garantida, extras aleatórios e saque persistente.
- Perigos: telegraph, janela de reação, dano e prevenção de softlock.

### Testes de integração/manual
- Retornar de uma expedição e processar materiais no depósito central.
- Iniciar processos em até três forjas e alternar entre telas/expedições.
- Fechar e reabrir o jogo durante processos.
- Alcançar Golden por rotas geradas com seeds diferentes.
- Encontrar estruturas sem que elas sejam frequentes demais ou inacessíveis.
- Observar e evitar perigos em situações normais e em chunks recém-carregados.
- Verificar inventário/HUD em diferentes estados de carga, buff e alerta.
- Medir desempenho em profundidade expandida.

### Bloqueadores de release
- Perda ou duplicação de itens em depósito, forja, recompensa ou migração.
- Processo de forja reiniciado, concluído duas vezes ou perdido após load.
- Golden inacessível, desconectada ou com softlock.
- Estrutura/recompensa duplicada ou saque que reaparece indevidamente.
- Perigo sem aviso, inevitável ou capaz de bloquear a progressão.
- Regressão grave no carregamento por chunks, save, mineração ou retorno à base.
- Build ou testes essenciais falhando.

## 9. Parâmetros ainda pendentes de balanceamento

Não são decisões finais: profundidade exata e dimensão de Golden; densidade e quantidade de ouro; resistência dos blocos; proporções de fundição; custo e tempo de receitas; consumo e disponibilidade de carvão; custo de desbloqueio da segunda/terceira forja; duração dos processos; chances e limites de estruturas; tabelas de recompensas; frequência de consumíveis em Golden; dano e tempos de aviso dos perigos.

Esses valores devem ser configuráveis por dados e aprovados após testes. Não inserir números arbitrários como constantes espalhadas pelo código.

## 10. Definição de concluído

A 1.4.0 só pode ser declarada concluída quando as fases incluídas estiverem integradas, os critérios de aceite forem validados, a migração de save estiver testada, a build tiver sido executada, os testes essenciais estiverem aprovados e o changelog refletir apenas o que foi realmente entregue. Planejamento aprovado não equivale a implementação concluída.
