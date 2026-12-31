# Relatório de estabilização — 1.4.0-alpha.2 (candidato local)

Data: 2026-12-31. Base: main, commit b096b55c48359db8c342381e90c549e0e1d81416, ZIP do repositório.
Ambiente: Godot 4.8.stable.official.6b1d9928d, Linux, headless.
Escopo: importação, inicialização e suíte automatizada em cópia local com diretórios de dados isolados; nenhuma gravação no save do jogador ou no GitHub. Esta não é uma release publicada.

## Resultado

| Verificação | Resultado |
|---|---|
| Importação headless | saída 0 |
| Cena principal, 120 frames a 60 FPS fixos | saída 0; seed 117217, gerador v12 |
| Unitários | 18/18 (saída 0) |
| Integração | 6/6 (saída 0) |
| Total | 24/24 scripts |
| Gerador | 1000 seeds; menor quantidade de ouro observada: 83 blocos; cobre 281–388 |
| Chunks | geração 43 ms; pior carregamento 24,9 ms (medição deste ambiente, não FPS real do PC do autor) |

Os casos de mina corrompida em `test_mine_save` provocam dois avisos/erros esperados de descompressão do Godot por entrada deliberadamente inválida; o teste terminou com zero falhas e preservação verificada.

## Falhas investigadas

1. A primeira execução usou XDG_DATA_HOME e XDG_CONFIG_HOME com segmento `..`. Neste ambiente isso fez DirAccess.get_files_at("user://...") retornar os arquivos da raiz do projeto em vez do diretório de teste. Diagnóstico mínimo confirmou. Repetindo com caminho absoluto canônico, os dois testes de save passaram sem alteração do jogo. A execução final usa caminhos canônicos e ambientes distintos.
2. Foi identificado, reproduzido e corrigido outro problema real: SaveService tentava recuperar backup antes de rejeitar um schema futuro, permitindo sobrescrever um save mais novo com backup antigo. A nova regressão falhou em 4 verificações no código anterior; após o ajuste (ver `scripts/core/save_service.gd` e `tests/unit/test_save_service.gd`) passou com zero falhas. Protege também backup de schema futuro quando não há principal válido. A versão e o formato schema 5 permanecem inalterados.

## Como reproduzir

Com Godot 4.8, na raiz do projeto, importar com `godot --headless --import`. Em ambiente isolado, rodar cada script em tests/unit com `godot --headless --script res://tests/unit/<arquivo>.gd` e cada script em tests/integration com `godot --headless --fixed-fps 60 --script res://tests/integration/<arquivo>.gd`. Usar caminhos absolutos canônicos nos diretórios temporários. Conferir saídas e logs; executar com cópia, nunca no save de produção. O README enumera os 24 testes.

## Manual obrigatório (não executado)

- [ ] Criar campanha normal separada, sem F4/N, e chegar à primeira picareta, mochila, ferro, Golden.
- [ ] Testar forja: 1–3 unidades; cancelamento, carvão no meio do processo, pausa, encerrar e reabrir.
- [ ] Testar morte, cristal, mochila cheia, baú, cofre/chave, elevador e retorno físico.
- [ ] Carregar uma cópia real de save antigo, retomar a mina ativa, confirmar o isolamento do modo dev.
- [ ] Validar interface, sons e desempenho (inclusive 2560×1440, tela cheia) no PC do autor.
- [ ] Exportar relatório em Esc → Ver relatório, guardar versão/seed e comparar runs normais.
- [ ] Aprovar balanceamento e fechar a versão com a build integrada, não somente com esta cópia.

Nenhum preço, dano, frequência, mecânica ou conteúdo foi alterado. Não declarar a 1.4.0 concluída com base apenas nesta execução.
