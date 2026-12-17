-- Leitura de um tabuleiro a partir de texto.
-- Formato: 81 caracteres. Os dígitos de 1 a 9 são pistas; "." ou "0" são células vazias.
-- Espaços e mudanças de linha são ignorados.
module Parsing (lerTabuleiro, lerJogo, guardarJogo) where

import Board (gruposDe, tabuleiroValido)
import Data.Char (isSpace)
import Model

celulaDeChar :: Char -> Maybe Celula
celulaDeChar ch
  | ch == '.' || ch == '0' = Just Vazia
  | ch >= '1' && ch <= '9' = Just (Fixa (read [ch]))
  | otherwise = Nothing

-- 'Nothing' se houver caracteres inválidos ou se o número de células não for 81.
lerTabuleiro :: String -> Maybe Tabuleiro
lerTabuleiro = lerCom celulaDeChar

lerCom :: (Char -> Maybe Celula) -> String -> Maybe Tabuleiro
lerCom converter texto =
  case converterTodos converter (filter (not . isSpace) texto) of
    Just cels
      | length cels == 81 -> Just (gruposDe 9 cels)
    _ -> Nothing
  where
    converterTodos _ [] = Just []
    converterTodos f (ch : chs) =
      case f ch of
        Nothing -> Nothing
        Just c ->
          case converterTodos f chs of
            Nothing -> Nothing
            Just cs -> Just (c : cs)

-- Os dígitos são pistas. As letras a..i representam jogadas de 1 a 9.
guardarJogo :: Tabuleiro -> String
guardarJogo = unlines . map (map escrever)
  where
    escrever Vazia = '.'
    escrever (Fixa n) = digitos !! (n - 1)
    escrever (Preenchida n) = letras !! (n - 1)
    digitos = "123456789"
    letras = "abcdefghi"

lerJogo :: String -> Either String Tabuleiro
lerJogo texto =
  case lerCom converter texto of
    Nothing -> Left "Formato de jogo invalido."
    Just t
      | tabuleiroValido t -> Right t
      | otherwise -> Left "O tabuleiro tem valores repetidos."
  where
    converter ch =
      case lookup ch letras of
        Just n -> Just (Preenchida n)
        Nothing -> celulaDeChar ch
    letras = zip "abcdefghi" [1 .. 9]
