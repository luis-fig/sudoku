-- Testes das Fases 1 a 3. Sem dependências externas: cada teste é um par (descrição, resultado). Executar com @cabal test@.
module Main (main) where

import Board
import Data.Either (isLeft)
import Model
import Parsing
import Solver
import Stats
import System.Exit (exitFailure, exitSuccess)

-- Dados de teste
textoPuzzle :: String
textoPuzzle =
  unlines
    [ "53..7...."
    , "6..195..."
    , ".98....6."
    , "8...6...3"
    , "4..8.3..1"
    , "7...2...6"
    , ".6....28."
    , "...419..5"
    , "....8..79"
    ]

textoSolucao :: String
textoSolucao =
  unlines
    [ "534678912"
    , "672195348"
    , "198342567"
    , "859761423"
    , "426853791"
    , "713924856"
    , "961537284"
    , "287419635"
    , "345286179"
    ]

-- A solução com 4 células em branco que se podem trocar entre si (1 e 3 nas linhas 3 e 4, colunas 5 e 8): tem exatamente 2 soluções.
textoMultiplo :: String
textoMultiplo =
  unlines
    [ "534678912"
    , "672195348"
    , "198342567"
    , "85976.42."
    , "42685.79."
    , "713924856"
    , "961537284"
    , "287419635"
    , "345286179"
    ]

-- Tabuleiro válido sem solução: a célula (0,8) não admite nenhum valor (a linha tem 1 a 8 e a coluna tem o 9).
textoSemSolucao :: String
textoSemSolucao = unlines (["12345678.", "........9"] ++ replicate 7 ".........")

carregar :: String -> Tabuleiro
carregar texto =
  case lerTabuleiro texto of
    Just t -> t
    Nothing -> error "Tabuleiro de teste invalido"

puzzle :: Tabuleiro
puzzle = carregar textoPuzzle

solucao :: Tabuleiro
solucao = carregar textoSolucao

multiplo :: Tabuleiro
multiplo = carregar textoMultiplo

semSolucao :: Tabuleiro
semSolucao = carregar textoSemSolucao

-- Só os valores numéricos, para comparar tabuleiros sem distinguir 'Fixa' de 'Preenchida'.
valores :: Tabuleiro -> [[Int]]
valores = map valoresDe

-- A dica do puzzle é uma célula que só admite o valor indicado.
dicaValida :: Bool
dicaValida =
  case dica puzzle of
    Just (p, n) -> candidatos puzzle p == [n]
    Nothing -> False

-- Aplica uma sequência de operações, parando no primeiro erro.
encadear :: [Tabuleiro -> Either Erro Tabuleiro] -> Tabuleiro -> Either Erro Tabuleiro
encadear [] t = Right t
encadear (f : fs) t =
  case f t of
    Left e -> Left e
    Right t' -> encadear fs t'

-- Testes
testes :: [(String, Bool)]
testes =
  [ -- Parsing
    ("lerTabuleiro: puzzle valido", lerTabuleiro textoPuzzle /= Nothing)
  , ("lerTabuleiro: 80 celulas", lerTabuleiro (take 80 (filter (/= '\n') textoPuzzle)) == Nothing)
  , ("lerTabuleiro: carater invalido", lerTabuleiro ('x' : drop 1 textoPuzzle) == Nothing)
  , ("guardar e carregar jogada", lerJogo (guardarJogo (substituir (0,2) (Preenchida 4) puzzle)) == Right (substituir (0,2) (Preenchida 4) puzzle))
  , ("jogo incompleto", isLeft (lerJogo "123"))
  , ("jogo com conflito", isLeft (lerJogo ("55" ++ replicate 79 '.')))
  , ("jogo com letra invalida", isLeft (lerJogo ('j' : replicate 80 '.')))
  , -- Acesso
    ("celulaEm: pista", celulaEm (0, 0) puzzle == Just (Fixa 5))
  , ("celulaEm: vazia", celulaEm (0, 2) puzzle == Just Vazia)
  , ("celulaEm: fora do tabuleiro", celulaEm (9, 0) puzzle == Nothing)
  , ("linha 0", valoresDe (linha 0 puzzle) == [5, 3, 7])
  , ("coluna 2", valoresDe (coluna 2 puzzle) == [8])
  , ("bloco (0,0)", valoresDe (bloco (0, 0) puzzle) == [5, 3, 6, 9, 8])
  , ("bloco: mesma resposta para posicoes do mesmo bloco", bloco (1, 2) puzzle == bloco (0, 0) puzzle)
  , ("celulasVazias: 51 no puzzle", length (celulasVazias puzzle) == 51)
  , ("celulasVazias: nenhuma na solucao", null (celulasVazias solucao))
  , -- Candidatos
    ("candidatos em (0,2)", candidatos puzzle (0, 2) == [1, 2, 4])
  , ("candidatos em (4,4)", candidatos puzzle (4, 4) == [5])
  , ("candidatos: celula ja preenchida", null (candidatos puzzle (0, 0)))
  , ("candidatos: posicao invalida", null (candidatos puzzle (9, 9)))
  , -- Validacao
    ("semDuplicados: sem repetidos", semDuplicados [1, 2, 3 :: Int])
  , ("semDuplicados: com repetidos", not (semDuplicados [1, 2, 1 :: Int]))
  , ("puzzle: valido mas nao resolvido", tabuleiroValido puzzle && not (tabuleiroResolvido puzzle))
  , ("solucao: resolvida", tabuleiroResolvido solucao)
  , ("tabuleiro sem linhas: mal formado", not (bemFormado []))
  , ("conflito na linha", not (tabuleiroValido (substituir (0, 2) (Preenchida 5) puzzle)))
  , ("conflito na coluna", not (tabuleiroValido (substituir (0, 3) (Preenchida 8) puzzle)))
  , ("conflito no bloco", not (tabuleiroValido (substituir (1, 1) (Preenchida 8) puzzle)))
  , -- Substituir
    ("substituir: coloca o valor", celulaEm (0, 2) (substituir (0, 2) (Preenchida 4) puzzle) == Just (Preenchida 4))
  , ("substituir: original nao muda", celulaEm (0, 2) puzzle == Just Vazia)
  , ("substituir: valor correto mantem a validade", tabuleiroValido (substituir (0, 2) (Preenchida 4) puzzle))
  , -- Jogar: casos normais
    ("jogar: valor valido", jogar (0, 2) 4 puzzle == Right (substituir (0, 2) (Preenchida 4) puzzle))
  , ("jogar: corrigir um valor do jogador", encadear [jogar (0, 2) 4, jogar (0, 2) 1] puzzle == Right (substituir (0, 2) (Preenchida 1) puzzle))
  , ("jogar: repetir o mesmo valor", encadear [jogar (0, 2) 4, jogar (0, 2) 4] puzzle == Right (substituir (0, 2) (Preenchida 4) puzzle))
  , -- Jogar: casos limite
    ("jogar: ultima coluna da primeira linha", jogar (0, 8) 2 puzzle == Right (substituir (0, 8) (Preenchida 2) puzzle))
  , ("jogar: primeira coluna da ultima linha", jogar (8, 0) 1 puzzle == Right (substituir (8, 0) (Preenchida 1) puzzle))
  , ("jogar: valor 9 em conflito", jogar (0, 8) 9 puzzle == Left ConflitoColuna)
  , -- Jogar: erros
    ("jogar: fora do tabuleiro", jogar (9, 9) 1 puzzle == Left ForaDosLimites)
  , ("jogar: posicao negativa", jogar (-1, 0) 1 puzzle == Left ForaDosLimites)
  , ("jogar: celula fixa", jogar (0, 0) 9 puzzle == Left CelulaFixa)
  , ("jogar: valor 0", jogar (0, 2) 0 puzzle == Left ValorInvalido)
  , ("jogar: valor 10", jogar (0, 2) 10 puzzle == Left ValorInvalido)
  , ("jogar: conflito na linha", jogar (0, 2) 5 puzzle == Left ConflitoLinha)
  , ("jogar: conflito na coluna", jogar (0, 3) 8 puzzle == Left ConflitoColuna)
  , ("jogar: conflito no bloco", jogar (1, 1) 8 puzzle == Left ConflitoBloco)
  , -- Apagar
    ("apagar: desfaz uma jogada", encadear [jogar (0, 2) 4, apagar (0, 2)] puzzle == Right puzzle)
  , ("apagar: celula fixa", apagar (0, 0) puzzle == Left CelulaFixa)
  , ("apagar: fora do tabuleiro", apagar (9, 9) puzzle == Left ForaDosLimites)
  , -- Solver
    ("resolver: encontra a solucao do puzzle",
      case resolver puzzle of
        Just s -> valores s == valores solucao
        Nothing -> False)
  , ("resolver: o resultado esta resolvido",
      case resolver puzzle of
        Just s -> tabuleiroResolvido s
        Nothing -> False)
  , ("resolver: mantem as pistas",
      case resolver puzzle of
        Just s -> celulaEm (0, 0) s == Just (Fixa 5)
        Nothing -> False)
  , ("resolver: tabuleiro ja resolvido", resolver solucao == Just solucao)
  , ("resolver: tabuleiro sem solucao", resolver semSolucao == Nothing)
  , ("resolver: tabuleiro invalido", resolver (substituir (0, 2) (Preenchida 5) puzzle) == Nothing)
  , ("contarSolucoes: puzzle com 1 solucao", contarSolucoes 2 puzzle == 1)
  , ("contarSolucoes: puzzle com 2 solucoes", contarSolucoes 5 multiplo == 2)
  , ("contarSolucoes: sem solucao", contarSolucoes 2 semSolucao == 0)
  , ("solucaoUnica: puzzle", solucaoUnica puzzle)
  , ("solucaoUnica: puzzle com 2 solucoes", not (solucaoUnica multiplo))
  , ("dica: celula com um unico candidato", dicaValida)
  , ("dica: nenhuma num tabuleiro completo", dica solucao == Nothing)
  , -- Estatisticas
    ("estatisticas: puzzle", estatisticas puzzle == Estatisticas 30 0 51)
  , ("estatisticas: solucao", estatisticas solucao == Estatisticas 81 0 0)
  , ("estatisticas: depois de uma jogada",
      case jogar (0, 2) 4 puzzle of
        Right t -> estatisticas t == Estatisticas 30 1 50
        Left _ -> False)
  ]

main :: IO ()
main = do
  let falhados = map fst (filter (not . snd) testes)
  putStrLn ("Testes executados: " ++ show (length testes))
  if null falhados
    then putStrLn "Todos os testes passaram." >> exitSuccess
    else do
      putStrLn "Testes falhados:"
      mapM_ (putStrLn . ("  - " ++)) falhados
      exitFailure

