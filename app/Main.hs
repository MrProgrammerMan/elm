{-# LANGUAGE DataKinds #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TypeOperators #-}

module Main (main) where

import Data.Aeson (ToJSON)
import Data.Text (Text)
import GHC.Generics (Generic)
import Network.HTTP.Types (status404)
import Network.Wai (Application, responseLBS)
import Network.Wai.Application.Static (defaultWebAppSettings)
import Network.Wai.Handler.Warp (run)
import Servant
import WaiAppStatic.Types (LookupResult (..), StaticSettings (..), unsafeToPiece)

data Health = Health
  { status :: Text,
    version :: Text
  }
  deriving (Generic)

instance ToJSON Health

type ApiRoutes =
  "health" :> Get '[JSON] Health
    :<|> "hello" :> Capture "name" Text :> Get '[JSON] Text

type API =
  "api" :> (ApiRoutes :<|> Raw) -- Raw here = API 404
    :<|> Raw -- everything else = SPA

apiServer :: Server ApiRoutes
apiServer = health :<|> hello
  where
    health = pure (Health "ok" "0.1.0")
    hello name = pure ("Hello, " <> name <> "!")

server :: Server API
server =
  (apiServer :<|> Tagged apiNotFound)
    :<|> serveDirectoryWith spaSettings

spaSettings :: StaticSettings
spaSettings = base {ssLookupFile = lookupOrIndex}
  where
    base = defaultWebAppSettings "dist"
    lookupOrIndex pieces = do
      result <- ssLookupFile base pieces
      case result of
        LRNotFound -> ssLookupFile base [unsafeToPiece "index.html"]
        found -> pure found

apiNotFound :: Application
apiNotFound _ respond =
  respond $
    responseLBS
      status404
      [("Content-Type", "application/json")]
      "{\"error\":\"not found\"}"

main :: IO ()
main = do
  putStrLn "Serving ./static on http://localhost:8080"
  run 8080 (serve (Proxy :: Proxy API) server)
