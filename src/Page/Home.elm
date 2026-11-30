module Page.Home exposing (Model, Msg, init, update, view)

import Element exposing (Element, centerX, column, padding, px, row, text, width)
import Element.Input exposing (button)
import Html exposing (label)


type alias Model =
    { num : Int
    }


init : ( Model, Cmd Msg )
init =
    ( { num = 0 }, Cmd.none )


type Msg
    = Inc
    | Dec


update : Msg -> Model -> ( Model, Cmd msg )
update msg model =
    case msg of
        Inc ->
            ( { model | num = model.num + 1 }, Cmd.none )

        Dec ->
            ( { model | num = model.num - 1 }, Cmd.none )


view : Model -> ( String, Element Msg )
view model =
    ( "Home"
    , column
        [ width (px 300)
        , centerX
        ]
        [ row
            []
            [ cntBtn Inc "+"
            , text (String.fromInt model.num)
            , cntBtn Dec "-"
            ]
        ]
    )


cntBtn : Msg -> String -> Element Msg
cntBtn msg label =
    button
        [ padding 10 ]
        { onPress = Just msg
        , label = text label
        }
