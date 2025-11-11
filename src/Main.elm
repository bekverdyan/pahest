module Main exposing (..)

import Browser
import Html exposing (Html, div, h1, h2, h3, p, img, input, button, text, span)
import Html.Attributes exposing (style, src, alt, placeholder, value)
import Html.Events exposing (onInput, onClick)
import Http
import Json.Decode as Decode exposing (Decoder, field, string, int, float)


-- MAIN


main : Program () Model Msg
main =
    Browser.element
        { init = init
        , view = view
        , update = update
        , subscriptions = subscriptions
        }


-- MODEL


type alias Film =
    { id : String
    , title : String
    , year : Int
    , director : String
    , genre : String
    , rating : Float
    , description : String
    , poster : String
    }


type alias Model =
    { films : List Film
    , status : Status
    , searchQuery : String
    , selectedFilm : Maybe Film
    }


type Status
    = Loading
    | Success
    | Failure Http.Error


init : () -> ( Model, Cmd Msg )
init _ =
    ( { films = [], status = Loading, searchQuery = "", selectedFilm = Nothing }
    , fetchFilms
    )


-- UPDATE


type Msg
    = GotFilms (Result Http.Error (List Film))
    | SearchInput String
    | SelectFilm Film
    | ClosePopup


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotFilms result ->
            case result of
                Ok films ->
                    ( { model | films = films, status = Success }, Cmd.none )

                Err error ->
                    ( { model | status = Failure error }, Cmd.none )

        SearchInput query ->
            ( { model | searchQuery = query }, Cmd.none )

        SelectFilm film ->
            ( { model | selectedFilm = Just film }, Cmd.none )

        ClosePopup ->
            ( { model | selectedFilm = Nothing }, Cmd.none )


-- SUBSCRIPTIONS


subscriptions : Model -> Sub Msg
subscriptions model =
    Sub.none


-- HTTP


fetchFilms : Cmd Msg
fetchFilms =
    Http.get
        { url = "http://localhost:3000/films"
        , expect = Http.expectJson GotFilms filmsDecoder
        }


filmsDecoder : Decoder (List Film)
filmsDecoder =
    Decode.list filmDecoder


filmDecoder : Decoder Film
filmDecoder =
    Decode.map8 Film
        (field "id" string)
        (field "title" string)
        (field "year" int)
        (field "director" string)
        (field "genre" string)
        (field "rating" float)
        (field "description" string)
        (field "poster" string)


-- HELPERS


filterFilms : String -> List Film -> List Film
filterFilms query films =
    if String.isEmpty query then
        films

    else
        let
            lowerQuery =
                String.toLower query
        in
        List.filter
            (\film ->
                String.contains lowerQuery (String.toLower film.title)
                    || String.contains lowerQuery (String.toLower film.director)
                    || String.contains lowerQuery (String.toLower film.genre)
            )
            films


errorToString : Http.Error -> String
errorToString error =
    case error of
        Http.BadUrl url ->
            "Bad URL: " ++ url

        Http.Timeout ->
            "Request timed out"

        Http.NetworkError ->
            "Network error - check if json-server is running on port 3000"

        Http.BadStatus status ->
            "Bad status: " ++ String.fromInt status

        Http.BadBody body ->
            "Bad body: " ++ body


-- VIEW


view : Model -> Html Msg
view model =
    div
        [ style "font-family" "Arial, sans-serif"
        , style "padding" "20px"
        , style "background-color" "#f5f5f5"
        , style "min-height" "100vh"
        ]
        [ h1
            [ style "text-align" "center"
            , style "color" "#333"
            , style "margin-bottom" "20px"
            ]
            [ text "Film Store" ]
        , viewSearchBar model
        , viewContent model
        , viewPopup model
        ]


viewSearchBar : Model -> Html Msg
viewSearchBar model =
    div
        [ style "max-width" "600px"
        , style "margin" "0 auto 30px auto"
        ]
        [ input
            [ placeholder "Search films by title, director, or genre..."
            , value model.searchQuery
            , onInput SearchInput
            , style "width" "100%"
            , style "padding" "12px 20px"
            , style "font-size" "16px"
            , style "border" "2px solid #ddd"
            , style "border-radius" "25px"
            , style "outline" "none"
            , style "box-sizing" "border-box"
            , style "transition" "border-color 0.3s"
            ]
            []
        ]


viewContent : Model -> Html Msg
viewContent model =
    case model.status of
        Loading ->
            div
                [ style "text-align" "center"
                , style "padding" "40px"
                , style "font-size" "18px"
                , style "color" "#666"
                ]
                [ text "Loading films..." ]

        Failure error ->
            div
                [ style "text-align" "center"
                , style "padding" "40px"
                ]
                [ div
                    [ style "font-size" "20px"
                    , style "color" "#d32f2f"
                    , style "margin-bottom" "16px"
                    ]
                    [ text "Failed to load films" ]
                , div
                    [ style "font-size" "16px"
                    , style "color" "#666"
                    , style "background-color" "#ffebee"
                    , style "padding" "16px"
                    , style "border-radius" "8px"
                    , style "max-width" "600px"
                    , style "margin" "0 auto"
                    , style "border-left" "4px solid #d32f2f"
                    ]
                    [ text (errorToString error) ]
                ]

        Success ->
            let
                filteredFilms =
                    filterFilms model.searchQuery model.films
            in
            if List.isEmpty filteredFilms then
                div
                    [ style "text-align" "center"
                    , style "padding" "40px"
                    , style "font-size" "18px"
                    , style "color" "#666"
                    ]
                    [ text ("No films found matching \"" ++ model.searchQuery ++ "\"") ]

            else
                div
                    [ style "display" "grid"
                    , style "grid-template-columns" "repeat(auto-fill, minmax(300px, 1fr))"
                    , style "gap" "20px"
                    , style "max-width" "1200px"
                    , style "margin" "0 auto"
                    ]
                    (List.map viewFilmCard filteredFilms)


viewFilmCard : Film -> Html Msg
viewFilmCard film =
    div
        [ onClick (SelectFilm film)
        , style "background-color" "white"
        , style "border-radius" "8px"
        , style "box-shadow" "0 2px 8px rgba(0,0,0,0.1)"
        , style "overflow" "hidden"
        , style "transition" "transform 0.2s"
        , style "cursor" "pointer"
        ]
        [ img
            [ src film.poster
            , alt film.title
            , style "width" "100%"
            , style "height" "450px"
            , style "object-fit" "cover"
            ]
            []
        , div
            [ style "padding" "16px" ]
            [ h2
                [ style "margin" "0 0 8px 0"
                , style "color" "#333"
                , style "font-size" "20px"
                ]
                [ text film.title ]
            , div
                [ style "display" "flex"
                , style "justify-content" "space-between"
                , style "margin-bottom" "8px"
                , style "color" "#666"
                , style "font-size" "14px"
                ]
                [ text (String.fromInt film.year)
                , text ("★ " ++ String.fromFloat film.rating)
                ]
            , p
                [ style "margin" "0 0 8px 0"
                , style "color" "#666"
                , style "font-size" "14px"
                ]
                [ text ("Director: " ++ film.director) ]
            , p
                [ style "margin" "0 0 12px 0"
                , style "color" "#666"
                , style "font-size" "14px"
                , style "font-weight" "bold"
                ]
                [ text film.genre ]
            , p
                [ style "margin" "0"
                , style "color" "#555"
                , style "font-size" "14px"
                , style "line-height" "1.4"
                ]
                [ text film.description ]
            ]
        ]


viewPopup : Model -> Html Msg
viewPopup model =
    case model.selectedFilm of
        Nothing ->
            text ""

        Just film ->
            div
                [ onClick ClosePopup
                , style "position" "fixed"
                , style "top" "0"
                , style "left" "0"
                , style "width" "100%"
                , style "height" "100%"
                , style "background-color" "rgba(0, 0, 0, 0.8)"
                , style "display" "flex"
                , style "justify-content" "center"
                , style "align-items" "center"
                , style "z-index" "1000"
                , style "padding" "20px"
                , style "box-sizing" "border-box"
                ]
                [ div
                    [ style "background-color" "white"
                    , style "border-radius" "12px"
                    , style "max-width" "800px"
                    , style "width" "100%"
                    , style "max-height" "90vh"
                    , style "overflow-y" "auto"
                    , style "position" "relative"
                    ]
                    [ button
                        [ onClick ClosePopup
                        , style "position" "absolute"
                        , style "top" "16px"
                        , style "right" "16px"
                        , style "background-color" "transparent"
                        , style "border" "none"
                        , style "font-size" "32px"
                        , style "cursor" "pointer"
                        , style "color" "#666"
                        , style "width" "40px"
                        , style "height" "40px"
                        , style "display" "flex"
                        , style "align-items" "center"
                        , style "justify-content" "center"
                        , style "border-radius" "50%"
                        , style "transition" "background-color 0.2s"
                        ]
                        [ text "×" ]
                    , div
                        [ style "display" "flex"
                        , style "flex-direction" "column"
                        , style "gap" "20px"
                        ]
                        [ img
                            [ src film.poster
                            , alt film.title
                            , style "width" "100%"
                            , style "max-height" "400px"
                            , style "object-fit" "cover"
                            , style "border-radius" "12px 12px 0 0"
                            ]
                            []
                        , div
                            [ style "padding" "0 24px 24px 24px" ]
                            [ h2
                                [ style "margin" "0 0 16px 0"
                                , style "color" "#333"
                                , style "font-size" "28px"
                                ]
                                [ text film.title ]
                            , div
                                [ style "display" "flex"
                                , style "gap" "20px"
                                , style "margin-bottom" "16px"
                                , style "flex-wrap" "wrap"
                                ]
                                [ div []
                                    [ span
                                        [ style "color" "#666"
                                        , style "font-weight" "bold"
                                        ]
                                        [ text "Year: " ]
                                    , text (String.fromInt film.year)
                                    ]
                                , div []
                                    [ span
                                        [ style "color" "#666"
                                        , style "font-weight" "bold"
                                        ]
                                        [ text "Rating: " ]
                                    , text ("★ " ++ String.fromFloat film.rating)
                                    ]
                                , div []
                                    [ span
                                        [ style "color" "#666"
                                        , style "font-weight" "bold"
                                        ]
                                        [ text "Genre: " ]
                                    , text film.genre
                                    ]
                                ]
                            , div
                                [ style "margin-bottom" "16px" ]
                                [ span
                                    [ style "color" "#666"
                                    , style "font-weight" "bold"
                                    ]
                                    [ text "Director: " ]
                                , text film.director
                                ]
                            , div []
                                [ h3
                                    [ style "margin" "0 0 8px 0"
                                    , style "color" "#333"
                                    , style "font-size" "20px"
                                    ]
                                    [ text "Description" ]
                                , p
                                    [ style "margin" "0"
                                    , style "color" "#555"
                                    , style "line-height" "1.6"
                                    , style "font-size" "16px"
                                    ]
                                    [ text film.description ]
                                ]
                            ]
                        ]
                    ]
                ]
