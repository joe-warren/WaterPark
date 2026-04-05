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
import Data.ByteString (ByteString)

type NamesAPI = "names" :> ReqBody '[PlainText] Text :> Post '[JSON] [Text]

names :: Server NamesAPI
names = liftIO . Eval.listModuleNames

type SolidAPI =  Capture "expr" Text :> ReqBody '[PlainText] Text :> Post '[OctetStream] ByteString

type GlbAPI = "glb" :> SolidAPI

glb :: Server GlbAPI
glb = (liftIO .) . Eval.genGLB


type StlAPI = "stl" :> SolidAPI

stl :: Server StlAPI
stl = (liftIO .) . Eval.genSTL

type GenerateAPI = "generate" :> (GlbAPI :<|> StlAPI)

type API = NamesAPI :<|> GenerateAPI

server = names :<|> glb :<|> stl

runServer :: IO ()
runServer = do
    putStrLn "Running"
    run 8080 $ serve (Proxy :: Proxy API) server
