-- Leitura de um tabuleiro a partir de texto.
-- Formato: 81 caracteres. Os dígitos de 1 a 9 são pistas; "." ou "0" são células vazias.
-- Espaços e mudanças de linha são ignorados.
module Parsing (lerTabuleiro, lerJogo, guardarJogo) where

import Board (tabuleiroValido)

import Data.Char (digitToInt, intToDigit, isSpace, chr, ord)
import Model

celulaDeChar :: Char -> Maybe Celula
celulaDeChar ch
  | ch == '.' || ch == '0' = Just Vazia
  | ch `elem` ['1' .. '9'] = Just (Fixa (digitToInt ch))
  | otherwise = Nothing

-- 'Nothing' se houver caracteres inválidos ou se o número de células não for 81.
lerTabuleiro :: String -> Maybe Tabuleiro
lerTabuleiro = lerCom celulaDeChar

lerCom :: (Char -> Maybe Celula) -> String -> Maybe Tabuleiro
lerCom converter texto = do
  cels <- mapM converter (filter (not . isSpace) texto)
  if length cels == 81 then Just (dividir cels) else Nothing
  where
    dividir [] = []
    dividir xs = take 9 xs : dividir (drop 9 xs)

-- Os dígitos são pistas. As letras a..i representam jogadas de 1 a 9.
guardarJogo :: Tabuleiro -> String
guardarJogo = unlines . map (map escrever)
  where
    escrever Vazia = '.'
    escrever (Fixa n) = intToDigit n
    escrever (Preenchida n) = chr (ord 'a' + n - 1)

lerJogo :: String -> Either String Tabuleiro
lerJogo texto =
  case lerCom converter texto of
    Nothing -> Left "Formato de jogo invalido."
    Just t
      | tabuleiroValido t -> Right t
      | otherwise -> Left "O tabuleiro tem valores repetidos."
  where
    converter ch
      | ch >= 'a' && ch <= 'i' = Just (Preenchida (ord ch - ord 'a' + 1))
      | otherwise = celulaDeChar ch
