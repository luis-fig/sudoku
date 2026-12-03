-- | Resolução de puzzles por backtracking (funções puras).
module Solver
  ( solucoes
  , resolver
  , contarSolucoes
  , solucaoUnica
  , dica
  ) where

import Board
import Data.List (minimumBy)
import Data.Maybe (listToMaybe)
import Data.Ord (comparing)
import Model

-- | A célula vazia com menos candidatos, juntamente com esses candidatos.
-- Escolher sempre a célula mais restrita reduz muito o número de tentativas.
-- 'Nothing' se não houver células vazias.
melhorCelula :: Tabuleiro -> Maybe (Posicao, [Int])
melhorCelula t =
  case [(p, candidatos t p) | p <- celulasVazias t] of
    [] -> Nothing
    opcoes -> Just (minimumBy (comparing (length . snd)) opcoes)

-- | Backtracking: experimenta cada candidato da melhor célula e continua
-- recursivamente. Se uma célula ficar sem candidatos, a lista de soluções
-- desse ramo é vazia e o backtracking passa ao candidato seguinte.
procurar :: Tabuleiro -> [Tabuleiro]
procurar t =
  case melhorCelula t of
    Nothing -> [t]
    Just (p, cs) -> concatMap (\n -> procurar (substituir p (Preenchida n) t)) cs

-- | Todas as soluções de um puzzle, geradas por demanda (lazy evaluation):
-- pedir só as primeiras não calcula as restantes. Um tabuleiro inválido
-- não tem soluções.
solucoes :: Tabuleiro -> [Tabuleiro]
solucoes t
  | tabuleiroValido t = procurar t
  | otherwise = []

-- | Uma solução do puzzle, se existir.
resolver :: Tabuleiro -> Maybe Tabuleiro
resolver = listToMaybe . solucoes

-- | Número de soluções, contando no máximo até ao limite dado
-- (basta @2@ para saber se o puzzle tem solução única).
contarSolucoes :: Int -> Tabuleiro -> Int
contarSolucoes limite = length . take limite . solucoes

-- | O puzzle tem exatamente uma solução.
solucaoUnica :: Tabuleiro -> Bool
solucaoUnica t = contarSolucoes 2 t == 1

-- | Uma dica: a primeira célula vazia (por ordem de leitura) que só admite
-- um valor, com esse valor. 'Nothing' se não houver nenhuma.
dica :: Tabuleiro -> Maybe (Posicao, Int)
dica t = listToMaybe [(p, n) | p <- celulasVazias t, [n] <- [candidatos t p]]
