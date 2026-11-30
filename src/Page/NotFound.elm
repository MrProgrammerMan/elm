module Page.NotFound exposing (Model, Msg, init, update, view)

import Element exposing (Element, text)


type alias Model =
    ()


type alias Msg =
    ()


init : ( Model, Cmd Msg )
init =
    ( (), Cmd.none )


update : Msg -> Model -> ( Model, Cmd Msg )
update _ _ =
    ( (), Cmd.none )


view : Model -> ( String, Element Msg )
view _ =
    ( "Not Found", text "404 Not Found" )
