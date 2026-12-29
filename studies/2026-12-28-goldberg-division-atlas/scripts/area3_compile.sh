#!/bin/bash
# Area 3 Lean (29 Dec 2026): compile one file of lean/Area3*.lean against the BUILT Part VII library (no lake build is run).
# On the compute host: the files are copied to ~/lean/goldberg-area3-scratch (with the lean-toolchain of the Part VII repo);
# usage: area3_compile.sh Area3Lemmas [lines]. Order: Area3Lemmas, Area3Instances, Area3XII, Area3Controls, Area3Cell14,
# Area3Layers14V, Area3Layers13II, then Area3Cell12Xa, b, c, Area3Cell12X0a, b, c, Area3Cell12Xmeda, b, c, Area3Cell12XControl
# (each imports the .olean of the earlier ones from build/); Area3ControlFail must be rejected.
# Each call is one foreground `lean` run under 5 minutes (longest: Area3Cell12Xa, about 100 s).
export PATH=$HOME/.elan/bin:$PATH
LP=$(cd ~/lean/goldberg-revisited-part7-lean && lake env printenv LEAN_PATH)
cd ~/lean/goldberg-area3-scratch && mkdir -p build
LEAN_PATH=$LP:$PWD/build timeout 285 lean -o build/$1.olean $1.lean 2>&1 | awk '!s[$0]++' | head -${2:-80}
echo "exit ${PIPESTATUS[0]}"
