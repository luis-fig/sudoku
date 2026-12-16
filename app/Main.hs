module Main (main) where

import Board
import Data.Char (digitToInt, intToDigit)
import Data.List (intercalate)
import Model
import Parsing
import System.IO (hFlush, isEOF, stdout, readFile')
import System.IO.Error (tryIOError)
import Solver
import Stats

-- Apresentação (funções puras que devolvem texto)

mostrarCelula :: Celula -> String
mostrarCelula Vazia = ". "
mostrarCelula (Fixa n) = [intToDigit n, ' ']
mostrarCelula (Preenchida n) = [intToDigit n, '*']

-- Divide uma lista em grupos de 3 (as linhas e as colunas de cada bloco).
em3 :: [a] -> [[a]]
em3 [] = []
em3 xs = take 3 xs : em3 (drop 3 xs)

-- Uma linha da grelha, com separadores entre blocos:
-- | 5  3  4* | .  7  .  | .  .  .  |
mostrarLinha :: [Celula] -> String
mostrarLinha cs =
  "| " ++ intercalate " | " (map (unwords . map mostrarCelula) (em3 cs)) ++ " |"

separador :: String
separador = "+----------+----------+----------+"

-- O tabuleiro como grelha: uma linha de separação antes de cada grupo de 3 linhas e outra no fim.
mostrarTabuleiro :: Tabuleiro -> String
mostrarTabuleiro t =
  unlines (separador : concatMap (\banda -> map mostrarLinha banda ++ [separador]) (em3 t))

mostrarEstatisticas :: Estatisticas -> String
mostrarEstatisticas e =
  "Pistas: " ++ show (nPistas e)
    ++ ", preenchidas: " ++ show (nPreenchidas e)
    ++ ", vazias: " ++ show (nVazias e)


-- Na solução, só as jogadas do jogador levam asterisco.
mostrarSolucao :: Tabuleiro -> Tabuleiro -> Tabuleiro
mostrarSolucao = zipWith (zipWith combinar)
  where
    combinar Vazia (Preenchida n) = Fixa n
    combinar original _ = original

main :: IO ()
main = do
  resultado <- tryIOError (readFile' "data/puzzle.txt")
  case resultado of
    Left _ -> putStrLn "Erro ao ler data/puzzle.txt."
    Right texto -> case lerTabuleiro texto of
      Just t | tabuleiroValido t -> menu t
      _ -> putStrLn "Puzzle invalido."

ficheiro :: FilePath
ficheiro = "data/jogo.txt"

menu :: Tabuleiro -> IO ()
menu t = do
  putStrLn "* = jogada do jogador"
  putStr (mostrarTabuleiro t)
  putStrLn (mostrarEstatisticas (estatisticas t))
  if tabuleiroResolvido t then putStrLn "Sudoku resolvido!" else return ()
  putStrLn "jogar L C N | apagar L C | dica | resolver | guardar | carregar | sair"
  putStr "Linha, coluna e valor de 1 a 9 > "
  hFlush stdout
  fim <- isEOF
  if fim then return () else do
    comando <- getLine
    case words comando of
      ["jogar", [l], [c], [n]] | validos [l,c,n] ->
        aplicar (jogar (pos l c) (digitToInt n) t)
      ["apagar", [l], [c]] | validos [l,c] ->
        aplicar (apagar (pos l c) t)
      ["dica"] -> case dica t of
        Nothing -> avisar "Sem dica disponivel."
        Just ((l,c), n) -> avisar ("Sugestao: jogar " ++ unwords (map show [l+1,c+1,n]))
      ["resolver"] -> case resolver t of
        Nothing -> avisar "Sem solucao para as jogadas atuais."
        Just s -> putStrLn "Solucao:" >> putStr (mostrarTabuleiro (mostrarSolucao t s)) >> menu t
      ["guardar"] -> do
        resultado <- tryIOError (writeFile ficheiro (guardarJogo t))
        case resultado of
          Left _ -> avisar "Erro ao guardar o jogo."
          Right () -> avisar "Jogo guardado."
      ["carregar"] -> do
        resultado <- tryIOError (readFile' ficheiro)
        case resultado of
          Left _ -> avisar "Erro ao ler o jogo guardado."
          Right texto -> either avisar menu (lerJogo texto)
      ["sair"] -> return ()
      _ -> avisar "Comando invalido."
  where
    validos = all (\ch -> ch >= '1' && ch <= '9')
    pos l c = (digitToInt l - 1, digitToInt c - 1)
    avisar msg = putStrLn msg >> menu t
    aplicar = either (avisar . show) menu


