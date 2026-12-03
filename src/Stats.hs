-- | Estatísticas de um tabuleiro.
module Stats
  ( Estatisticas (..)
  , estatisticas
  ) where

import Model

-- | Número de células de cada tipo.
data Estatisticas = Estatisticas
  { nPistas :: Int
  , nPreenchidas :: Int
  , nVazias :: Int
  }
  deriving (Eq, Show)

-- | Conta as células de cada tipo com um único fold sobre o tabuleiro.
estatisticas :: Tabuleiro -> Estatisticas
estatisticas = foldr contar (Estatisticas 0 0 0) . concat
  where
    contar Vazia e = e {nVazias = nVazias e + 1}
    contar (Fixa _) e = e {nPistas = nPistas e + 1}
    contar (Preenchida _) e = e {nPreenchidas = nPreenchidas e + 1}
