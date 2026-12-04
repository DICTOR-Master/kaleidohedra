# Re-verify and render the verified tilings (4 Dec 2026). Run from scripts/.
set -e; P=${PYTHON:-python3}; RC=render_cleo.py; LG=../../../papers/dicto-logo.png; ok=1
r() { $P verify.py ../data/$1.json | grep . ; grep -q '"verified": true' ../data/$1.verify.json || ok=0; $P render_tiling.py ../data/$1.json ../figures/$2.png $LG $RC $3 "$4"; }
r r12/r12_F300_2.0.0_1.2.0_0.1.1 RENDER-r12-F300 24 "R12 (#93): a periodic tiling, not face to face, 3 copies per period"
r r12/r12_E600_2.0.0_0.2.0_0.1.2 RENDER-r12-E600 24 "R12 (#93): a periodic tiling, 6 copies per period"
#r trdp/trdp_control_hcp_3.0.0_0.3.0_0.0.8 RENDER-trd-control 24 "TRD centre pyramids: the hexagonal close-packed tiling (control)"
r trdp/trdp_Z_alone_3.0.0_1.1.0_0.0.4 RENDER-trd-Z-alone 24 "TRD trapezoid pyramid alone: a periodic tiling, 4 copies per period"
#r trdp/trdp_Z_not_whole_3.0.0_2.2.0_1.1.2 RENDER-trd-Z-not-whole 24 "TRD centre pyramids, trapezoid pyramids not in whole TRDs"
[ $ok = 1 ] && echo FINAL ok || echo FINAL FAIL
