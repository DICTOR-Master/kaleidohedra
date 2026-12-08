#!/bin/sh
# one transparent 1600 px frame per scene of renders/html/<name>.html -> renders/shots/<name>/p<i>.png, with the house shots.mjs
# (studies 2026-11-21-amber-ammann). Playwright is resolved from PLAYWRIGHT_DIR (a folder with node_modules/playwright).
set -e
cd "$(dirname "$0")"
P=${PLAYWRIGHT_DIR:?set PLAYWRIGHT_DIR}
cp ../../2026-11-21-amber-ammann/renders/scripts/shots.mjs "$P/metal-shots.mjs"
for n in "$@"; do node "$P/metal-shots.mjs" ../renders/html/$n.html ../renders/shots/$n; done
rm -f "$P/metal-shots.mjs"
