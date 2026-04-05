module Eval 
( listModuleNames
, genGLB
, genSTL
) where

import Data.Text (Text)
import qualified Data.Text as T 

import GHC
import GHC.Driver.Config.Diagnostic
import GHC.Driver.Errors
import GHC.Driver.Errors.Types
import GHC.Driver.Monad
import GHC.Plugins hiding (exprType)
import GHC.Runtime.Interpreter
import GHC.Utils.Exception

import Unsafe.Coerce (unsafeCoerce)
import GHC.Paths (libdir)
import Data.Text (Text)
import qualified Data.Text as T
import qualified Data.Text.IO as T
import System.IO.Temp (withSystemTempFile, emptySystemTempFile)
import System.IO (hFlush, hClose)
import qualified Data.ByteString as BS
import qualified Waterfall as W
renderName = renderWithContext defaultSDocContext . ppr 

renderType = renderWithContext defaultSDocContext . ppr 

inModule :: ModuleName -> Name -> Bool
inModule modName n = (moduleName <$> nameModule_maybe n) == Just modName

filterType :: GhcMonad m => String -> Name -> m [Name]
filterType expTy n = do
  ty <- exprType TM_Default (renderName n) 
  if renderType ty == expTy
    then return [n]
    else return mempty


modName :: ModuleName
modName = mkModuleName "Main"

withinGhcContext :: Text -> Ghc a -> IO a
withinGhcContext fileContents action = withSystemTempFile "module.hs" $ \filepath h -> do
  T.putStrLn fileContents
  T.hPutStr h fileContents
  hClose h
  defaultErrorHandler defaultFatalMessager defaultFlushOut $ do
    runGhc (Just libdir) $ do
        dflags <- getSessionDynFlags
        -- If we want to make GHC interpret our code on the fly, we
        -- ought to set those two flags, otherwise we
        -- wouldn't be able to use 'setContext' below
        setSessionDynFlags $ dflags 
            { ghcLink   = LinkInMemory
            , ghcMode = CompManager
            , verbosity = 1
            , backend = interpreterBackend 
            }
        setTargets =<< sequence [guessTarget filepath Nothing Nothing]
        load LoadAllTargets
        -- Bringing the module into the context
        setContext [IIModule $ modName]
        action

listModuleNames :: Text -> IO [Text]
listModuleNames fileContents = withinGhcContext fileContents $ do
        names <- getNamesInScope
        let namesInModule = filter (inModule modName) names
        validSolids <- concat <$> traverse (filterType "Solid") namesInModule
        return (T.pack . renderName <$> validSolids)

genSolid :: FilePath -> (FilePath -> W.Solid -> IO ()) -> Text -> Text -> IO BS.ByteString
genSolid fp action expression fileContents = do
  tempFile <- emptySystemTempFile fp
  withinGhcContext fileContents $ do
    solid <- unsafeCoerce <$> compileExpr (T.unpack expression)
    liftIO $ action tempFile solid
    liftIO $ BS.readFile tempFile

genGLB :: Text -> Text -> IO BS.ByteString
genGLB = genSolid "solid.glb" (W.writeGLB 0.01)

genSTL :: Text -> Text -> IO BS.ByteString
genSTL = genSolid "solid.stl" (W.writeSTL 0.01)