module MainTest exposing (..)

import Expect
import Http
import Json.Decode as Decode
import Main exposing (..)
import Test exposing (..)


suite : Test
suite =
    describe "Film Store Tests"
        [ decoderTests
        , updateTests
        , errorToStringTests
        ]


decoderTests : Test
decoderTests =
    describe "JSON Decoder Tests"
        [ test "decodes a single film correctly" <|
            \_ ->
                let
                    json =
                        """
                        {
                            "id": "1",
                            "title": "Test Movie",
                            "year": 2023,
                            "director": "Test Director",
                            "genre": "Drama",
                            "rating": 8.5,
                            "description": "A test movie description",
                            "poster": "https://example.com/poster.jpg"
                        }
                        """

                    result =
                        Decode.decodeString Main.filmDecoder json
                in
                case result of
                    Ok film ->
                        Expect.all
                            [ \f -> Expect.equal f.id "1"
                            , \f -> Expect.equal f.title "Test Movie"
                            , \f -> Expect.equal f.year 2023
                            , \f -> Expect.equal f.director "Test Director"
                            , \f -> Expect.equal f.genre "Drama"
                            , \f -> Expect.within (Expect.Absolute 0.001) 8.5 f.rating
                            , \f -> Expect.equal f.description "A test movie description"
                            , \f -> Expect.equal f.poster "https://example.com/poster.jpg"
                            ]
                            film

                    Err _ ->
                        Expect.fail "Decoder should succeed"
        , test "decodes a list of films correctly" <|
            \_ ->
                let
                    json =
                        """
                        [
                            {
                                "id": "1",
                                "title": "Movie 1",
                                "year": 2023,
                                "director": "Director 1",
                                "genre": "Drama",
                                "rating": 8.5,
                                "description": "Description 1",
                                "poster": "https://example.com/poster1.jpg"
                            },
                            {
                                "id": "2",
                                "title": "Movie 2",
                                "year": 2024,
                                "director": "Director 2",
                                "genre": "Action",
                                "rating": 7.5,
                                "description": "Description 2",
                                "poster": "https://example.com/poster2.jpg"
                            }
                        ]
                        """

                    result =
                        Decode.decodeString Main.filmsDecoder json
                in
                case result of
                    Ok films ->
                        Expect.equal (List.length films) 2

                    Err _ ->
                        Expect.fail "Decoder should succeed"
        , test "fails to decode film with missing field" <|
            \_ ->
                let
                    json =
                        """
                        {
                            "id": "1",
                            "title": "Test Movie"
                        }
                        """

                    result =
                        Decode.decodeString Main.filmDecoder json
                in
                case result of
                    Ok _ ->
                        Expect.fail "Decoder should fail with missing fields"

                    Err _ ->
                        Expect.pass
        , test "fails to decode film with wrong type" <|
            \_ ->
                let
                    json =
                        """
                        {
                            "id": "1",
                            "title": "Test Movie",
                            "year": "not a number",
                            "director": "Test Director",
                            "genre": "Drama",
                            "rating": 8.5,
                            "description": "A test movie description",
                            "poster": "https://example.com/poster.jpg"
                        }
                        """

                    result =
                        Decode.decodeString Main.filmDecoder json
                in
                case result of
                    Ok _ ->
                        Expect.fail "Decoder should fail with wrong type"

                    Err _ ->
                        Expect.pass
        ]


updateTests : Test
updateTests =
    describe "Update Function Tests"
        [ test "updates model with films on success" <|
            \_ ->
                let
                    initialModel =
                        { films = [], status = Loading }

                    films =
                        [ { id = "1"
                          , title = "Test Movie"
                          , year = 2023
                          , director = "Test Director"
                          , genre = "Drama"
                          , rating = 8.5
                          , description = "Test description"
                          , poster = "https://example.com/poster.jpg"
                          }
                        ]

                    msg =
                        GotFilms (Ok films)

                    ( newModel, _ ) =
                        Main.update msg initialModel
                in
                Expect.all
                    [ \m -> Expect.equal (List.length m.films) 1
                    , \m ->
                        case List.head m.films of
                            Just film ->
                                Expect.all
                                    [ \f -> Expect.equal f.id "1"
                                    , \f -> Expect.equal f.title "Test Movie"
                                    , \f -> Expect.equal f.year 2023
                                    , \f -> Expect.equal f.director "Test Director"
                                    , \f -> Expect.equal f.genre "Drama"
                                    , \f -> Expect.within (Expect.Absolute 0.001) 8.5 f.rating
                                    ]
                                    film

                            Nothing ->
                                Expect.fail "Expected a film in the list"
                    , \m -> Expect.equal m.status Success
                    ]
                    newModel
        , test "updates model with error on failure" <|
            \_ ->
                let
                    initialModel =
                        { films = [], status = Loading }

                    msg =
                        GotFilms (Err Http.NetworkError)

                    ( newModel, _ ) =
                        Main.update msg initialModel
                in
                Expect.all
                    [ \m -> Expect.equal m.films []
                    , \m ->
                        case m.status of
                            Failure _ ->
                                Expect.pass

                            _ ->
                                Expect.fail "Expected Failure status"
                    ]
                    newModel
        ]


errorToStringTests : Test
errorToStringTests =
    describe "Error to String Tests"
        [ test "converts BadUrl error" <|
            \_ ->
                let
                    error =
                        Http.BadUrl "invalid-url"

                    result =
                        Main.errorToString error
                in
                Expect.equal result "Bad URL: invalid-url"
        , test "converts Timeout error" <|
            \_ ->
                let
                    error =
                        Http.Timeout

                    result =
                        Main.errorToString error
                in
                Expect.equal result "Request timed out"
        , test "converts NetworkError" <|
            \_ ->
                let
                    error =
                        Http.NetworkError

                    result =
                        Main.errorToString error
                in
                Expect.equal result "Network error - check if json-server is running on port 3000"
        , test "converts BadStatus error" <|
            \_ ->
                let
                    error =
                        Http.BadStatus 404

                    result =
                        Main.errorToString error
                in
                Expect.equal result "Bad status: 404"
        , test "converts BadBody error" <|
            \_ ->
                let
                    error =
                        Http.BadBody "Invalid JSON"

                    result =
                        Main.errorToString error
                in
                Expect.equal result "Bad body: Invalid JSON"
        ]
