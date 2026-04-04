module Lib
    ( someFunc
    ) where

import qualified Eval
import Data.Text.IO as T
import Control.Monad (void)

someFunc :: IO ()
someFunc = void . traverse T.putStrLn =<< Eval.listModuleNames "input.hs"
