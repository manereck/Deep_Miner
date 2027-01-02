# Deep Miner 1.5.0-alpha.1

O responsável aprovou o fechamento da alpha em 02/01/2027 e transferiu a campanha limpa completa e a validação do executável para a beta. A versão estável permanece em 1.4.0. O próximo marco é a alpha.2 do [plano da 1.5.0](RELEASE_1.5.0_PLAN.md).

## Entregas

| Área | Comportamento da alpha.1 |
|---|---|
| Mina | Gerador v13, 120 colunas e 158 linhas, com 150 blocos de profundidade. As novas faixas já têm identificação regional. Materiais, perigos e arte definitiva chegam na alpha.2. |
| Salvamento | Schema 6, salvamento automático, recuperação de backup, proteção de versões futuras e botão Salvar e sair no painel de pausa. |
| Mochila | Descarte imediato por quantidade, com atualização do peso e registro por material. |
| Instrumentos | Profundidade, horizontal e região, em sequência. Cada nível custa 5 lingotes, respectivamente de cobre, ferro e ouro. O primeiro libera a profundidade no F3 e o máximo no inventário. |
| Amuletos | Retenção de 15%, 30% e 45%, arredondada para baixo por recurso. O nível de obsidiana de 60% está disponível em modo desenvolvedor. O cálculo limita a retenção total a 80%. |
| Personagem | A animação acompanha o deslocamento real ao pressionar contra uma parede. |
| Registros | Caminho e resumo usam o mesmo ID de expedição. O percurso pode atravessar sessões. Os últimos 200 registros detalhados ficam disponíveis sem limitar os totais históricos. O modo desenvolvedor usa arquivos próprios. |

**Transição no Windows** — O perfil normal usa a pasta `Deep Miner - 1.5 Teste`. Após gravar a campanha nova, o jogo remove sem aviso o save principal e o backup ativo identificados como versão 1.4.0 e schema 5 na pasta padrão anterior. Configurações, caminhos e estatísticas anteriores permanecem separados. A [ADR 018](../decisions/018-release-1.5.0-content.md) registra a decisão.

## Evidências de validação

- A suíte do Godot 4.8 em cópia isolada concluiu 26 scripts com código de saída zero, sendo 18 unitários e 8 de integração. Os testes de corrupção e falha de gravação provocaram mensagens esperadas do Godot. Alguns testes de integração também emitiram avisos de objetos e recursos ainda em uso ao encerrar.
- O teste de sessões confirmou que recarregar a cena mantém a sessão. Reiniciar o processo gera outra sessão e preserva campanha, ciclo, mina e expedição. Para repetir, execute os dois comandos abaixo em sequência no mesmo perfil de teste isolado.
- O responsável validou interface, movimentação, medidores, profundidade 150, descarte, amuletos, isolamento do modo desenvolvedor, Salvar e sair e salvamento automático. A execução incorporada ao editor impediu testar F11 e o fechamento pelo X.
- Na campanha usada no playtest, a auditoria encontrou cinco expedições identificadas no modo normal e sete no modo desenvolvedor, com um resumo por caminho e sem IDs duplicados. Houve duas retomadas no modo normal. A separação dos registros antigos foi uma operação local sobre essa campanha. Os totais reconstruídos são parciais.

```sh
godot --headless --fixed-fps 60 --script res://tests/integration/test_session_ids.gd -- --session-start
godot --headless --fixed-fps 60 --script res://tests/integration/test_session_ids.gd -- --session-resume
```

## Pendências da beta

Registrar a versão da build, a seed, o modo e o resultado de cada item antes do aceite da versão oficial.

- [ ] Iniciar uma campanha limpa no modo normal, sem F4. Conferir mochila, depósito, melhorias e histórico iniciais. Jogar até concluir a progressão prevista para a 1.5.0 e avaliar custos, ritmo e dificuldade.
- [ ] Validar coleta, descarte, depósito, morte, retenção e compra dos instrumentos. Verificar se o inventário e a HUD acompanham cada desbloqueio.
- [ ] Salvar em uma expedição, fechar, reabrir e retornar à base. Conferir terreno, posição, carga, vida, forjas e melhorias. Gerar outra mina com N e validar o que deve persistir.
- [ ] Auditar os arquivos da campanha limpa e o HTML atualizado. Conciliar recursos, totais, IDs, retomadas e resultados. Verificar ausência de histórico antigo, duplicações e registros do modo desenvolvedor.
- [ ] Testar F11 e fechamento pelo X no executável independente. Reabrir e confirmar o último salvamento. Validar também o perfil de dados da build e a transição da 1.4.0 com arquivos simulados.
- [ ] Executar a regressão completa, medir desempenho e investigar os avisos intermitentes de recursos em uso ao encerrar. Registrar os resultados e repetir os cenários corrigidos.
