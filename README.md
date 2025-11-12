# Film Store

A beautiful single-page application showcasing a curated collection of classic international and Soviet/Russian films. Built with Elm and featuring a responsive, modern UI.

## Features

- **Extensive Film Catalog**: Browse 55 carefully selected films from around the world
- **Search Functionality**: Search films by title, director, or genre
- **Detailed Film Information**: View comprehensive details including year, rating, director, and description
- **Modal View**: Click any film to see full details in an elegant popup
- **Responsive Design**: Works beautifully on desktop, tablet, and mobile devices
- **Real-time Updates**: Powered by json-server for instant data loading

## Prerequisites

Before you begin, ensure you have the following installed:

- **Node.js** (v14 or higher)
- **npm** (comes with Node.js)
- **Elm** (v0.19.1)

### Installing Elm

```bash
npm install -g elm
```

## Installation

1. **Clone or download the repository**

```bash
git clone <repository-url>
cd pahest
```

2. **Install dependencies**

```bash
npm install
```

3. **Build the application**

Use the provided build script to compile the Elm application:

```bash
chmod +x build.sh
./build.sh
```

The `build.sh` script will:
- Create a `dist/` directory
- Clean any previous build artifacts
- Copy all files from the `assets/` directory to `dist/`
- Compile the Elm code from `src/Main.elm` to `dist/elm.js`

After the build completes, all compiled files will be in the `dist/` directory.

## Running the Application

### Start the Development Server

```bash
npm run server
```

This command starts json-server on port 3000, which:
- Serves the film data from `db.json`
- Provides a REST API at `http://localhost:3000/films`
- Serves static files (index.html, elm.js)

### Access the Application

Open your browser and navigate to:

```
http://localhost:3000/
```

**Important**: Do not open `index.html` directly in your browser. Always access the application through the json-server URL to avoid CORS issues.

## Development Workflow

### Making Changes

1. **Edit the Elm code** in `src/Main.elm`

2. **Rebuild the application** using the build script:

```bash
./build.sh
```

3. **Refresh your browser** to see the changes

The json-server will automatically detect file changes and serve the updated version.

### Running Tests

```bash
npm test
```

### Watch Mode for Tests

```bash
npm run test:watch
```

## Project Structure

```
pahest/
├── src/
│   └── Main.elm              # Main application code
├── tests/
│   └── MainTest.elm          # Test suite
├── assets/                   # Static assets (HTML, CSS, images)
├── dist/                     # Compiled output (created by build.sh)
├── db.json                   # Film database
├── build.sh                  # Build script
├── elm.json                  # Elm dependencies
├── package.json              # npm dependencies
└── README.md                 # This file
```

## Technology Stack

- **Frontend**: Elm 0.19.1
- **Backend**: json-server (mock REST API)
- **Styling**: PicoCSS
- **Testing**: elm-test

## Film Collection

The collection includes 55 films spanning multiple decades and countries:

- **International Classics**: The Shawshank Redemption, The Godfather, Pulp Fiction, and more
- **Soviet Cinema**: Ivan Vasilyevich Changes Profession, Operation Y, Gentlemen of Fortune, and more
- **Modern Masterpieces**: Parasite, Interstellar, Whiplash, and more

Films are sorted by rating and mixed to provide a diverse viewing experience.

## API Endpoints

The json-server provides the following REST endpoints:

- `GET /films` - Get all films
- `GET /films/:id` - Get a specific film
- `POST /films` - Add a new film
- `PUT /films/:id` - Update a film
- `PATCH /films/:id` - Partially update a film
- `DELETE /films/:id` - Delete a film

## Troubleshooting

### Films not loading

1. Ensure json-server is running: `npm run server`
2. Check the browser console for errors
3. Verify the API is accessible: `curl http://localhost:3000/films`
4. Make sure you're accessing via `http://localhost:3000/` not `file://`

### CORS errors

- Always access the app through `http://localhost:3000/`
- Don't open `index.html` directly in the browser
- json-server is configured with `--static .` to serve both API and static files

### Build errors

- Ensure Elm is installed: `elm --version`
- Make sure the build script has execute permissions: `chmod +x build.sh`
- Check that all Elm packages are installed properly
- Run `./build.sh` and review any error messages from the Elm compiler

### Compilation errors

- The Elm compiler provides detailed error messages
- Read the error output carefully - it usually tells you exactly what's wrong
- Common issues: missing dependencies in `elm.json`, syntax errors, type mismatches

## Contributing

Contributions are welcome! Please ensure:

1. All tests pass: `npm test`
2. Code compiles without errors: `./build.sh`
3. The application works in the browser

## License

This project is for educational purposes.

## Acknowledgments

- Film data and posters sourced from TMDB and mail.ru
- UI powered by PicoCSS
- Built with the Elm programming language
