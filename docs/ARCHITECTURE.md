# Architecture — Deep Miner

**Versão em uso** — 1.5.0-alpha.1, gerador v13 e schema 6.
**Estado:** stack Godot 4.8 + GDScript tipado; contratos-alvo e implementação distinguidos.  
**Escopo:** arquitetura vigente; números em PROGRESSION.md e WORLD_GENERATION.md.

## 1. Objetivo

Manter o projeto modular, testável e fácil de modificar. Cada sistema deve ter uma responsabilidade explícita e expor contratos pequenos. Cenas cuidam da composição e apresentação; regras de jogo ficam em scripts independentes da cena sempre que possível; dados configuráveis ficam em `Resource`s tipados.

## 2. Tecnologia aprovada

- **Engine:** Godot 4.8.
- **Linguagem principal:** GDScript tipado.
- **Projeto:** 2D, câmera lateral, pixel art.
- **Dados de conteúdo:** `Resource`s customizados e tipados (`class_name`), salvos como `.tres` quando forem dados autorais.
- **Persistência:** JSON versionado em `user://` para estado serializado da campanha/expedição e preferências. Recursos de conteúdo estático não são copiados para o save.
- **Testes:** lógica de domínio pura deve ser executável sem depender de cenas, nós, viewport ou entrada física. Testes automatizados ficam em `tests/`; integração com a árvore de cenas é coberta por testes de integração/manuais.

A decisão formal está em `decisions/002-technology-pending.md`, cujo nome histórico é mantido para não quebrar referências. O estado da ADR é **aprovada**.

## 3. Convenções técnicas

1. Usar tipagem explícita em variáveis, parâmetros, retornos e propriedades públicas. Evitar `Variant` quando o tipo real é conhecido.
2. Usar `class_name` apenas para tipos de domínio reutilizados; evitar registrar classes globais para scripts específicos de uma cena.
3. Representar definições de conteúdo com `Resource`s imutáveis em runtime sempre que possível. Ex.: `BlockDefinition`, `ItemDefinition` e `UpgradeDefinition`.
4. Separar definição (`Resource`) de estado mutável da instância. A resistência restante de um bloco no mapa não deve alterar o `.tres` compartilhado.
5. Manter cálculo de dano, drops, transações, progressão e validação de geração em funções/classes sem dependência de `Node`. Adaptadores de cena chamam essas funções.
6. Usar `Node`/`Node2D`/`CharacterBody2D` para comportamento ligado ao ciclo de vida, física, sinais e apresentação.
7. Usar sinais para notificar mudanças entre sistemas sem criar dependência circular. Sinais notificam; não substituem validação de regras.
8. Evitar acesso global a nós por caminhos frágeis. Injetar referências ou usar autoload somente para serviços transversais bem definidos.
9. Não usar `TileMap`/camadas de tile como fonte única dos dados de domínio. A representação visual deve poder ser reconstruída a partir do estado do mundo.
10. Manter geração determinística: mesma seed, versão do gerador e parâmetros devem produzir o mesmo resultado.

## 4. Estrutura de pastas vigente

```text
Deep_Miner/
├── assets/             # sprites, fontes, áudio e relatórios HTML
├── scenes/
│   ├── main/           # mine e test_room
│   └── player/
├── scripts/
│   ├── core/
│   ├── player/
│   ├── world/
│   ├── generation/
│   ├── mining/
│   ├── structures/
│   ├── economy/
│   ├── progression/
│   ├── data/
│   ├── consumables/
│   ├── visibility/
│   ├── production/
│   ├── ui/
│   ├── audio/
│   ├── stats/
│   └── dev/
├── resources/          # blocks, items, upgrades, recipes, consumables
├── tests/              # unit e integration
├── tools/              # geração de arte e som
├── docs/
└── project.godot
```

Cenas e scripts especializados podem ser criados sob demanda. UI e estruturas atuais são compostas principalmente por scripts; `scenes/ui/`, `scenes/structures/` e módulos de inimigos continuam destinos previstos, não pastas atuais. Não criar pastas vazias apenas para obedecer ao diagrama histórico.

## 5. Responsabilidades dos módulos

### Core
Inicialização, estado global da aplicação e coordenação do ciclo base → expedição → encerramento. Não implementa regras internas de mineração, economia ou geração.

### Player
Movimentação, física, vida, animação e emissão de comandos do personagem. Não decide drops, não altera diretamente inventário e não gera mundo.

### World
Estado do mundo ativo: blocos posicionados, regiões, coordenadas e instâncias de estruturas/inimigos. Mantém a representação de mundo e oferece operações controladas para consultar/substituir/remover elementos. Não decide como o conteúdo é gerado.

### Generation
Gera terreno, depósitos, cavernas e posicionamento inicial de estruturas/inimigos a partir de seed, versão e parâmetros. Valida conectividade e viabilidade. Não controla o personagem nem executa mineração durante o jogo.

### Mining
Resolve alvo, alcance, ferramenta, resistência, progresso e resultado da quebra. Solicita ao `World` a remoção/alteração do bloco e à `Economy` a concessão de drops. Não desenha HUD nem escolhe a disposição do mapa.

### Enemies (contrato futuro; não implementado)
Comportamento de inimigos durante a sessão: percepção, estados, movimento, dano e interação com o jogador. Definições estáticas (vida-base, dano, drops e cenas) ficam em `resources/enemies/`; cenas em `scenes/enemies/`; scripts em `scripts/enemies/`. A geração apenas posiciona inimigos; `Enemies` controla seu comportamento em runtime.

### Structures
Comportamento de estruturas interativas ou persistentes no mundo, como elevadores, lojas, postos e entradas de cavernas. Cenas em `scenes/structures/`, scripts em `scripts/structures/`. A geração escolhe posições e tipos; `Structures` implementa interação e efeitos. Uma loja solicita transações à `Economy`, sem possuir a lógica econômica.

### Economy
Inventário da expedição, recursos carregados/protegidos, limites de capacidade, compras, vendas e transações. É a autoridade para alterar saldos e quantidades.

### Progression
Melhorias do ciclo (persistentes na 1.4.0), desbloqueios e recordes; na 1.5.0, estado ancestral separado de estado do ciclo. Não depende de uma cena específica nem de elementos visuais.

### Data
Tipos e contratos de dados compartilhados, validação de definições e conversões de serialização. Definições concretas podem ser organizadas por categoria em `resources/`.

### UI
Apresenta estado e recebe comandos do jogador. Cenas em `scenes/ui/`; controladores e componentes em `scripts/ui/`. A UI não é dona de regras de mineração, economia, progressão ou persistência: envia intenções aos sistemas e apresenta os resultados.

### Consumables
`ConsumableDefinition`, catálogo e `CrystalBuffs`: efeitos, duração e restauração dos buffs; luvas/carga integram Economy e Progression.

### Visibility
`Visibility` calcula percepção em grade; `FogOfWar` guarda memória. `pixel_light.gdshader` desenha luz pixelada (substitui luzes/oclusores nativos da 1.2). Não altera os blocos reais.

### Production
`Forge` é lógica sem nós para receitas, débito, duração, combustível, cancelamento e crédito de cada unidade. `ForgeClock` integra o tempo com o ciclo Godot, inclusive menus. `Progress` contém armazenamento e trabalhos serializáveis; UI solicita operações.

### Audio
`GameAudio` observa eventos e estado; não decide regras. Preferências são separadas do save.

### Stats
`GameStats` e `PathLog` persistem métricas locais; `ReportPage` prepara visualização HTML offline. Não alteram progressão.

### Dev
`DevMode` e `DevPanel` isolam o modo de teste em uma cópia do save. Poderes de teste não devem afetar a campanha normal.

## 6. Contratos mínimos de dados

Os exemplos abaixo ilustram contratos e não substituem as classes ou os Resources reais. ItemDefinition substituiu MineralDefinition na 1.1.0. Consulte `scripts/data/` para nomes e tipos vigentes.

### Definição de bloco

```gdscript
class_name BlockDefinition
extends Resource

@export var id: StringName
@export var display_name: String
@export var max_health: float = 1.0
@export var required_tool_id: StringName = &""
@export var minimum_tool_level: int = 0
@export var drops: Array[DropEntry] = []
@export var collision_enabled: bool = true
@export var texture: Texture2D # variantes de 16x16 lado a lado
```

`id` é estável e único. `max_health` deve ser positivo. `drops` referencia definições de item/minério, nunca nós de cena. O estado de uma ocorrência no mundo guarda `definition_id` e `current_health` separadamente.

### Definição de item e drop

```gdscript
class_name ItemDefinition
extends Resource

@export var id: StringName
@export var display_name: String
@export var base_value: int = 0
@export var weight_per_unit: int = 1
@export var icon: Texture2D
```

```gdscript
class_name DropEntry
extends Resource

@export var item_id: StringName
@export_range(0.0, 1.0) var chance: float = 1.0
@export_range(1, 999) var min_amount: int = 1
@export_range(1, 999) var max_amount: int = 1
```

A validação exige `min_amount <= max_amount`, chance entre 0 e 1 e `item_id` resolvível. O drop é calculado uma única vez quando o bloco é destruído.

### Definição de melhoria

```gdscript
class_name UpgradeDefinition
extends Resource

@export var id: StringName
@export var display_name: String
@export var max_level: int = 1
@export var costs_by_level: Array[Dictionary] = []
@export var effects_by_level: Array[Dictionary] = []
```

`id` não muda depois de publicado em um save. Custo e efeito de cada nível devem ter índice correspondente; a implementação valida limites e pré-requisitos antes de comprar. Dicionários devem usar chaves documentadas e tipos validados; para conteúdo mais complexo, substituir por `Resource` tipado específico.

### Estado de bloco em runtime

```gdscript
class_name BlockState
extends RefCounted

var definition_id: StringName
var grid_position: Vector2i
var current_health: float
var is_destroyed: bool = false
```

`BlockState` é mutável e pertence ao `World`; não é salvo como referência direta a um `Resource`.

## 7. Fluxo e invariantes de mineração

Contrato de fluxo:

1. `Player` emite uma intenção com posição/direção de mira e ferramenta equipada.
2. `Mining` resolve um único alvo válido no mundo.
3. `Mining` valida alcance, existência, estado não destruído, ferramenta e nível mínimo.
4. Se válido, calcula e aplica progresso/dano à instância de `BlockState`.
5. Os drops são determinados na criação do bloco pela seed e célula. Antes da quebra final, `Mining` consulta a capacidade da mochila; se recusado, mantém bloco e drop.
6. Se permitido, conclui a quebra, solicita remoção e entrega à Economy/Inventory; consumíveis seguem o contrato de cristais.
7. `World`/`Mining` emitem evento de alteração; `UI` atualiza a apresentação a partir do estado resultante.

Invariantes:
- Um bloco destruído não pode receber dano nem gerar drop novamente.
- Uma tentativa inválida não altera bloco, inventário ou mundo.
- O drop é concedido no máximo uma vez por instância destruída.
- A UI nunca concede item diretamente.
- O sistema deve retornar resultado explícito (sucesso, alvo inválido, fora de alcance, ferramenta insuficiente ou já destruído) para permitir testes e feedback.

## 8. Persistência e compatibilidade

Implementado: `SaveService` grava `user://save.json` (schema 6), com envelope, checksum, temporário, backup e migração de schemas 1–4. Manter IDs e cópias de versões anteriores. Recusar gravação de save de schema futuro, inclusive quando há backup antigo; se não houver principal válido, proteger também backup de schema futuro (correção de estabilização incorporada à 1.4.0).

- Persistentes na 1.4.0: depósito, melhorias do ciclo, recorde, descobertas, elevador encontrado e processos de forja. Na 1.5.0, o Rebirth reiniciará o estado comum e preservará somente o legado e demais dados explicitamente definidos no plano.
- Mina ativa: seed, snapshot compactado dos blocos, mapa explorado, estruturas e saque, posição, queda, vida, mochila, cristais, buffs e bússola. Não salva rachaduras parciais nem pavios acesos.
- `MineSave` compacta/valida dados; arena de save usa mapa completo, não referências a nós. Nunca gerar silenciosamente a mina salva por mudança do gerador.
- `SaveService` valida o temporário antes de substituir o principal; backup bom não deve ser substituído por arquivo corrompido. Se somente a mina estiver ilegível e não existir backup utilizável, preserva o progresso permanente e gera uma nova mina. Arquivos inválidos são preservados em cópia.
- Configurações, estatísticas e caminhos em arquivos próprios; relatório offline. Dev usa caminho de save separado.
- Autosave em intervalos de 20 s quando no chão e em eventos relevantes, além do encerramento normal. Não prometer recuperação de cada ação após fechamento abrupto.
- `schema_version` muda com formato incompatível de persistência; `generator_version` muda quando mesma seed passa a gerar resultado diferente; `game_version` identifica a build.
- Campos do envelope: schema_version, game_version, generator_version, created_at, data e check. O caminho histórico proposto `user://saves/` não é o caminho implementado.

## 9. Testabilidade

Priorizar testes unitários de lógica pura para resistência/quebra, drops, inventário, transações, progressão, migração de save e geração determinística. Testes de integração verificam comunicação entre nós, cenas, sinais e estado visual. O domínio não deve exigir uma cena carregada para testar regras.

## 10. Limites de responsabilidade

- `Generation` decide onde e com quais parâmetros elementos são criados; não controla personagem, IA de inimigos ou interação de estruturas em runtime.
- `World` mantém estado e operações do mundo; não escolhe regras de geração nem calcula transações.
- `Enemies` controla comportamento em runtime; não decide onde os inimigos surgem nem concede drops de mineração.
- `Structures` controla interação e efeitos de estruturas; não escolhe distribuição procedural nem executa regras econômicas por conta própria.
- `Mining` valida e resolve quebra; não desenha UI nem altera saldos sem passar pela `Economy`.
- `Economy` valida transações e inventário; lojas e HUD apenas solicitam/apresentam operações.
- `Progression` é dona de melhorias/desbloqueios persistentes; não depende de cena específica.
- `UI` apresenta estados e envia intenções; não é fonte definitiva de dados.
- `Core` coordena o ciclo de jogo; não absorve regras pertencentes aos módulos.

## 11. Revisão

Revisar a arquitetura quando houver mudança aprovada de stack, alteração relevante no modelo do mundo, persistência/migração ou divisão de módulos. A stack atual só muda por nova decisão registrada.

## 12. Contratos vigentes de integração

- `WorldGrid` mantém estado; `WorldView` carrega chunks de 16×16 com margem. Descarregar remove apresentação/colisão instanciada, não o estado.
- `Generation` cria blocos e `StructurePlanner` posiciona estruturas; `Structures` controla interações. Os perigos gerais continuam futuros.
- `Inventory` controla carga e peso; `Progress` controla depósito, pagamento, melhorias e estado permanente. `Forge` opera sobre o depósito central. Manter validação antes de mutações e testar atomicidade; Progress também centraliza transações hoje.
- `Expedition` compõe e coordena física, UI, saves, estruturas, explosões, estatísticas e modo de teste. Com cerca de 1.048 linhas, acompanhar crescimento e considerar extração somente com cobertura de regressão; sem refatoração ampla nesta estabilização.
- A UI deve observar estado e enviar intenções; não duplicar regras de custos, capacidade ou timers.
- Chunks, luz pixelada, buffs, forja, save ativo e descoberta já implementados: não classificar como funcionalidades futuras.

Os contratos anteriores são rastreáveis no [histórico documental](HISTORY.md) e no [índice de ADRs](decisions/README.md).

## 13. Controle de versão Godot

- Manter `project.godot` (configurações, versão da aplicação e entradas), `*.import` individuais (metadados/presets/UID dos assets) e `*.uid` versionados, bem como fontes, cenas e recursos.
- Ignorar `.godot/` e `*.translation`, conforme o `.gitignore` já existente. A pasta `.godot/imported/` contém artefatos recriados pelo editor.
- Conferir o diff de `project.godot` e de arquivos `*.import` após abrir o projeto. Não commitar mudanças incidentais desnecessárias; preservar mudanças de configuração intencionais, como a versão de release. Não ignorar indiscriminadamente esses arquivos.

## 14. Contratos da 1.5.0 por etapa

A stack e a divisão de módulos permanecem. As seções 14.3 e 14.5 identificam o que já foi implementado na alpha.1. Ver [ADR 018](decisions/018-release-1.5.0-content.md) e [plano da release](releases/RELEASE_1.5.0_PLAN.md).

### 14.1. Separar estado de ciclo e legado
- Progression/Economy: equipamento, depósito, descobertas operacionais, desbloqueios, forjas, medidores, elevadores por ciclo. Manter distinção de carga e depósito. Descarte valida ID, quantidade positiva e estoque, muta atomicamente e atualiza peso, sem spawn.
- Estado ancestral: contador de Rebirth e nível do santuário independentes, Essências (inteiras não negativas), nós comprados por ID/nível, histórico de equipamentos realmente adquiridos, recordes/estatísticas gerais; conquistas do ciclo com IDs e flags, morte do ciclo separada de mortes históricas. Persistir estado de transição e identificador único de ciclo/operação.
- Progression centraliza cálculo de bônus e pré-requisitos; não aplicar efeitos incrementais duas vezes ao carregar. Dados de árvore em Resources/configuração, IDs estáveis e tabelas de custo por nível. Geração recebe snapshot imutável dos modificadores de legado. Alteração de parâmetros só na próxima mina.
- Core coordena Rebirth e transições, não duplica regras econômicas; World/Generation mantêm estado de mina; Stats registra ciclo e legado de forma separada. UI só envia intenções, mostra prévia, benefícios, custo e bloqueios.

### 14.2. Transação de Rebirth
Proposta de protocolo recuperável (nomes internos a definir):
1. Validar interação física com santuário, estado normal sem operação pendente, custo completo no depósito e elegibilidade das conquistas. Prévia sem mutações.
2. Após confirmação, persistir atomicamente estado de operação pendente com ID do ciclo, pagamento debitado, recompensa creditada uma única vez, saldo e fase de aquisição ancestral. Bloquear retorno à exploração/novos pagamentos enquanto pendente; gravação inválida não confirma operação.
3. Compras por ID/nível validam fase, saldo, pré-requisitos, histórico e revelação. Cada compra atualiza estado e saldo juntos. Não liberar compras pelo terminal/base ou consulta simples no santuário.
4. Ao finalizar, gerar nova seed/mapa com legado, resetar estado comum e aplicar heranças uma vez. Persistir novo ciclo e marcar operação concluída no mesmo checkpoint recuperável. Se falhar, retomar mesma operação, nunca pagar/recompensar novamente. Não cair em fallback para save anterior que permita duplicar operação; usar validação e checkpoints/identificadores consistentes.
5. Manter estatísticas/histórico/configurações durante Rebirth, não copiar inventário ou processos antigos. Modo dev isolado, sem propagação a legado normal. N provisório não pode contornar este contrato; separar troca de mina de teste de progressão normal antes da release.

### 14.3. Geração e save
- Schema 5 e gerador v12 são vigentes 1.4.0. Incrementar schema na primeira mudança incompatível (número concreto conforme implementação) e gerador quando seed muda de resultado. Rever MineSave e validação de dimensão fixa/compactação, WorldGrid, limites de chunks/câmera, position bounds, estruturas e snapshots com profundidade 150; armazenar dimensões e parâmetros de legado de forma inequívoca.
- A alpha.1 usa schema 6 e gerador v13. No Windows, a campanha normal da 1.5 usa uma pasta separada. Após gravar a nova campanha com sucesso, o jogo remove sem aviso apenas os arquivos `save.json` e `save.json.bak` da pasta padrão anterior identificados como 1.4.0 e schema 5. Estatísticas, caminhos, configurações e relatórios antigos permanecem separados. Testes usam caminhos isolados.
- Rebirth é distinto dessa transição inicial: mantém o legado da própria 1.5 e stats gerais. Persistir conquistas, operação pendente, árvore, melhorias globais, dispositivos, estado dos dois elevadores e instâncias de produção; IDs dos elevadores independentes, sala e interação estáveis. Reavaliar rollback de save após crash para não replicar recurso.

### 14.4. Integração dos sistemas
- Production: mesmo Forge/Progress compartilhado por UI base e terminais; global avançada altera capacidade de receitas, não cria estações. Um terminal valida elevador restaurado e upgrade; mantém recursos/produtos no depósito, sem depositar mochila. Não duplicar cronômetros, callbacks ou slots ao abrir/fechar interfaces.
- Generation/Structures: posicionamento determinístico separado da interação e do saque. Estruturas opcionais podem faltar; bússola filtra por presença/eligibilidade. Novo alvo não remove regra de não gastar sem alvo. Perigos lava/vapor/desmoronamento com telemetria, sinal antes de ativações periódicas/queda e estado coerente em chunks; shader/variação de cor é apresentação, não fonte de dano.
- Mining: adaptar seleção de múltiplos alvos sem abandonar validação por bloco e recompensa única; orçamento de carga deve refletir o estado após cada quebra em ordem determinística. Alcance estendido não permite atravessar paredes; UI indica alvos válidos.
- Instrumentos usam coordenadas de mundo/grade e referência comum de base/superfície, não pixels da câmera. UI não revela região ou coordenadas antes de upgrade adquirido; posição válida nos limites.
- Testabilidade: isolar regras de legado, transação, custos, perigos, buffs e exatidão de inventário; cobertura de crash/reload, modo dev, snapshot e geração. Nenhuma refatoração ampla sem benefício/cobertura. Gates de cada alpha e beta estão no plano.

### 14.5. Estatísticas por ciclo e relatório offline

Na alpha.1, o caminho determina se a saída conta e fornece o resumo. O save grava os agregados, o percurso ativo e o último concluído junto com a mina. Os arquivos de estatísticas e caminhos usam versão 2. Ao fechar, a interrupção aparece nos arquivos como resultado provisório. Retomar restaura o checkpoint com o mesmo ID e substitui esse resultado. Os totais acumulados sobrevivem ao limite de 200 registros detalhados. O modo desenvolvedor inicia registros próprios.

Contrato-alvo aprovado para a 1.5.0. Preservar responsabilidades de `GameStats`, `PathLog` e `ReportPage`; separar coleta, armazenamento e apresentação sem reescrita ampla. A baseline da 1.4 apresenta critérios de elegibilidade divergentes entre caminho e resumo, fechamento do jogo sem resumo correspondente, mapa/regiões hardcoded, retenção de caminhos apenas na carga e importação sem deduplicação robusta. Corrigir essas lacunas antes da beta; o HTML não é fonte de verdade de gameplay.

- **Identidade e lifecycle (alpha.1):** versionar schema de stats/exportação independentemente do save; registrar IDs estáveis de campanha/perfil (identificador local ou pseudônimo), ciclo, mina, sessão e expedição, versão do jogo/gerador, seed, configuração e modo normal/dev. Uma mina recém-gerada é diferente de recarregar snapshot. Compartilhar regra de elegibilidade, início, checkpoints e encerramento entre caminho e resumo; distinguir retorno, derrota, interrupção/fechamento e retomada, sem contagem dupla; exclusão de saídas triviais consistente. Não inferir retorno de derrota/interrupção. Totais acumulados independem do histórico detalhado limitado (referência atual: últimas 200 expedições); aplicar retenção ao gravar, exibir quantidade e intervalo retidos, não apresentar amostra como total histórico.
- **Geometria e tempos (alpha.1–2):** persistir dimensões, origem de superfície/base e limites/IDs reais de regiões por mina; fonte única com World/Generation, profundidade coerente com HUD. Golden não inclui novas camadas. Mapas de dimensões incompatíveis exigem visualizações separadas ou normalização explícita, nunca recorte silencioso. Registrar deslocamento por elevador como evento/discontinuidade, não caminhada. Diferenciar contagem de visitas de permanência em mapas de calor. Definir relógios (tempo de jogo, mineração ativa, exploração, base, pausas/ociosidade e produção) e denominadores; sem tempo negativo ou divisão por zero. Rotular FPS mínimo como mínimo amostrado; não confundir com pior frame.
- **Economia e eventos (alphas.1–3):** produtores autoritativos registram quantidade, item e causa após mutação confirmada (mineração/saque, depósitos, consumo/produção, perda, descarte, custos do santuário e reset); separar saldo/transferência de criação/consumo para não duplicar totais. Eventos de perigo e mitigação, estrutura descoberta por ID vs ações de saque, bússola, equipamento, forja/receita/slot, elevador/terminal e marco de ciclo. Usar IDs e catálogos existentes/novos em vez de listas fixas no HTML; campos ausentes em versões antigas são desconhecidos, não zero inventado.
- **Legado (alpha.3):** estatísticas cumulativas, resumo de cada ciclo concluído e ciclo atual; contador de Rebirth separado de nível do santuário. Registrar pagamento, base/bônus por conquista, saldo/gastos, aquisições e heranças a partir da transação persistida em §14.2; IDs de operação/compra garantem reconciliação e idempotência após crash. Stats nunca habilitam compra, validam conquista nem concedem moeda; consultar estado autoritativo. Preservar recordes e histórico da 1.5 no Rebirth, separar dados eliminados no reset de perdas/descarte comuns. Não importar campanha ou legado da 1.4; manter os registros antigos na pasta anterior.
- **Persistência (alphas.1–3):** validar schema/tipos/faixas e detectar versões futuras, preservar backup verificável, validar sucesso de gravação/rename e recuperar sem sobrescrever fonte íntegra. Registrar/reconciliar eventos críticos com o checkpoint de progressão para sobreviver a falhas entre arquivos; isolamento do modo dev também por metadado de exportação, não só pela pasta. Nenhum teste toca save real.
- **Exportação e visualização (alpha.4):** HTML único gerado localmente, mantém caminhos, pixel art e gráficos sem rede. Exportação dos resumos/agregados e caminhos em formato versionado, importação voluntária somente para comparação. Validar conteúdo/tamanho, IDs, coordenadas, campos exigidos e schema antes de usar; dados não confiáveis são texto/dados, nunca HTML executável. Deduplicar por identificadores (com estratégia explícita para legado sem IDs), não pelo nome do arquivo. Separar modo dev, versões e campanhas; indicar filtros e cobertura quando não se aplicam ao agregado. Não revelar coordenadas de estruturas não descobertas ou novos nós que ainda não foram revelados pelo jogo. Nenhuma coleta/envio externo.
- **Aceite:** testes de lifecycle/deduplicação/retenção, mapas e fronteiras, reconciliação de recursos, tempo e transação do Rebirth; teste visual e interativo do HTML em navegador offline, incluindo dados ausentes/arquivo inválido e filtros. Etapas e gates no [plano 1.5.0](releases/RELEASE_1.5.0_PLAN.md#5-fases-de-produção). Alphas implementam; betas validam, corrigem e balanceiam sem funcionalidades inéditas planejadas.
