#!/bin/bash

mkdir -p dist
rm -rf dist/*
cp assets/* dist/.

elm make "src/Main.elm" --output "dist/elm.js"
