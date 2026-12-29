#!/bin/bash
# PILOT of the REBUILT film (DICTO 21-22 Dec 2026, decisions 2a and 1a 2a: pilot first = a short clip of ONE solid with its fillers):
# the icosahedron passage of page-v2 (whole shells: moved pieces, then the turned window pieces filling the windows; element colour
# with contact classes as shades; number row = whole-shell terms) at 1280x720, 30 fps, H.264 Main 4.1, as scripts/run_pilot.sh; six
# stills of the passage (first turned piece landing in whole shell 1, whole shell 1 filling, whole shell 1 complete with its term,
# first turned piece landing in whole shell 2, whole shell 2 filling, whole shell 2 complete with the full row) as a contact-sheet PDF;
# the rebuilt film's timeline to data/events-whole.json (the live data/events.json untouched). FINAL ok only if every still exists,
# the mp4 has exactly the passage's frame count at 1280x720 and decodes with no errors, and the PDF exists.
# Usage: run_pilot_whole.sh <three package dir r185> <ffmpeg dir> <playwright node_modules> <work dir> [stills-only]
set -u
THREE=$1; FF=$2; export PW_MODULES=$3; WORK=$4; ONLY=${5:-}; export SOLID=${SOLID:-I}   # SOLID=T or O: that solid's passage (28 Dec)
HERE=$(cd "$(dirname "$0")/.." && pwd)
W=1280; H=720; K=6
mkdir -p "$WORK"
node "$HERE/scripts/render_v2.mjs" "$THREE" --timeline "$HERE/data/events-whole.json" > "$WORK/timeline.log" 2>&1 || { cat "$WORK/timeline.log"; echo "FINAL FAIL (timeline)"; exit 1; }
grep -E "^FILM|written|error" "$WORK/timeline.log" | cut -c1-2000
read -r STILLS CAPS A B < <(python3 -c "
import json; T = json.load(open('$HERE/data/events-whole.json')); P = T['passages']['$SOLID']; E = [e for e in T['events'] if e['solid'] == '$SOLID']
f = lambda s: round(s * 30)
tl = lambda n: sorted(e['t'] for e in E if e['shell'] == n and e['turned'] == 1)
s = [(tl(1)[0] + 0.1, 'whole shell 1: first turned window piece lands'), (tl(1)[len(tl(1)) // 2], 'whole shell 1: turned pieces filling the windows'),
     (P['terms'][1] + 1.0, 'whole shell 1 complete, its term shown'), (tl(2)[0] + 0.1, 'whole shell 2: first turned window piece lands'),
     (tl(2)[len(tl(2)) // 2], 'whole shell 2: turned pieces filling the windows'), (P['back'][0] - 0.5, 'whole shell 2 complete, the full row')]
print(','.join(str(f(t)) for t, _ in s), '|'.join(c.replace(' ', '_') for _, c in s), f(P['fwd'][0] - 1), f(P['back'][1] + 0.5))")
N=$((B - A)); echo "stills (frames) $STILLS; icosahedron passage frames $A..$((B - 1)) ($N frames, $(python3 -c "print($N / 30)") s)"
node "$HERE/scripts/render_v2.mjs" "$THREE" "$WORK/stills" "$STILLS" 1 1 $W $H > "$WORK/stills.log" 2>&1 || { tail "$WORK/stills.log"; echo "FINAL FAIL (stills)"; exit 1; }
grep -E "error" "$WORK/stills.log" | head
if [ "$ONLY" = stills-only ]; then ls "$WORK/stills"; n=$(ls "$WORK/stills" | wc -l); [ "$n" = 6 ] && { echo "stills only: 6 of 6"; echo "FINAL ok"; } || echo "FINAL FAIL (stills $n of 6)"; exit 0; fi
pids=()
for w in $(seq 0 $((K - 1))); do
  a=$((A + w * N / K)); b=$((A + (w + 1) * N / K))
  node "$HERE/scripts/render_v2.mjs" "$THREE" "$WORK/frames" $a $b 1 $W $H > "$WORK/worker$w.log" 2>&1 &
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
OUT="$WORK/platonic-film-pilot-whole-shells.mp4"
"$FF/ffmpeg" -v error -y -framerate 30 -start_number $A -i "$WORK/frames/f%05d.png" -vf format=yuv420p -c:v libx264 -profile:v main -level:v 4.1 \
  -preset slow -b:v 2500k -maxrate 4M -bufsize 8M -movflags +faststart "$OUT" || { echo "FINAL FAIL (encode)"; exit 1; }
python3 - "$WORK/stills" "$WORK/platonic-film-pilot-whole-shells-stills.pdf" "$STILLS" "$CAPS" "$A" <<'PY'
import sys
from PIL import Image, ImageDraw, ImageFont
d, out, frames, caps, A = sys.argv[1], sys.argv[2], [int(x) for x in sys.argv[3].split(',')], [c.replace('_', ' ') for c in sys.argv[4].split('|')], int(sys.argv[5])
w, h, g, top = 1280, 720, 40, 120
S = Image.new('RGB', (2 * w + 3 * g, 3 * (h + 60) + top + g), 'white'); D = ImageDraw.Draw(S)
try: F = ImageFont.truetype('DejaVuSans.ttf', 30); T = ImageFont.truetype('DejaVuSans.ttf', 40)
except OSError: F = T = ImageFont.load_default()
D.text((g, 40), 'Rebuilt Platonic heptahedra film, PILOT: solid ' + __import__('os').environ['SOLID'] + ' on whole shells, inward pieces lightened (28 Dec)', fill='black', font=T)
for i, f in enumerate(frames):
    x, y = g + (i % 2) * (w + g), top + (i // 2) * (h + 60)
    S.paste(Image.open(f'{d}/f{f:05d}.png').convert('RGB'), (x, y)); D.text((x, y + h + 10), f'{caps[i]} (clip {(f - A) / 30:.1f} s)', fill='black', font=F)
S.save(out, resolution=200)
PY
ok=1
frames=$("$FF/ffprobe" -v error -count_frames -select_streams v:0 -show_entries stream=width,height,nb_read_frames -of csv=p=0 "$OUT")
errs=$("$FF/ffmpeg" -v error -i "$OUT" -f null - 2>&1 | wc -l)
echo "$(basename "$OUT"): ffprobe (width,height,frames) $frames; decode errors $errs; $("$FF/ffprobe" -v error -select_streams v:0 -show_entries stream=codec_name,profile,level,pix_fmt,bit_rate -of csv=p=0 "$OUT")"
[ "$frames" = "$W,$H,$N" ] && [ "$errs" = 0 ] || ok=0
for f in ${STILLS//,/ }; do [ -s "$WORK/stills/f$(printf %05d $f).png" ] || ok=0; done
[ -s "$WORK/platonic-film-pilot-whole-shells-stills.pdf" ] || ok=0
ls -la "$WORK"/*.mp4 "$WORK"/*.pdf
if [ "$ok" = 1 ]; then echo "FINAL ok"; else echo "FINAL FAIL (expected $W,$H,$N with no decode errors, six stills and the PDF)"; fi
