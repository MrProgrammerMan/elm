module Page.Home exposing (Model, Msg, init, update, view)

import Element exposing (Element, centerX, column, el, fill, link, maximum, padding, paragraph, px, row, text, width)
import Element.Font exposing (size)
import Element.Input exposing (button)


type alias Model =
    { num : Int
    }


init : ( Model, Cmd Msg )
init =
    ( { num = 0 }, Cmd.none )


type Msg
    = Inc
    | Dec


update : Msg -> Model -> ( Model, Cmd Msg )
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
        [ width (fill |> maximum 1200)
        , centerX
        ]
        [ column
            []
            [ row
                []
                [ column
                    []
                    [ el [ size 40 ] (text "Hello, I'm Jonas")
                    , paragraph
                        []
                        [ text "I study "
                        , link [] { url = "https://oslomet.no/studier/tkd/dataingenior/", label = text "Software Engineerig at OsloMet" }
                        , text ", a course focusing on programming, mathematics, design philosophy and collaboration."
                        ]
                    ]
                ]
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
