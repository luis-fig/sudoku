module Main (main) where

import Board
import Data.Char (intToDigit)
<<<<<<< HEAD
import Data.List (intercalate)
import Model
import Parsing (lerTabuleiro)
import Solver
import Stats

-- Apresentação (funções puras que devolvem texto)
=======
import Model
import Parsing (lerTabuleiro)

>>>>>>> 2a26fe41d2fd42097b2fef22a86282c0bb455477
mostrarCelula :: Celula -> Char
mostrarCelula Vazia = '.'
mostrarCelula (Fixa n) = intToDigit n
mostrarCelula (Preenchida n) = intToDigit n
<<<<<<< HEAD
=======

mostrarTabuleiro :: Tabuleiro -> String
mostrarTabuleiro = unlines . map (map mostrarCelula)
>>>>>>> 2a26fe41d2fd42097b2fef22a86282c0bb455477

-- Divide uma lista em grupos de 3 (as linhas e as colunas de cada bloco).
em3 :: [a] -> [[a]]
em3 [] = []
em3 xs = take 3 xs : em3 (drop 3 xs)

-- Uma linha da grelha, com separadores entre blocos:
-- | 5 3 . | . 7 . | . . . |
mostrarLinha :: [Celula] -> String
mostrarLinha cs =
  "| " ++ intercalate " | " (map (unwords . map (\c -> [mostrarCelula c])) (em3 cs)) ++ " |"

separador :: String
separador = "+-------+-------+-------+"

-- O tabuleiro como grelha: uma linha de separação antes de cada grupo de 3 linhas e outra no fim.
mostrarTabuleiro :: Tabuleiro -> String
mostrarTabuleiro t =
  unlines (separador : concatMap (\banda -> map mostrarLinha banda ++ [separador]) (em3 t))

mostrarEstatisticas :: Estatisticas -> String
mostrarEstatisticas e =
  "Pistas: " ++ show (nPistas e)
    ++ ", preenchidas: " ++ show (nPreenchidas e)
    ++ ", vazias: " ++ show (nVazias e)

descrever :: Either Erro Tabuleiro -> String
descrever = either (("erro: " ++) . show) (const "ok")

-- Jogadas de demonstração: a primeira é válida; as outras devem falhar.
jogadasDemo :: [(Posicao, Int)]
jogadasDemo =
  [((0, 2), 4), ((0, 2), 5), ((0, 0), 9), ((0, 2), 10), ((9, 9), 1), ((0, 3), 8)]

mostrarJogada :: Tabuleiro -> (Posicao, Int) -> String
mostrarJogada t (p, n) = show p ++ " = " ++ show n ++ " -> " ++ descrever (jogar p n t)

-- IO
main :: IO ()
main = do
  conteudo <- readFile "data/puzzle.txt"
  case lerTabuleiro conteudo of
    Nothing -> putStrLn "Erro: ficheiro invalido."
<<<<<<< HEAD
    Just t -> demonstrar t

demonstrar :: Tabuleiro -> IO ()
demonstrar t = do
  putStrLn "Puzzle:"
  putStr (mostrarTabuleiro t)
  putStrLn (mostrarEstatisticas (estatisticas t))
  putStrLn "\nJogadas:"
  mapM_ (putStrLn . mostrarJogada t) jogadasDemo
  putStrLn ("\nDica: " ++ maybe "nenhuma" show (dica t))
  putStrLn ("Solucoes (ate 2): " ++ show (contarSolucoes 2 t))
  case resolver t of
    Nothing -> putStrLn "Sem solucao."
    Just s -> do
      putStrLn "\nSolucao:"
      putStr (mostrarTabuleiro s)
      putStrLn (mostrarEstatisticas (estatisticas s))
=======
    Just t -> do
      putStr (mostrarTabuleiro t)
      putStrLn ("Valido: " ++ show (tabuleiroValido t))
      putStrLn ("Resolvido: " ++ show (tabuleiroResolvido t))
      putStrLn ("Celulas vazias: " ++ show (length (celulasVazias t)))
      putStrLn ("Candidatos em (0,2): " ++ show (candidatos t (0, 2)))
>>>>>>> 2a26fe41d2fd42097b2fef22a86282c0bb455477
