module Main exposing (..)

import Browser
import Html exposing (Html, div, h1, h2, h3, p, img, input, button, text, span)
import Html.Attributes exposing (class, src, alt, placeholder, value)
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
        [ class "app-container" ]
        [ h1
            [ class "app-title" ]
            [ text "Film Store" ]
        , viewSearchBar model
        , viewContent model
        , viewPopup model
        ]


viewSearchBar : Model -> Html Msg
viewSearchBar model =
    div
        [ class "search-container" ]
        [ input
            [ placeholder "Search films by title, director, or genre..."
            , value model.searchQuery
            , onInput SearchInput
            , class "search-input"
            ]
            []
        ]


viewContent : Model -> Html Msg
viewContent model =
    case model.status of
        Loading ->
            div
                [ class "status-message status-loading" ]
                [ text "Loading films..." ]

        Failure error ->
            div
                [ class "status-message" ]
                [ div
                    [ class "status-error" ]
                    [ text "Failed to load films" ]
                , div
                    [ class "error-details" ]
                    [ text (errorToString error) ]
                ]

        Success ->
            let
                filteredFilms =
                    filterFilms model.searchQuery model.films
            in
            if List.isEmpty filteredFilms then
                div
                    [ class "no-results" ]
                    [ text ("No films found matching \"" ++ model.searchQuery ++ "\"") ]

            else
                div
                    [ class "films-grid" ]
                    (List.map viewFilmCard filteredFilms)


viewFilmCard : Film -> Html Msg
viewFilmCard film =
    div
        [ onClick (SelectFilm film)
        , class "film-card"
        ]
        [ img
            [ src film.poster
            , alt film.title
            , class "film-poster"
            ]
            []
        , div
            [ class "film-card-content" ]
            [ h2
                [ class "film-title" ]
                [ text film.title ]
            , div
                [ class "film-meta" ]
                [ text (String.fromInt film.year)
                , text ("★ " ++ String.fromFloat film.rating)
                ]
            , p
                [ class "film-director" ]
                [ text ("Director: " ++ film.director) ]
            , p
                [ class "film-genre" ]
                [ text film.genre ]
            , p
                [ class "film-description" ]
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
                , class "popup-overlay"
                ]
                [ div
                    [ class "popup-content"
                    ]
                    [ button
                        [ onClick ClosePopup
                        , class "popup-close-button"
                        ]
                        [ text "×" ]
                    , div
                        [ class "popup-inner"
                        ]
                        [ img
                            [ src film.poster
                            , alt film.title
                            , class "popup-poster"
                            ]
                            []
                        , div
                            [ class "popup-details" ]
                            [ h2
                                [ class "popup-title"
                                ]
                                [ text film.title ]
                            , div
                                [ class "popup-info-row"
                                ]
                                [ div [ class "popup-info-item" ]
                                    [ span
                                        [ class "popup-label"
                                        ]
                                        [ text "Year: " ]
                                    , text (String.fromInt film.year)
                                    ]
                                , div [ class "popup-info-item" ]
                                    [ span
                                        [ class "popup-label"
                                        ]
                                        [ text "Rating: " ]
                                    , text ("★ " ++ String.fromFloat film.rating)
                                    ]
                                , div [ class "popup-info-item" ]
                                    [ span
                                        [ class "popup-label"
                                        ]
                                        [ text "Genre: " ]
                                    , text film.genre
                                    ]
                                ]
                            , div
                                [ class "popup-director" ]
                                [ span
                                    [ class "popup-label"
                                    ]
                                    [ text "Director: " ]
                                , text film.director
                                ]
                            , div [ class "popup-description-section" ]
                                [ h3
                                    []
                                    [ text "Description" ]
                                , p
                                    [ class "popup-description-text"
                                    ]
                                    [ text film.description ]
                                ]
                            ]
                        ]
                    ]
                ]
