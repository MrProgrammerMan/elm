module Route exposing (Route(..), fromUrl, toUrl)

import Url exposing (Url)
import Url.Parser as Parser exposing (Parser, oneOf, top)


type Route
    = Home


parser : Parser (Route -> a) a
parser =
    oneOf
        [ Parser.map Home top
        ]


fromUrl : Url -> Maybe Route
fromUrl url =
    Parser.parse parser url


toUrl : Route -> String
toUrl route =
    case route of
        Home ->
            "/"
