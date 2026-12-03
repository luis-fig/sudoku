<<<<<<< HEAD
-- Modelo de domínio do Sudoku.
=======
--Modelo de domínio do Sudoku
>>>>>>> 2a26fe41d2fd42097b2fef22a86282c0bb455477
module Model
  ( Celula (..)
  , Posicao
  , Tabuleiro
<<<<<<< HEAD
  , Erro (..)
  ) where

-- Uma célula do tabuleiro: vazia, uma pista do puzzle (não alterável) ou um valor colocado pelo jogador.
=======
  ) where

--Uma célula do tabuleiro: vazia, uma pista do puzzle (não alterável) ou um valor colocado pelo jogador.
>>>>>>> 2a26fe41d2fd42097b2fef22a86282c0bb455477
data Celula
  = Vazia
  | Fixa Int
  | Preenchida Int
  deriving (Eq, Show)

<<<<<<< HEAD
-- Posição (linha, coluna), com índices de 0 a 8.
type Posicao = (Int, Int)

-- Tabuleiro 9x9: lista de 9 linhas, cada uma com 9 células.
type Tabuleiro = [[Celula]]

-- Razões pelas quais uma jogada é rejeitada.
data Erro
  = ForaDosLimites
  | CelulaFixa
  | ValorInvalido
  | ConflitoLinha
  | ConflitoColuna
  | ConflitoBloco
  deriving (Eq, Show)
=======
--Posição (linha, coluna), com índices de 0 a 8.
type Posicao = (Int, Int)

--Tabuleiro 9x9: lista de 9 linhas, cada uma com 9 células.
type Tabuleiro = [[Celula]]
>>>>>>> 2a26fe41d2fd42097b2fef22a86282c0bb455477
