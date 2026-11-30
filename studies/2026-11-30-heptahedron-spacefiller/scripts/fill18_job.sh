#!/bin/bash
# Window fill (d = 2) + three-panel render for the 18 Catalan/Archimedean solids, then contact sheets (1 Dec 2026).
cd /tmp; PY=~/venvs/plates/bin/python; i=0
for nm in "triakis tetrahedron" "tetrakis hexahedron" "triakis octahedron" "disdyakis dodecahedron" "pentakis dodecahedron" "triakis icosahedron" "disdyakis triacontahedron" "truncated tetrahedron" "truncated octahedron" "truncated cube" "truncated cuboctahedron" "truncated icosahedron" "truncated dodecahedron" "truncated icosidodecahedron" "cuboctahedron" "icosidodecahedron" "rhombicuboctahedron" "rhombicosidodecahedron"; do
  f=${nm// /_}; i=$((i+1)); echo "PROGRESS $(echo "scale=2; $i/18" | bc) $nm"
  INV=1 DUMP=f_$f.pkl $PY fill_windows_any.py "$nm" 2 40 combo | grep -vE "^  round"
  $PY render_filled.py "$nm" f_$f.pkl fr_$f.png | tail -3
done
$PY fill18_sheet.py FILLED-SHELLS
