-- | Modelo de domínio do Sudoku.
module Model
  ( Celula (..)
  , Posicao
  , Tabuleiro
  , Erro (..)
  ) where

-- | Uma célula do tabuleiro: vazia, uma pista do puzzle (não alterável)
-- ou um valor colocado pelo jogador.
data Celula
  = Vazia
  | Fixa Int
  | Preenchida Int
  deriving (Eq, Show)

-- | Posição (linha, coluna), com índices de 0 a 8.
type Posicao = (Int, Int)

-- | Tabuleiro 9x9: lista de 9 linhas, cada uma com 9 células.
type Tabuleiro = [[Celula]]

-- | Razões pelas quais uma jogada é rejeitada (Fase 2).
data Erro
  = ForaDosLimites
  | CelulaFixa
  | ValorInvalido
  | ConflitoLinha
  | ConflitoColuna
  | ConflitoBloco
  deriving (Eq, Show)
