#!/bin/sh
# one transparent 1600 px frame per scene of renders/html/<name>.html -> renders/shots/<name>/p<i>.png, with the house shots.mjs
# (studies 2026-11-21-amber-ammann), as 2026-12-09-roof-paths/scripts/shots.sh. Playwright from PLAYWRIGHT_DIR.
set -e
cd "$(dirname "$0")"
P=${PLAYWRIGHT_DIR:?set PLAYWRIGHT_DIR}
cp ../../2026-11-21-amber-ammann/renders/scripts/shots.mjs "$P/paciolihex-shots.mjs"
for n in "$@"; do node "$P/paciolihex-shots.mjs" ../renders/html/$n.html ../renders/shots/$n; done
rm -f "$P/paciolihex-shots.mjs"
