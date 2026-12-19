#!/bin/bash
# The Platonic heptahedra film PILOT (no full-length encode): (1) the film's timeline for the sound (data/events.json); (2) six stills at
# 1280x720 (the opening line-up of ghosts; each solid finished, shell 2, with its full number row) and their contact sheet as PDF;
# (3) the icosahedron passage end to end (its ghost comes forward, core, shells 1 and 2 with the row growing, back to its place) at
# 1280x720, 30 fps, encoded H.264 Main 4.1 (yuv420p, faststart; the DICTO mark is drawn by the page itself). Taken from the Penta-die
# film's run_film.sh. FINAL ok only if every still exists, the mp4 has exactly the passage's frame count at 1280x720 and decodes with no
# errors, and the PDF exists.
# Usage: run_pilot.sh <three package dir r185> <ffmpeg dir> <playwright node_modules> <work dir>
set -u
THREE=$1; FF=$2; export PW_MODULES=$3; WORK=$4
HERE=$(cd "$(dirname "$0")/.." && pwd)
W=1280; H=720; K=6
mkdir -p "$WORK"
node "$HERE/scripts/render.mjs" "$THREE" --timeline "$HERE/data/events.json" > "$WORK/timeline.log" 2>&1 || { cat "$WORK/timeline.log"; echo "FINAL FAIL (timeline)"; exit 1; }
grep -E "^FILM|written" "$WORK/timeline.log" | cut -c1-2000
# frames from the film's own passages (30 fps): stills at the opening (6.5 s) and 0.5 s before each solid goes back; the clip from 1 s
# before the icosahedron's ghost starts forward to 0.5 s after it is back in its place
read -r STILLS A B < <(python3 -c "
import json; T = json.load(open('$HERE/data/events.json')); P = T['passages']; f = lambda s: round(s * 30)
print(','.join(str(f(x)) for x in [6.5] + [P[k]['back'][0] - 0.5 for k in 'DICTO']), f(P['I']['fwd'][0] - 1), f(P['I']['back'][1] + 0.5))")
N=$((B - A)); echo "stills (frames) $STILLS; icosahedron passage frames $A..$((B - 1)) ($N frames, $(python3 -c "print($N / 30)") s)"
node "$HERE/scripts/render.mjs" "$THREE" "$WORK/stills" "$STILLS" 1 1 $W $H > "$WORK/stills.log" 2>&1 || { tail "$WORK/stills.log"; echo "FINAL FAIL (stills)"; exit 1; }
pids=()
for w in $(seq 0 $((K - 1))); do
  a=$((A + w * N / K)); b=$((A + (w + 1) * N / K))
  node "$HERE/scripts/render.mjs" "$THREE" "$WORK/frames" $a $b 1 $W $H > "$WORK/worker$w.log" 2>&1 &
  pids+=($!)
done
while :; do
  n=$(ls "$WORK/frames" 2>/dev/null | wc -l); echo "PROGRESS $(python3 -c "print(round($n / $N, 3))") frames ($n of $N)"
  alive=0; for p in "${pids[@]}"; do kill -0 $p 2>/dev/null && alive=1; done
  [ $alive = 0 ] && break; sleep 20
done
ok=1; for p in "${pids[@]}"; do wait $p || ok=0; done
grep -h -E "error" "$WORK"/worker*.log | sort | uniq -c | head
n=$(ls "$WORK/frames" | wc -l); echo "frames rendered: $n"
[ "$ok" = 1 ] && [ "$n" = "$N" ] || { echo "FINAL FAIL (render workers: ok=$ok, frames $n of $N)"; exit 1; }
OUT="$WORK/platonic-heptahedra-film-pilot.mp4"
"$FF/ffmpeg" -v error -y -framerate 30 -start_number $A -i "$WORK/frames/f%05d.png" -vf format=yuv420p -c:v libx264 -profile:v main -level:v 4.1 \
  -preset slow -b:v 2500k -maxrate 4M -bufsize 8M -movflags +faststart "$OUT" || { echo "FINAL FAIL (encode)"; exit 1; }
# contact sheet of the six stills (2 x 3, A4 landscape), as PDF
python3 - "$WORK/stills" "$WORK/platonic-heptahedra-film-pilot-stills.pdf" "$STILLS" <<'EOF'
import sys
from PIL import Image, ImageDraw, ImageFont
d, out, frames = sys.argv[1], sys.argv[2], [int(x) for x in sys.argv[3].split(',')]
cap = ['opening: the five ghosts (6.5 s)'] + [f'{n} finished, shell 2 ({f / 30:.1f} s)' for n, f in zip(['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron'], frames[1:])]
w, h, g, top = 1280, 720, 40, 120
S = Image.new('RGB', (2 * w + 3 * g, 3 * (h + 60) + top + g), 'white'); D = ImageDraw.Draw(S)
try: F = ImageFont.truetype('DejaVuSans.ttf', 30); T = ImageFont.truetype('DejaVuSans.ttf', 40)
except OSError: F = T = ImageFont.load_default()
D.text((g, 40), 'The Platonic heptahedra film: pilot stills (1280x720; terms from the exact recount)', fill='black', font=T)
for i, f in enumerate(frames):
    x, y = g + (i % 2) * (w + g), top + (i // 2) * (h + 60)
    S.paste(Image.open(f'{d}/f{f:05d}.png').convert('RGB'), (x, y)); D.text((x, y + h + 10), cap[i], fill='black', font=F)
S.save(out, resolution=200)
EOF
ok=1
frames=$("$FF/ffprobe" -v error -count_frames -select_streams v:0 -show_entries stream=width,height,nb_read_frames -of csv=p=0 "$OUT")
errs=$("$FF/ffmpeg" -v error -i "$OUT" -f null - 2>&1 | wc -l)
echo "$(basename "$OUT"): ffprobe (width,height,frames) $frames; decode errors $errs; $("$FF/ffprobe" -v error -select_streams v:0 -show_entries stream=codec_name,profile,level,pix_fmt,bit_rate -of csv=p=0 "$OUT")"
[ "$frames" = "$W,$H,$N" ] && [ "$errs" = 0 ] || ok=0
for f in ${STILLS//,/ }; do [ -s "$WORK/stills/f$(printf %05d $f).png" ] || ok=0; done
[ -s "$WORK/platonic-heptahedra-film-pilot-stills.pdf" ] || ok=0
ls -la "$WORK"/*.mp4 "$WORK"/*.pdf
if [ "$ok" = 1 ]; then echo "FINAL ok"; else echo "FINAL FAIL (expected $W,$H,$N with no decode errors, six stills and the PDF)"; fi
