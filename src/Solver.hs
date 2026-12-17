-- Resolução de puzzles por backtracking (funções puras).
module Solver
  ( solucoes
  , resolver
  , contarSolucoes
  , solucaoUnica
  , dica
  ) where

import Board
import Model

-- Opções (posição e candidatos) para uma lista de células vazias.
opcoesDe :: Tabuleiro -> [Posicao] -> [(Posicao, [Int])]
opcoesDe _ [] = []
opcoesDe t (p : ps) = (p, candidatos t p) : opcoesDe t ps

-- Entre duas opções, escolhe a que tem menos candidatos (em caso de empate, mantém a primeira).
melhorEntre :: (Posicao, [Int]) -> [(Posicao, [Int])] -> (Posicao, [Int])
melhorEntre atual [] = atual
melhorEntre atual@(_, cs) (prox@(_, ds) : resto)
  | length ds < length cs = melhorEntre prox resto
  | otherwise = melhorEntre atual resto

-- A célula vazia com menos candidatos, juntamente com esses candidatos.
-- Escolher sempre a célula mais restrita reduz muito o número de tentativas.
-- 'Nothing' se não houver células vazias.
melhorCelula :: Tabuleiro -> Maybe (Posicao, [Int])
melhorCelula t =
  case opcoesDe t (celulasVazias t) of
    [] -> Nothing
    (x : xs) -> Just (melhorEntre x xs)

-- Backtracking: experimenta cada candidato da melhor célula e continua recursivamente.
-- Se uma célula ficar sem candidatos, a lista de soluções desse ramo é vazia e o backtracking passa ao candidato seguinte.
procurar :: Tabuleiro -> [Tabuleiro]
procurar t =
  case melhorCelula t of
    Nothing -> [t]
    Just (p, cs) -> foldr (tentar p) [] cs
  where
    tentar p n resto = procurar (substituir p (Preenchida n) t) ++ resto

-- Todas as soluções de um puzzle, geradas por demanda (lazy evaluation):
-- pedir só as primeiras não calcula as restantes. Um tabuleiro inválido não tem soluções.
solucoes :: Tabuleiro -> [Tabuleiro]
solucoes t
  | tabuleiroValido t = procurar t
  | otherwise = []

-- Uma solução do puzzle, se existir.
resolver :: Tabuleiro -> Maybe Tabuleiro
resolver t =
  case solucoes t of
    [] -> Nothing
    (s : _) -> Just s

-- Número de soluções, contando no máximo até ao limite dado (basta "2" para saber se o puzzle tem solução única).
contarSolucoes :: Int -> Tabuleiro -> Int
contarSolucoes limite = length . take limite . solucoes

-- O puzzle tem exatamente uma solução.
solucaoUnica :: Tabuleiro -> Bool
solucaoUnica t = contarSolucoes 2 t == 1

-- Uma dica: a primeira célula vazia (por ordem de leitura) que só admite um valor, com esse valor. 'Nothing' se não houver nenhuma.
dica :: Tabuleiro -> Maybe (Posicao, Int)
dica t = primeira (celulasVazias t)
  where
    primeira [] = Nothing
    primeira (p : ps) =
      case candidatos t p of
        [n] -> Just (p, n)
        _ -> primeira ps
