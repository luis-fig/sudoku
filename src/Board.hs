<<<<<<< HEAD
=======
--As funções assumem um tabuleiro 9x9.
>>>>>>> 2a26fe41d2fd42097b2fef22a86282c0bb455477
module Board
  ( -- * Acesso
    linha
  , coluna
  , bloco
  , celulaEm
  , celulasVazias
  , substituir
    -- * Regras
  , valoresDe
  , semDuplicados
  , candidatos
  , bemFormado
  , tabuleiroValido
  , tabuleiroResolvido
    -- * Jogadas
  , jogar
  , apagar
  ) where

import Data.List (transpose)
import Model

-- Acesso
<<<<<<< HEAD
-- Linha i (0 a 8).
linha :: Int -> Tabuleiro -> [Celula]
linha i t = t !! i

-- Coluna j (0 a 8).
coluna :: Int -> Tabuleiro -> [Celula]
coluna j t = map (!! j) t

-- As 9 células do bloco 3x3 que contém a posição dada.
=======
--Linha i (0 a 8).
linha :: Int -> Tabuleiro -> [Celula]
linha i t = t !! i

--Coluna j (0 a 8).
coluna :: Int -> Tabuleiro -> [Celula]
coluna j t = map (!! j) t

--As 9 células do bloco 3x3 que contém a posição dada.
>>>>>>> 2a26fe41d2fd42097b2fef22a86282c0bb455477
bloco :: Posicao -> Tabuleiro -> [Celula]
bloco (l, c) t = [t !! i !! j | i <- [l0 .. l0 + 2], j <- [c0 .. c0 + 2]]
  where
    l0 = 3 * (l `div` 3)
    c0 = 3 * (c `div` 3)

<<<<<<< HEAD
-- Célula numa posição; 'Nothing' se a posição estiver fora do tabuleiro.
=======
--Célula numa posição; 'Nothing' se a posição estiver fora do tabuleiro.
>>>>>>> 2a26fe41d2fd42097b2fef22a86282c0bb455477
celulaEm :: Posicao -> Tabuleiro -> Maybe Celula
celulaEm (l, c) t
  | l < 0 || l > 8 || c < 0 || c > 8 = Nothing
  | otherwise = Just (t !! l !! c)

<<<<<<< HEAD
-- Posições das células vazias, por ordem de leitura.
=======
--Posições das células vazias, por ordem de leitura.
>>>>>>> 2a26fe41d2fd42097b2fef22a86282c0bb455477
celulasVazias :: Tabuleiro -> [Posicao]
celulasVazias t =
  [(l, c) | (l, r) <- zip [0 ..] t, (c, x) <- zip [0 ..] r, x == Vazia]

<<<<<<< HEAD
-- Novo tabuleiro com a célula da posição dada substituída.
-- O original não é alterado; uma posição inválida não tem efeito.
-- Não verifica as regras do jogo (para isso, ver 'jogar').
=======
--Novo tabuleiro com a célula da posição dada substituída.
>>>>>>> 2a26fe41d2fd42097b2fef22a86282c0bb455477
substituir :: Posicao -> Celula -> Tabuleiro -> Tabuleiro
substituir (l, c) nova t =
  [ [if (i, j) == (l, c) then nova else x | (j, x) <- zip [0 ..] r]
  | (i, r) <- zip [0 ..] t
  ]

-- Regras
<<<<<<< HEAD
-- Valores numéricos de uma lista de células (ignora as vazias).
=======
--Valores numéricos de uma lista de células (ignora as vazias).
>>>>>>> 2a26fe41d2fd42097b2fef22a86282c0bb455477
valoresDe :: [Celula] -> [Int]
valoresDe [] = []
valoresDe (Vazia : cs) = valoresDe cs
valoresDe (Fixa n : cs) = n : valoresDe cs
valoresDe (Preenchida n : cs) = n : valoresDe cs

<<<<<<< HEAD
-- A lista não tem elementos repetidos.
=======
--A lista não tem elementos repetidos.
>>>>>>> 2a26fe41d2fd42097b2fef22a86282c0bb455477
semDuplicados :: Eq a => [a] -> Bool
semDuplicados [] = True
semDuplicados (x : xs) = x `notElem` xs && semDuplicados xs

<<<<<<< HEAD
-- Valores que ainda se podem colocar numa célula vazia: os que não aparecem na sua linha, coluna nem bloco. Lista vazia se a célula já tem
-- valor ou se a posição é inválida.
=======
--Valores que ainda se podem colocar numa célula vazia: os que não aparecem na sua linha, coluna nem bloco. Lista vazia se a célula já tem valor ou se a posição é inválida.
>>>>>>> 2a26fe41d2fd42097b2fef22a86282c0bb455477
candidatos :: Tabuleiro -> Posicao -> [Int]
candidatos t p@(l, c) =
  case celulaEm p t of
    Just Vazia -> [n | n <- [1 .. 9], n `notElem` usados]
    _ -> []
  where
    usados = valoresDe (linha l t ++ coluna c t ++ bloco p t)

<<<<<<< HEAD
-- 9 linhas de 9 células, com valores entre 1 e 9.
=======
--9 linhas de 9 células, com valores entre 1 e 9.
>>>>>>> 2a26fe41d2fd42097b2fef22a86282c0bb455477
bemFormado :: Tabuleiro -> Bool
bemFormado t =
  length t == 9
    && all ((== 9) . length) t
    && all (`elem` [1 .. 9]) (concatMap valoresDe t)

<<<<<<< HEAD
-- Bem formado e sem valores repetidos em nenhuma linha, coluna ou bloco (pode ter células vazias).
=======
--Bem formado e sem valores repetidos em nenhuma linha, coluna ou bloco (pode ter células vazias).
>>>>>>> 2a26fe41d2fd42097b2fef22a86282c0bb455477
tabuleiroValido :: Tabuleiro -> Bool
tabuleiroValido t =
  bemFormado t && all (semDuplicados . valoresDe) grupos
  where
    blocos = [bloco (l, c) t | l <- [0, 3, 6], c <- [0, 3, 6]]
    grupos = t ++ transpose t ++ blocos

<<<<<<< HEAD
-- Válido e sem células vazias.
=======
--Válido e sem células vazias.
>>>>>>> 2a26fe41d2fd42097b2fef22a86282c0bb455477
tabuleiroResolvido :: Tabuleiro -> Bool
tabuleiroResolvido t = tabuleiroValido t && null (celulasVazias t)

-- Jogadas

-- Coloca o valor @n@ na posição dada.
-- Devolve o novo tabuleiro ou o primeiro erro encontrado: posição fora do tabuleiro, célula fixa, valor fora de 1..9, ou valor já presente na linha,
-- coluna ou bloco. Um valor colocado pelo jogador pode ser corrigido.
jogar :: Posicao -> Int -> Tabuleiro -> Either Erro Tabuleiro
jogar p@(l, c) n t =
  case celulaEm p t of
    Nothing -> Left ForaDosLimites
    Just (Fixa _) -> Left CelulaFixa
    Just _
      | n < 1 || n > 9 -> Left ValorInvalido
      | n `elem` valoresDe (linha l sem) -> Left ConflitoLinha
      | n `elem` valoresDe (coluna c sem) -> Left ConflitoColuna
      | n `elem` valoresDe (bloco p sem) -> Left ConflitoBloco
      | otherwise -> Right (substituir p (Preenchida n) t)
  where
    -- Tabuleiro sem o valor atual da célula, para não conflituar com ele.
    sem = substituir p Vazia t

-- Apaga o valor colocado pelo jogador. As pistas não podem ser apagadas.
apagar :: Posicao -> Tabuleiro -> Either Erro Tabuleiro
apagar p t =
  case celulaEm p t of
    Nothing -> Left ForaDosLimites
    Just (Fixa _) -> Left CelulaFixa
    Just _ -> Right (substituir p Vazia t)
