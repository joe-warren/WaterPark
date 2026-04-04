module Server
    ( runServer
    ) where

import qualified Eval
import Data.Text (Text)
import Data.Text as T
import Data.Text.IO as T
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
runServer = run 8080 $ serve (Proxy :: Proxy API) server
