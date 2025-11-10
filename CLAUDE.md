# Film Store - Elm SPA

A single page application built with Elm that displays a catalog of films fetched from a JSON server.

## Project Overview

This is a film store application that demonstrates:
- Elm architecture (Model-View-Update)
- HTTP requests and JSON decoding
- Error handling and loading states
- Responsive card-based UI layout
- Comprehensive test coverage

## Technology Stack

- **Frontend**: Elm 0.19.1
- **Backend**: json-server (mock REST API)
- **Testing**: elm-test
- **Build Tools**: npm

## Project Structure

```
pahest/
├── src/
│   └── Main.elm              # Main application code
├── tests/
│   └── MainTest.elm          # Test suite
├── db.json                   # Film database
├── index.html                # HTML entry point
├── elm.json                  # Elm dependencies
├── package.json              # npm dependencies and scripts
├── .gitignore                # Git ignore rules
└── CLAUDE.md                 # This file
```

## Setup Instructions

### Prerequisites
- Elm 0.19.1
- Node.js and npm
- json-server

### Installation

1. Install npm dependencies:
   ```bash
   npm install
   ```

2. Install Elm packages:
   ```bash
   elm make src/Main.elm --output=elm.js
   ```

## Development

### Development Practice: Test-Driven Development

**IMPORTANT**: For each change in the Elm project, write tests first, then write the code.

This Test-Driven Development (TDD) approach ensures:
- Code is testable by design
- Better code quality and fewer bugs
- Clear requirements before implementation
- Confidence when refactoring

**Workflow**:
1. Write a failing test for the new feature/change
2. Run tests to confirm it fails: `npm test`
3. Write the minimal code to make the test pass
4. Run tests to confirm it passes: `npm test`
5. Refactor if needed while keeping tests green
6. Repeat for the next feature

### Start the Development Server

Start json-server with static file serving:
```bash
npm run server
```

This will:
- Start json-server on port 3000
- Watch db.json for changes
- Serve static files (index.html, elm.js)

### Compile Elm Code

After making changes to Elm files:
```bash
elm make src/Main.elm --output=elm.js
```

### Access the Application

Open your browser to:
```
http://localhost:3000/
```

## Testing

### Run Tests Once
```bash
npm test
```

### Run Tests in Watch Mode
```bash
npm run test:watch
```

### Test Coverage
- JSON decoder tests (valid data, missing fields, wrong types)
- Update function tests (success and error states)
- Error message formatting tests

## API Endpoints

The json-server provides RESTful endpoints:

- `GET /films` - Get all films
- `GET /films/:id` - Get a specific film
- `POST /films` - Add a new film
- `PUT /films/:id` - Update a film
- `PATCH /films/:id` - Partially update a film
- `DELETE /films/:id` - Delete a film

## Application Features

### Film Data Model
Each film contains:
- `id` (String) - Unique identifier
- `title` (String) - Film title
- `year` (Int) - Release year
- `director` (String) - Director name
- `genre` (String) - Film genre
- `rating` (Float) - Rating (0-10)
- `description` (String) - Plot description
- `poster` (String) - Poster image URL

### Loading States
- **Loading**: Shows "Loading films..." message
- **Success**: Displays film cards in a responsive grid
- **Failure**: Shows detailed error message with troubleshooting info

### Error Handling
The application handles various HTTP errors:
- Network errors
- Timeout errors
- Bad status codes
- JSON decoding errors
- Bad URLs

## Code Architecture

### Main.elm Structure
```elm
-- MODEL
- Film type alias
- Model with films list and status
- Status type (Loading | Success | Failure)

-- UPDATE
- GotFilms message for HTTP responses
- update function handles success/error cases

-- VIEW
- Responsive grid layout
- Film cards with poster, title, rating, etc.
- Loading and error state views

-- HTTP
- fetchFilms command
- JSON decoders for films
```

## Adding New Films

Edit `db.json` and add a new film object:
```json
{
  "id": "6",
  "title": "New Film",
  "year": 2024,
  "director": "Director Name",
  "genre": "Genre",
  "rating": 8.0,
  "description": "Film description",
  "poster": "https://image.tmdb.org/t/p/w500/poster.jpg"
}
```

json-server will automatically reload the data.

## Troubleshooting

### Films not loading
1. Ensure json-server is running: `npm run server`
2. Check the browser console for errors
3. Verify the API is accessible: `curl http://localhost:3000/films`
4. Make sure you're accessing via `http://localhost:3000/` not `file://`

### CORS errors
- Always access the app through `http://localhost:3000/`
- Don't open `index.html` directly in the browser
- json-server is configured with `--static .` to serve both API and files

### Compilation errors
- Run `elm make src/Main.elm --output=elm.js` to see detailed error messages
- Check that all Elm packages are installed
- Ensure elm.json is properly configured

## Future Enhancements

Potential features to add:
- Film search and filtering
- Sort by year, rating, or title
- Add/edit/delete films from the UI
- Film detail view with modal
- Favorites/watchlist functionality
- Pagination for large film collections
- User ratings and reviews

## License

This project is for educational purposes.

## Contributing

To contribute:
1. **Write tests first** for your new feature or change (see TDD workflow above)
2. Implement the code to make tests pass
3. Ensure all tests pass: `npm test`
4. Compile without errors: `elm make src/Main.elm --output=elm.js`
5. Test in browser at `http://localhost:3000/`

Remember: Always follow the Test-Driven Development approach - write tests before code!
