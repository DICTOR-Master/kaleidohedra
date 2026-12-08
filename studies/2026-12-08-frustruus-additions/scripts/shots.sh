#!/bin/sh
# one transparent 1600 px frame per scene of renders/html/<name>.html -> renders/shots/<name>/p<i>.png, with the house shots.mjs
# (studies 2026-11-21-amber-ammann), as study 2026-12-08-lattice-cell-figures. PLAYWRIGHT_DIR = a folder with node_modules/playwright.
set -e
cd "$(dirname "$0")"
P=${PLAYWRIGHT_DIR:?set PLAYWRIGHT_DIR}
cp ../../2026-11-21-amber-ammann/renders/scripts/shots.mjs "$P/fra-shots.mjs"
for n in "$@"; do node "$P/fra-shots.mjs" ../renders/html/$n.html ../renders/shots/$n; done
rm -f "$P/fra-shots.mjs"
