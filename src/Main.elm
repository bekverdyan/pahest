module Main exposing (..)

import Browser
import Html exposing (Html, div, h1, h2, h3, p, img, input, button, text, span, main_, header, section, article, footer)
import Html.Attributes exposing (class, src, alt, placeholder, value, style)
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
            "Неверный URL: " ++ url

        Http.Timeout ->
            "Превышено время ожидания запроса"

        Http.NetworkError ->
            "Сетевая ошибка - проверьте, запущен ли json-server на порту 3000"

        Http.BadStatus status ->
            "Неверный статус: " ++ String.fromInt status

        Http.BadBody body ->
            "Неверное тело ответа: " ++ body


-- VIEW


view : Model -> Html Msg
view model =
    main_
        [ class "container" ]
        [ header
            []
            [ h1
                []
                [ text "Магазин фильмов" ]
            ]
        , viewSearchBar model
        , viewContent model
        , viewPopup model
        ]


viewSearchBar : Model -> Html Msg
viewSearchBar model =
    input
        [ placeholder "Поиск фильмов по названию, режиссёру или жанру..."
        , value model.searchQuery
        , onInput SearchInput
        ]
        []


viewContent : Model -> Html Msg
viewContent model =
    case model.status of
        Loading ->
            p
                []
                [ text "Загрузка фильмов..." ]

        Failure error ->
            article
                []
                [ h2
                    []
                    [ text "Не удалось загрузить фильмы" ]
                , p
                    []
                    [ text (errorToString error) ]
                ]

        Success ->
            let
                filteredFilms =
                    filterFilms model.searchQuery model.films
            in
            if List.isEmpty filteredFilms then
                p
                    []
                    [ text ("Фильмы, соответствующие \"" ++ model.searchQuery ++ "\", не найдены") ]

            else
                section
                    [ class "grid" ]
                    (List.map viewFilmCard filteredFilms)


viewFilmCard : Film -> Html Msg
viewFilmCard film =
    article
        [ onClick (SelectFilm film)
        , style "cursor" "pointer"
        ]
        [ img
            [ src film.poster
            , alt film.title
            ]
            []
        , div
            []
            [ h3
                []
                [ text film.title ]
            , p
                []
                [ text (String.fromInt film.year ++ " • ★ " ++ String.fromFloat film.rating) ]
            , p
                []
                [ text ("Режиссёр: " ++ film.director) ]
            , p
                [ style "font-weight" "bold" ]
                [ text film.genre ]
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
                , class "modal-backdrop"
                ]
                [ article
                    [ class "modal-dialog"
                    ]
                    [ header
                        []
                        [ button
                            [ onClick ClosePopup
                            , style "float" "right"
                            , style "margin" "0"
                            ]
                            [ text "✕" ]
                        , h2
                            []
                            [ text film.title ]
                        ]
                    , img
                        [ src film.poster
                        , alt film.title
                        , style "width" "100%"
                        , style "max-height" "400px"
                        , style "object-fit" "cover"
                        ]
                        []
                    , p
                        []
                        [ text ("Год: " ++ String.fromInt film.year ++ " • Рейтинг: ★ " ++ String.fromFloat film.rating ++ " • Жанр: " ++ film.genre) ]
                    , p
                        []
                        [ text ("Режиссёр: " ++ film.director) ]
                    , h3
                        []
                        [ text "Описание" ]
                    , p
                        []
                        [ text film.description ]
                    ]
                ]
