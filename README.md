# Sudoku em Haskell

Trabalho prático de Programação Funcional (UTAD) — **Fase 2: lógica funcional e transformação de dados**.

Grupo: 
- Gabriel Alves al2025167532
- Samuel Sacramento al2025169833
- Luís Figueiredo al2025159370

## Estado do projeto

| Fase | Objetivo | Estado |
|---|---|---|
| 1 | Modelação e núcleo funcional | Feita |
| 2 | Jogadas com `Either`, *solver*, estatísticas | **Esta versão** |
| 3 | Menu no terminal, guardar e carregar jogo, relatório | Por fazer |

## Como usar

Na raiz do projeto (precisa de GHC e Cabal):

```bash
cabal build         # compilar
cabal run sudoku    # demonstração (lê data/puzzle.txt)
cabal test          # testes
```

## Estrutura

| Ficheiro | Conteúdo |
|---|---|
| `src/Model.hs` | Tipos: `Celula` (`Vazia`, `Fixa`, `Preenchida`), `Posicao`, `Tabuleiro`, `Erro` |
| `src/Board.hs` | Acesso a linhas, colunas e blocos, candidatos, validação, `jogar` e `apagar` |
| `src/Parsing.hs` | Leitura de um tabuleiro a partir de texto (81 caracteres) |
| `src/Solver.hs` | *Solver* com *backtracking*, contagem de soluções e dicas |
| `src/Stats.hs` | Estatísticas do tabuleiro |
| `app/Main.hs` | Demonstração (único módulo com IO) |
| `test/Spec.hs` | Testes |
| `data/` | Puzzle de exemplo e a sua solução |

## Novidades da Fase 2

**Jogadas com `Either`.** `jogar :: Posicao -> Int -> Tabuleiro -> Either Erro Tabuleiro`
devolve o novo tabuleiro ou o primeiro erro: `ForaDosLimites`, `CelulaFixa`,
`ValorInvalido`, `ConflitoLinha`, `ConflitoColuna` ou `ConflitoBloco`.
`apagar` desfaz uma jogada, mas não apaga pistas. Como as funções devolvem
`Either`, as jogadas encadeiam-se com `>>=`:

```haskell
jogar (0, 2) 4 puzzle >>= jogar (0, 3) 8   -- Left ConflitoColuna
```

**Solver.** `resolver :: Tabuleiro -> Maybe Tabuleiro` usa *backtracking*: escolhe
a célula vazia com menos candidatos (`minimumBy (comparing ...)`), experimenta cada
candidato e continua por recursão. As soluções são geradas por demanda (*lazy
evaluation*), por isso `contarSolucoes 2` pára assim que encontra duas e
`solucaoUnica` não calcula mais do que isso.

**Dica.** `dica` devolve, com `Maybe`, uma célula que só admite um valor.

**Estatísticas.** `estatisticas` conta pistas, valores do jogador e células vazias
com um único `foldr`.

## Conceitos da UC

| Conceito | Onde |
|---|---|
| Tipos algébricos | `Celula`, `Erro`, `Estatisticas` |
| Recursão | `valoresDe`, `semDuplicados`, `procurar` (backtracking) |
| Funções de ordem superior | `map`, `filter` (compreensões), `all`, `concatMap`, `minimumBy` |
| Fold | `estatisticas` (`foldr`) |
| Composição | `listToMaybe . solucoes`, `length . take limite . solucoes`, `unlines . map (map mostrarCelula)` |
| `Maybe` | `celulaEm`, `lerTabuleiro`, `resolver`, `dica` |
| `Either` | `jogar`, `apagar` |
| Lazy evaluation | `solucoes` |
| Pureza e IO | Só `app/Main.hs` faz IO |

## Testes

`test/Spec.hs` tem casos normais (jogadas válidas, resolver o puzzle), casos limite
(cantos do tabuleiro, valores 1 e 9, puzzle com duas soluções) e casos de erro
(fora do tabuleiro, célula fixa, valores inválidos, os três conflitos, tabuleiro
sem solução).

## Fase 3

- Menu no terminal para jogar, com leitura de comandos.
- Guardar e carregar jogo, com `Either` no parsing.
- Relatório final.
