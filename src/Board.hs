-- Regras do Sudoku como funções puras (sem IO).
-- As funções assumem um tabuleiro 9x9; 'bemFormado' verifica isso.
module Board
  ( -- * Acesso
    linha
  , coluna
  , bloco
  , celulaEm
  , celulasVazias
  , gruposDe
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

import Model

-- Acesso
-- Linha i (0 a 8).
linha :: Int -> Tabuleiro -> [Celula]
linha i t = t !! i

-- Coluna j (0 a 8).
coluna :: Int -> Tabuleiro -> [Celula]
coluna j t = map (!! j) t

-- As 9 células do bloco 3x3 que contém a posição dada.
bloco :: Posicao -> Tabuleiro -> [Celula]
bloco (l, c) t = foldr (++) [] (map linhaDoBloco [l0 .. l0 + 2])
  where
    l0 = 3 * (l `div` 3)
    c0 = 3 * (c `div` 3)
    linhaDoBloco i = take 3 (drop c0 (t !! i))

-- Célula numa posição; 'Nothing' se a posição estiver fora do tabuleiro.
celulaEm :: Posicao -> Tabuleiro -> Maybe Celula
celulaEm (l, c) t
  | l < 0 || l > 8 || c < 0 || c > 8 = Nothing
  | otherwise = Just (t !! l !! c)

-- Posições das células vazias, por ordem de leitura.
celulasVazias :: Tabuleiro -> [Posicao]
celulasVazias t = vazias 0 t
  where
    vazias _ [] = []
    vazias l (r : rs) = vaziasNaLinha l 0 r ++ vazias (l + 1) rs

    vaziasNaLinha _ _ [] = []
    vaziasNaLinha l c (Vazia : cs) = (l, c) : vaziasNaLinha l (c + 1) cs
    vaziasNaLinha l c (_ : cs) = vaziasNaLinha l (c + 1) cs

-- Divide uma lista em grupos de n elementos (o último pode ser menor).
gruposDe :: Int -> [a] -> [[a]]
gruposDe _ [] = []
gruposDe n xs = take n xs : gruposDe n (drop n xs)

-- Novo tabuleiro com a célula da posição dada substituída.
-- O original não é alterado; uma posição inválida não tem efeito.
-- Não verifica as regras do jogo (para isso, ver 'jogar').
substituir :: Posicao -> Celula -> Tabuleiro -> Tabuleiro
substituir (l, c) nova t = map substituirLinha (zip [0 ..] t)
  where
    substituirLinha (i, r) =
      map (\(j, x) -> if (i, j) == (l, c) then nova else x) (zip [0 ..] r)

-- Regras
-- Valores numéricos de uma lista de células (ignora as vazias).
valoresDe :: [Celula] -> [Int]
valoresDe [] = []
valoresDe (Vazia : cs) = valoresDe cs
valoresDe (Fixa n : cs) = n : valoresDe cs
valoresDe (Preenchida n : cs) = n : valoresDe cs

-- A lista não tem elementos repetidos.
semDuplicados :: Eq a => [a] -> Bool
semDuplicados [] = True
semDuplicados (x : xs) = x `notElem` xs && semDuplicados xs

-- Valores que ainda se podem colocar numa célula vazia: os que não aparecem na sua linha, coluna nem bloco. Lista vazia se a célula já tem
-- valor ou se a posição é inválida.
candidatos :: Tabuleiro -> Posicao -> [Int]
candidatos t p@(l, c) =
  case celulaEm p t of
    Just Vazia -> filter (\n -> n `notElem` usados) [1 .. 9]
    _ -> []
  where
    usados = valoresDe (linha l t ++ coluna c t ++ bloco p t)

-- 9 linhas de 9 células, com valores entre 1 e 9.
bemFormado :: Tabuleiro -> Bool
bemFormado t =
  length t == 9
    && all ((== 9) . length) t
    && all (all (`elem` [1 .. 9]) . valoresDe) t

-- Bem formado e sem valores repetidos em nenhuma linha, coluna ou bloco (pode ter células vazias).
tabuleiroValido :: Tabuleiro -> Bool
tabuleiroValido t =
  bemFormado t && all (semDuplicados . valoresDe) grupos
  where
    colunas = map (\j -> coluna j t) [0 .. 8]
    blocos = foldr (++) [] (map (\l -> map (\c -> bloco (l, c) t) [0, 3, 6]) [0, 3, 6])
    grupos = t ++ colunas ++ blocos

-- Válido e sem células vazias.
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
