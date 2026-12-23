#!/bin/bash
# FULL FILM on whole shells, step 1 (DICTO 23 Dec 2026, after the pilot: the outward (moved) and inward (turned window) pieces of each
# whole shell build together; outward points a lighter tint, inward points a darker shade of the one element colour, so each shell reads
# as its Platonic solid): the timeline (data/events-whole.json, rewritten from page-v2), twelve stills of the forward film at 1920x1080
# (opening ghosts; for every solid whole shell 1 building and whole shell 2 complete; the five at rest), graded as the delivered film
# (scripts/run_film.sh grade), as a contact-sheet PDF; and a short PILOT clip (the icosahedron's whole shells 1 and 2 at 1280x720,
# H.264 Main 4.1) to see the changed build. FINAL ok only if all twelve stills, the PDF and a clip of the right frame count with no
# decode errors exist. Usage: run_stills_whole.sh <three package dir r185> <ffmpeg dir> <playwright node_modules> <work dir> <python>
set -u
THREE=$1; FF=$2; export PW_MODULES=$3; WORK=$4; PY=$5
HERE=$(cd "$(dirname "$0")/.." && pwd)
GRADE="eq=saturation=0.62:contrast=1.10:gamma=0.714286,unsharp=5:5:0.5:5:5:0.0"
mkdir -p "$WORK"
node "$HERE/scripts/render_v2.mjs" "$THREE" --timeline "$HERE/data/events-whole.json" > "$WORK/timeline.log" 2>&1 || { cat "$WORK/timeline.log"; echo "FINAL FAIL (timeline)"; exit 1; }
grep -E "^FILM|written|error" "$WORK/timeline.log" | cut -c1-2000
read -r STILLS CAPS A B < <(python3 -c "
import json; T = json.load(open('$HERE/data/events-whole.json')); P = T['passages']; f = lambda s: round(s * 30)
name = {k: T['terms']['solids'][k]['name'] for k in 'DICTO'}
s = [(6.5, 'the five ghosts')]
for k in 'DICTO':
    p = P[k]; s += [(p['shell1'][0] + 0.6 * (p['shell1'][1] - p['shell1'][0]), name[k] + ': whole shell 1 building'), (p['back'][0] - 0.5, name[k] + ': whole shell 2 complete')]
s += [(T['tEnd'] - 1.0, 'the five built solids at rest')]
I = P['I']; print(','.join(str(f(t)) for t, _ in s), '|'.join(c.replace(' ', '_') for _, c in s), f(I['shell1'][0] - 0.5), f(I['shell2'][1] + 1.0))")
N=$((B - A)); echo "stills (frames) $STILLS; pilot clip frames $A..$((B - 1)) ($N frames)"
node "$HERE/scripts/render_v2.mjs" "$THREE" "$WORK/stills" "$STILLS" 1 1 1920 1080 > "$WORK/stills.log" 2>&1 || { tail "$WORK/stills.log"; echo "FINAL FAIL (stills)"; exit 1; }
grep -E "error" "$WORK/stills.log" | head
mkdir -p "$WORK/graded"
for f in ${STILLS//,/ }; do a=$(printf %05d $f); "$FF/ffmpeg" -v error -y -i "$WORK/stills/f$a.png" -vf "$GRADE" "$WORK/graded/f$a.png"; done
"$PY" "$HERE/scripts/grade_check.py" "$WORK"/graded/*.png
"$PY" - "$WORK/graded" "$WORK/platonic-film-full-stills.pdf" "$STILLS" "$CAPS" <<'EOF'
import sys
from PIL import Image, ImageDraw, ImageFont
d, out, frames, caps = sys.argv[1], sys.argv[2], [int(x) for x in sys.argv[3].split(',')], [c.replace('_', ' ') for c in sys.argv[4].split('|')]
w, h, g, top, cw = 640, 360, 24, 110, 3
S = Image.new('RGB', (cw * w + (cw + 1) * g, 4 * (h + 44) + top + g), 'white'); D = ImageDraw.Draw(S)
try: F = ImageFont.truetype('DejaVuSans.ttf', 18); T = ImageFont.truetype('DejaVuSans.ttf', 28)
except OSError: F = T = ImageFont.load_default()
D.text((g, 28), 'Platonic heptahedra film on whole shells: 12 graded stills of the forward film', fill='black', font=T)
D.text((g, 68), 'Each whole shell: outward points (lighter) and inward points (darker) of one element colour, built together', fill='black', font=F)
for i, f in enumerate(frames):
    x, y = g + (i % cw) * (w + g), top + (i // cw) * (h + 44)
    S.paste(Image.open(f'{d}/f{f:05d}.png').convert('RGB').resize((w, h), Image.LANCZOS), (x, y)); D.text((x, y + h + 8), f'{caps[i]} (film {f / 30:.1f} s)', fill='black', font=F)
S.save(out, resolution=150)
EOF
K=6; pids=()
for w in $(seq 0 $((K - 1))); do
  a=$((A + w * N / K)); b=$((A + (w + 1) * N / K))
  node "$HERE/scripts/render_v2.mjs" "$THREE" "$WORK/frames" $a $b 1 1280 720 > "$WORK/worker$w.log" 2>&1 &
  pids+=($!)
done
while :; do
  n=$(ls "$WORK/frames" 2>/dev/null | wc -l); echo "PROGRESS $(python3 -c "print(round($n / $N, 3))") pilot frames ($n of $N)"
  alive=0; for p in "${pids[@]}"; do kill -0 $p 2>/dev/null && alive=1; done
  [ $alive = 0 ] && break; sleep 15
done
ok=1; for p in "${pids[@]}"; do wait $p || ok=0; done
n=$(ls "$WORK/frames" | wc -l); [ "$ok" = 1 ] && [ "$n" = "$N" ] || { echo "FINAL FAIL (pilot workers: ok=$ok, frames $n of $N)"; exit 1; }
OUT="$WORK/platonic-film-full-pilot.mp4"
"$FF/ffmpeg" -v error -y -framerate 30 -start_number $A -i "$WORK/frames/f%05d.png" -vf "$GRADE,format=yuv420p" -c:v libx264 -profile:v main -level:v 4.1 \
  -preset slow -b:v 2500k -maxrate 4M -bufsize 8M -movflags +faststart "$OUT" || { echo "FINAL FAIL (encode)"; exit 1; }
frames=$("$FF/ffprobe" -v error -count_frames -select_streams v:0 -show_entries stream=width,height,nb_read_frames -of csv=p=0 "$OUT")
errs=$("$FF/ffmpeg" -v error -i "$OUT" -f null - 2>&1 | wc -l)
echo "pilot clip: (width,height,frames) $frames; decode errors $errs"
[ "$frames" = "1280,720,$N" ] && [ "$errs" = 0 ] || ok=0
for f in ${STILLS//,/ }; do [ -s "$WORK/graded/f$(printf %05d $f).png" ] || ok=0; done
[ -s "$WORK/platonic-film-full-stills.pdf" ] || ok=0
ls -la "$WORK"/*.mp4 "$WORK"/*.pdf
if [ "$ok" = 1 ]; then echo "FINAL ok"; else echo "FINAL FAIL (stills, PDF or pilot clip)"; fi
