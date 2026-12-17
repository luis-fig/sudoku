# Sudoku em Haskell

Trabalho prático de Programação Funcional (UTAD)

Grupo: 
- Gabriel Alves al2025167532
- Samuel Sacramento al2025169833
- Luís Figueiredo al2025159370

## Estado do projeto

| Fase | Objetivo |
|---|---|
| 1 | Modelação e núcleo funcional |
| 2 | Jogadas com `Either`, *solver*, estatísticas |
| 3 | Menu no terminal, guardar e carregar jogo, relatório |

## Como usar

Na raiz do projeto (GHC 9.0 ou superior e Cabal):

```bash
cabal build         # compilar
cabal run sudoku    # jogar (lê data/puzzle.txt)
cabal test          # testes
```

## Como jogar

O objetivo é completar cada linha, coluna e bloco 3×3 com os números de 1 a 9 sem repetições.
As posições no menu começam em 1. No código começam em 0. Um ponto indica uma casa vazia. O asterisco identifica as tuas jogadas (por exemplo, `4*`), mesmo ao carregar o jogo ou consultar a solução.

Para demonstrar o jogo, introduz um comando por linha.

```text
jogar 1 1 9
jogar 1 3 4
guardar
apagar 1 3
carregar
dica
resolver
sair
```

A primeira jogada falha porque a pista é fixa. A segunda coloca um 4.
Após apagar e carregar, o 4 volta a aparecer e continua editável.
Cada gravação substitui o jogo anterior em `data/jogo.txt`. Os dígitos são pistas,
as letras de a até i representam jogadas de 1 a 9 e os pontos são casas vazias.
O comando `resolver` mostra uma solução e regressa ao jogo sem o alterar.
O comando `sair` termina sem guardar automaticamente.

O relatório técnico está em [docs/relatorio.pdf](docs/relatorio.pdf).

## Estrutura

| Ficheiro | Conteúdo |
|---|---|
| `src/Model.hs` | Tipos: `Celula` (`Vazia`, `Fixa`, `Preenchida`), `Posicao`, `Tabuleiro`, `Erro` |
| `src/Board.hs` | Acesso a linhas, colunas e blocos, candidatos, validação, `jogar` e `apagar` |
| `src/Parsing.hs` | Leitura de puzzles e conversão de jogos para texto e vice-versa |
| `src/Solver.hs` | *Solver* com *backtracking*, contagem de soluções e dicas |
| `src/Stats.hs` | Estatísticas do tabuleiro |
| `app/Main.hs` | Menu e IO da aplicação |
| `test/Spec.hs` | Testes |
| `data/` | Puzzle de exemplo e a sua solução |

## Lógica do jogo

**Jogadas com `Either`.** `jogar :: Posicao -> Int -> Tabuleiro -> Either Erro Tabuleiro`
devolve o novo tabuleiro ou o primeiro erro: `ForaDosLimites`, `CelulaFixa`,
`ValorInvalido`, `ConflitoLinha`, `ConflitoColuna` ou `ConflitoBloco`.
`apagar` desfaz uma jogada, mas não apaga pistas. Como as funções devolvem
`Either`, as jogadas encadeiam-se explicitamente com `case`:

```haskell
case jogar (0, 2) 4 puzzle of
  Left erro -> Left erro
  Right t -> jogar (0, 3) 8 t   -- Left ConflitoColuna
```

**Solver.** `resolver :: Tabuleiro -> Maybe Tabuleiro` usa *backtracking*: escolhe
recursivamente a célula vazia com menos candidatos, experimenta cada candidato e
continua por recursão. As soluções são geradas por demanda (*lazy evaluation*),
por isso `contarSolucoes 2` pára assim que encontra duas e `solucaoUnica` não
calcula mais do que isso.

**Dica.** `dica` devolve, com `Maybe`, uma célula que só admite um valor.

**Estatísticas.** `estatisticas` conta pistas, valores do jogador e células vazias
com um único `foldr`.

## Conceitos da UC

| Conceito | Onde |
|---|---|
| Tipos algébricos | `Celula`, `Erro`, `Estatisticas` |
| Recursão | `valoresDe`, `semDuplicados`, `celulasVazias`, `melhorCelula`, `procurar` (backtracking) |
| Funções de ordem superior | `map`, `filter`, `zipWith`, `foldr`, `encadear` (testes) |
| Fold | `estatisticas` (`foldr`), `procurar` (`foldr`) |
| Composição | `contarSolucoes` (`length . take limite . solucoes`), `estatisticas` (`foldr contar ... . concat`), `guardarJogo` |
| `Maybe` | `celulaEm`, `lerTabuleiro`, `resolver`, `dica` |
| `Either` | `jogar`, `apagar`, `lerJogo` |
| Lazy evaluation | `solucoes` |
| Pureza e IO | Só `app/Main.hs` faz IO |

## Testes

`test/Spec.hs` tem casos normais (jogadas válidas, resolver o puzzle), casos limite
(cantos do tabuleiro, valores 1 e 9, puzzle com duas soluções) e casos de erro
(fora do tabuleiro, célula fixa, valores inválidos, os três conflitos, tabuleiro
sem solução).
