# Decisão 017 — Conteúdo da 1.4.0

**Data:** 2026-12-31
**Estado:** registro da implementação inicial e evolução da 1.4.0; aceite de fechamento registrado em [release 1.4.0](../releases/RELEASE_1.4.0.md). Para valores efetivamente vigentes, consultar [Progression](../PROGRESSION.md) e [World Generation](../WORLD_GENERATION.md); algumas regras serão revistas na 1.5.0 pela ADR 018.
**Relacionado:** decisões 012, 013 e 014, [RELEASE_1.4.0_PLAN.md (histórico)](https://github.com/manereck/Deep_Miner/blob/a52a8eae0aaef6f3b96719da4d721ebf95437030/docs/RELEASE_1.4.0_PLAN.md)

## Forja e preços
- Os preços em cobre e ferro passam a ser em lingotes, pela metade: 2 minérios fazem 1 lingote. Quartzo e sucata não mudam.
- Tempo por unidade: cobre 5 s, ferro 8 s, ouro 12 s, aço (2 lingotes de ferro) 15 s. Carvão é opcional: 1 por unidade, um terço mais rápido.
- Uma receita por forja, com a quantidade escolhida ou digitada; sem fila. O material sai da base ao começar e cada unidade pronta volta sozinha para lá.
- Cancelar: a unidade que está na forja termina e o que já ficou pronto é do jogador; o material e o carvão das outras voltam para a base.
- Dá para pôr carvão no meio do trabalho: 1 por unidade que falta, incluindo a que está na forja, que mantém o quanto já avançou. Se o saldo não der para todas, as próximas usam o que houver.
- A forja só anda com o jogo aberto, inclusive durante a expedição e nos menus.
- A segunda forja custa 5 aços; a terceira, 5 lingotes de ouro.

## Golden
- Profundidade 60 a 90, abaixo do antigo fundo. Qualquer picareta quebra a rocha; o minério de ouro pede a de ferro.
- Cerca de 113 blocos de ouro e 36 de ferro por mina. Comprar tudo uma vez pede 46 lingotes de ouro (92 minérios), sem contar bússolas; a mina dá perto de 180.
- Resistência: rocha 18, minério de ferro 20,25 e de ouro 22,5 (25% abaixo da primeira versão, após teste).
- Picareta de aço: 10 aços, 16 de dano por segundo.
- Ouro também paga o amuleto nível 3 (salva 75% da carga), as luvas nível 2 (dois cristais), as botas nível 2 (-50% de dano de queda), a mochila nível 4 (carrega 450, por 12 lingotes) e a bússola, que quebra depois de usada.
- Aparência da rocha: ardósia azul-escura com pepitas, escolhida entre seis opções (`GOLDEN_STYLE`, em `tools/generate_art.py`).

## Elevador
- Em toda mina, bem debaixo da base, a 78 de profundidade, em uma sala sem minério. Aparece quebrado.
- Conserto: 20 carvões, 10 lingotes de cobre, 10 de ferro e 5 de ouro, direto da base, feito lá embaixo ou na loja depois de encontrado.
- Consertado, vale para sempre e nos dois sentidos, em qualquer mina.

## Estruturas
- **Acampamento** (metade das minas, 20 a 55): a fogueira cura 5 de vida por segundo; o baú tem 8 cobres ou 5 ferros e um extra.
- **Cofre** (um quarto das minas, 40 a 90): paredes que nada quebra. A chave está em uma pedra que brilha, de 5 a 10 blocos dali. Quem morre com a chave a perde: ela volta ao lugar. Contém de 3 a 5 lingotes de ouro e, às vezes, aço ou um cristal.
- O que não cabe na mochila fica no baú.
- Cada peça do acampamento cai quando perde qualquer bloco do chão em que se apoia; o que estava no baú se perde. O cofre e a sala do elevador têm chão que não quebra.
- Itens, receitas e melhorias só aparecem quando o jogador já pegou todos os materiais (o lingote conta quando o minério é conhecido). Vale também para o próximo nível de uma melhoria comprada. O que foi descoberto não se perde ao morrer. O elevador entra na loja depois da primeira interação lá embaixo.
- Visor: nível 1 por 5 lingotes de cobre, 10 de ferro e 25 sucatas; nível 2 por 5 aços, 10 lingotes de ouro e 50 sucatas. A altura mínima vista passa de 225 para 300 pixels, o que dá um passo inteiro a mais nas janelas aprovadas (decisão 015).
- O aviso da forja só chega a quem está em cima, na base. O Rádio de cristal (15 quartzos e 10 sucatas) leva o aviso à mina toda.

## Riscos
- Dano de queda gradual: 12 por bloco depois do quinto, medido desde o ponto mais alto. Mata com vida cheia a partir de 14 blocos. Substitui a regra anterior.
- Dinamite: 110 no centro e 70 na borda (eram 60 e 20). O pavio não mudou. O alcance da quebra cai com a dureza do bloco: 2,5 blocos em terra e pedra, 2,2 na parede antiga e 1,6 na rocha de Golden.

## Save (schema 5)
- A mina atual vai no mesmo `save.json`: blocos, estruturas, posição, queda, vida, carga, cristais e mapa explorado. Ao reabrir, o jogador está onde parou.
- Um só arquivo e um só backup, sempre sobrescritos. O arquivo tem um código de verificação; se ele não bater, vale o backup. Se só a mina estiver estragada e não houver backup, os itens ficam e a mina é refeita.
- Não são salvos: rachaduras de um bloco pela metade e dinamites já acesas (voltam apagadas).

## Fora desta versão
Desmoronamentos e chão instável (fase 5 do plano), sala de desafio e troca de mina paga. A tecla N continua só para testes; a R (resgate, decisão 004) foi removida.
