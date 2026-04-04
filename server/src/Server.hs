module Server
    ( runServer
    ) where

import qualified Eval
import Data.Text (Text)
import qualified Data.Text as T
import qualified Data.Text.IO as T
import Control.Monad (void)
import Servant.API
import Servant.Server
import Control.Monad.IO.Class (liftIO)
import Network.Wai
import Network.Wai.Handler.Warp
import Data.Proxy (Proxy (..))


type NamesAPI = "names" :> ReqBody '[PlainText] Text :> Post '[JSON] [Text]

names :: Server NamesAPI
names = liftIO . Eval.listModuleNames

type API = NamesAPI 

server = names

runServer :: IO ()
runServer = do
    putStrLn "Running"
    run 8080 $ serve (Proxy :: Proxy API) server
