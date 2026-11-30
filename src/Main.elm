module Main exposing (main)

import Browser exposing (UrlRequest(..))
import Browser.Navigation as Nav
import Element exposing (Element, alignBottom, alignTop, centerX, fill, height, link, maximum, padding, row, spaceEvenly, text, width)
import Page.Home as Home
import Page.NotFound as NotFound
import Route exposing (Route)
import Url


type Page
    = HomePage Home.Model
    | NotFound NotFound.Model


type alias Model =
    { page : Page
    , key : Nav.Key
    }


type Msg
    = HomeMsg Home.Msg
    | NotFoundMsg NotFound.Msg
    | LinkClicked Browser.UrlRequest
    | UrlChanged Url.Url


init : () -> Url.Url -> Nav.Key -> ( Model, Cmd Msg )
init _ url key =
    changeRouteTo (Route.fromUrl url) { key = key, page = NotFound () }


changeRouteTo : Maybe Route -> Model -> ( Model, Cmd Msg )
changeRouteTo maybeRoute model =
    case ( maybeRoute, model.page ) of
        ( Nothing, _ ) ->
            ( { model | page = NotFound () }, Cmd.none )

        ( Just Route.Home, HomePage _ ) ->
            ( model, Cmd.none )

        ( Just Route.Home, _ ) ->
            Home.init |> updateWith HomePage HomeMsg model


updateWith : (subModel -> Page) -> (subMsg -> Msg) -> Model -> ( subModel, Cmd subMsg ) -> ( Model, Cmd Msg )
updateWith toPage toMsg model ( subModel, subCmd ) =
    ( { model | page = toPage subModel }
    , Cmd.map toMsg subCmd
    )


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case ( msg, model.page ) of
        ( LinkClicked (Internal url), _ ) ->
            ( model, Nav.pushUrl model.key (Url.toString url) )

        ( LinkClicked (External href), _ ) ->
            ( model, Nav.load href )

        ( UrlChanged url, _ ) ->
            changeRouteTo (Route.fromUrl url) model

        ( HomeMsg subMsg, HomePage subModel ) ->
            Home.update subMsg subModel |> updateWith HomePage HomeMsg model

        ( _, _ ) ->
            ( model, Cmd.none )


subscriptions : Model -> Sub Msg
subscriptions _ =
    Sub.none


view : Model -> Browser.Document Msg
view model =
    let
        ( title, content ) =
            case model.page of
                NotFound subModel ->
                    let
                        ( t, c ) =
                            NotFound.view subModel
                    in
                    ( t, Element.map NotFoundMsg c )

                HomePage subModel ->
                    let
                        ( t, c ) =
                            Home.view subModel
                    in
                    ( t, Element.map HomeMsg c )
    in
    { title = title
    , body =
        [ Element.layout
            [ width fill
            , height fill
            ]
            (Element.column
                [ width fill
                , height fill
                ]
                [ header
                , content
                , footer
                ]
            )
        ]
    }


header : Element Msg
header =
    row
        [ alignTop
        , width (fill |> maximum 800)
        , spaceEvenly
        , centerX
        ]
        [ navBtn Route.Home "Home"
        ]


navBtn : Route -> String -> Element Msg
navBtn target label =
    link
        [ padding 10
        ]
        { url = Route.toUrl target
        , label = text label
        }


footer : Element Msg
footer =
    row
        [ alignBottom ]
        [ text "The footer"
        ]


main : Program () Model Msg
main =
    Browser.application
        { init = init
        , view = view
        , update = update
        , subscriptions = subscriptions
        , onUrlChange = UrlChanged
        , onUrlRequest = LinkClicked
        }
