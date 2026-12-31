# Game Design — Deep Miner

**Versão:** 0.2.0  
**Estado:** especificação operacional complementar ao GDD; balanceamento pendente

> **Hierarquia documental:** `GDD.md` é a fonte da verdade para visão, pilares e escopo do MVP. Este documento detalha regras e contratos de gameplay. Não redefine pilares nem amplia o MVP; se houver conflito de visão ou escopo, prevalece o GDD.

## 1. Personagem e movimentação

A movimentação será híbrida:
- O personagem se desloca livremente no plano horizontal.
- Pode pular, cair e atravessar plataformas.
- A mineração e a interação com o terreno são baseadas em blocos.
- A movimentação não deve ficar presa a uma grade de células.

A física deve priorizar controle previsível e leitura clara de saltos e quedas. Velocidade, aceleração, altura do pulo e tolerâncias de colisão serão definidas durante o protótipo.

Controles do protótipo: A/D ou setas movem; Espaço, W ou seta para cima pulam (soltar cedo encurta o pulo); S ou seta para baixo + pulo desce de plataformas. Valores iniciais em `scripts/player/player_movement.gd`.

## 2. Mineração manual

Mira no protótipo: mouse. Alcance de 2 tiles (32 px) do centro do jogador até a borda do bloco. Contorno amarelo ao alcance, vermelho fora. Não se minera um bloco escondido atrás de outro. Segurar o botão esquerdo causa 4 de dano por segundo; o dano fica no bloco ao soltar; o bloco escurece conforme perde resistência. Os drops vão direto para o inventário.

A mineração é iniciada pelo jogador, não automaticamente por proximidade.

Contrato funcional:
- O jogador aponta ou seleciona um bloco válido próximo.
- Mantém o comando de mineração para executar golpes/progresso.
- Cada bloco possui resistência máxima e resistência atual por instância.
- A ferramenta e seus atributos determinam eficiência e materiais que pode quebrar.
- Ao destruir um bloco, a recompensa é calculada e concedida uma única vez, quando existir.

**Implementação atual:** cursor do mouse, alcance de 2 tiles (32 px) a partir do centro do jogador até a borda do bloco e bloqueio de mineração através de outro bloco. Mudanças nesse contrato exigem atualização dos testes e deste documento. O fluxo obrigatório e suas invariantes estão em `ARCHITECTURE.md`, seção 7.

## 3. Blocos, minérios e itens

Cada definição de bloco deve ter:
- `id` estável e único.
- Nome de exibição.
- Resistência máxima.
- Ferramenta/nível mínimo exigido, quando aplicável.
- Tabela de drops.
- Propriedades de colisão e apresentação.

Definições de minério/item devem ter identificador estável, nome, valor-base e metadados de apresentação. A definição compartilhada não guarda quantidade coletada nem resistência atual.

Conteúdo mínimo de teste:
- Terra: bloco comum e fácil de escavar.
- Pedra: bloco mais resistente.
- Cobre: depósito mineral que fornece recurso.

Os tipos e exemplos de contrato ficam em `ARCHITECTURE.md`, seção 6.

## 4. Inventário e economia da expedição

O inventário inicial precisa:
- Guardar recursos coletados durante a expedição.
- Exibir quantidades.
- Impedir ou tratar coleta acima da capacidade, caso exista limite.
- Separar claramente recursos carregados de recursos já protegidos na base.

No MVP não há limite de capacidade (decisão 003). Capacidade, slots e empilhamento serão definidos após testar o ciclo de coleta. A UI apenas solicita operações e apresenta resultados; `Economy` valida e altera quantidades.

## 5. Interações e estruturas

Estruturas previstas:
- Loja ou posto de serviço.
- Elevador ou ponto de retorno.
- Entrada para caverna especial.
- Depósitos e salas de recompensa.

A geração define posição e tipo conforme as regras de `WORLD_GENERATION.md`. O módulo `Structures` controla interação e efeitos em runtime. Estruturas que realizem compras solicitam a transação à `Economy`, que permanece responsável pela validação e alteração de saldo.

## 6. Inimigos e perigos

Perigos e inimigos fazem parte da visão futura, mas não são necessários para validar a primeira versão de mineração. O primeiro protótipo prioriza movimentação, terreno, mineração e coleta.

Na versão analisada, inimigos ainda não possuem implementação concreta. Quando implementados, definições estáticas ficam em `Resource`s e comportamento em runtime pertence ao módulo `Enemies`, conforme `ARCHITECTURE.md`.

## 7. Retorno à superfície e encerramento

O retorno usará uma combinação de métodos:
- Elevadores ou pontos de extração encontrados no mundo.
- Itens consumíveis de retorno, se o jogador os possuir.
- Caminhos físicos que permitam subir novamente.

Esses métodos devem ser úteis sem eliminar a tensão da expedição. **Implementação atual do MVP:** a base oferece depósito e melhoria; o resgate pela tecla `R` foi removido (decisão 017). Elevadores, consumíveis de retorno e outras estruturas continuam planejados, não implementados. Regras de perda e preservação estão em `PROGRESSION.md`.

## 8. Mundo híbrido

O mundo será contínuo na navegação, sem exigir uma tela de carregamento entre cada camada. Ao mesmo tempo, será dividido em regiões ou biomas subterrâneos reconhecíveis.

As transições podem ocorrer gradualmente por profundidade, com mudanças de terreno, paleta, minérios, estruturas e ameaças. Regras técnicas e determinismo da geração estão em `WORLD_GENERATION.md`.

## 9. Contratos de implementação

- A cena do jogador envia intenção de mineração; não altera blocos nem inventário diretamente.
- O sistema de mineração valida e resolve a quebra; não controla HUD.
- O mundo mantém instâncias e posições; não decide drops nem regras de geração.
- A geração produz o estado inicial a partir de seed/versionamento; não executa IA ou interações.
- Estruturas solicitam operações aos sistemas responsáveis; não duplicam economia ou progressão.
- A UI apresenta estado; não é fonte definitiva de dados.
- O save serializa IDs e valores, nunca referências de nós.

Os contratos tipados e invariantes de persistência estão em `ARCHITECTURE.md`.


## 10. Estado atual versus planejamento

O MVP implementa movimentação, mineração manual, terra/pedra/cobre, inventário sem limite, geração procedural limitada, dano de queda, derrota/resgate, depósito e uma melhoria de picareta. Não considerar implementados: biomas completos, inimigos, lojas independentes, elevadores, crafting, ferramentas múltiplas ou estruturas especiais. A expansão da 1.1.0 está em `RELEASE_1.1.0_PLAN.md`; correções obrigatórias estão em `PRE_EXPANSION_AUDIT.md`.
