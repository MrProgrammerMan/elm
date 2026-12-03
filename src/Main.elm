module Main exposing (main)

import Browser exposing (UrlRequest(..))
import Browser.Navigation as Nav
import Element exposing (Element, alignBottom, alignTop, centerX, fill, height, link, maximum, padding, row, spaceEvenly, text, width)
import Element.Font as Font exposing (Font, size)
import Page.Home as Home
import Page.NotFound as NotFound
import Route exposing (Route)
import Url



--- TYPES ---


type Page
    = HomePage Home.Model
    | NotFoundPage NotFound.Model


type alias Model =
    { page : Page
    , key : Nav.Key
    }


type Msg
    = LinkClicked Browser.UrlRequest
    | UrlChanged Url.Url
    | HomeMsg Home.Msg
    | NotFoundMsg NotFound.Msg



--- INIT ---


init : () -> Url.Url -> Nav.Key -> ( Model, Cmd Msg )
init _ url key =
    changeRouteTo
        (Route.fromUrl url)
        { key = key, page = NotFoundPage (Tuple.first NotFound.init) }



--- UPDATE ---


changeRouteTo : Maybe Route -> Model -> ( Model, Cmd Msg )
changeRouteTo maybeRoute model =
    case ( maybeRoute, model.page ) of
        ( Nothing, _ ) ->
            NotFound.init |> updateWith NotFoundPage NotFoundMsg model

        ( Just Route.Home, HomePage _ ) ->
            ( model, Cmd.none )

        ( Just Route.Home, _ ) ->
            Home.init |> updateWith HomePage HomeMsg model


updateWith : (subModel -> Page) -> (subMsg -> Msg) -> Model -> ( subModel, Cmd subMsg ) -> ( Model, Cmd Msg )
updateWith liftPage liftMsg model ( subModel, subCmd ) =
    ( { model | page = liftPage subModel }
    , Cmd.map liftMsg subCmd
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

        ( NotFoundMsg subMsg, NotFoundPage subModel ) ->
            NotFound.update subMsg subModel |> updateWith NotFoundPage NotFoundMsg model

        -- A message for another page
        ( _, _ ) ->
            ( model, Cmd.none )



--- VIEW ---


viewWith : (subMsg -> Msg) -> ( String, Element subMsg ) -> ( String, Element Msg )
viewWith liftMsg ( title, subView ) =
    ( title
    , Element.map liftMsg subView
    )


view : Model -> Browser.Document Msg
view model =
    let
        ( title, content ) =
            case model.page of
                NotFoundPage subModel ->
                    NotFound.view subModel |> viewWith NotFoundMsg

                HomePage subModel ->
                    Home.view subModel |> viewWith HomeMsg
    in
    { title = title
    , body =
        [ Element.layout
            [ width fill
            , height fill
            , Font.family [ Font.typeface "JetBrains Mono", Font.monospace ]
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
        ]
        [ navBtn Route.Home "Home"
        , navBtn Route.Home "About"
        , navBtn Route.Home "Portfolio"
        , navBtn Route.Home "Contact"
        , navBtn Route.Home "Blog"
        ]


navBtn : Route -> String -> Element Msg
navBtn target label =
    link
        [ padding 15
        , size 14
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
        , subscriptions = \_ -> Sub.none
        , onUrlChange = UrlChanged
        , onUrlRequest = LinkClicked
        }
