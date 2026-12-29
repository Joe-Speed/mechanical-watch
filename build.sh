#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
gleam build
rm -rf dist
mkdir dist
bun build web/main.mjs --minify --outfile dist/app.js
cp -R web/index.html web/style.css web/icon.svg web/preview.png web/fonts dist/
