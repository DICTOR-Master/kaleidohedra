#!/bin/bash
# FULL FILM on whole shells (DICTO 23 Dec 2026, after the whole-shell pilot: outward (moved) and inward (turned window) pieces of each
# whole shell build together; outward points a lighter tint, inward points a darker shade of the one element colour): run_film.sh
# unchanged except that it renders page-v2 (scripts/render_v2.mjs; forward film 201 s = 6030 frames at 1920x1080), takes the frame
# count and the sheet times from data/events-whole.json (written by scripts/run_stills_whole.sh), and names the outputs
# platonic-film-full-*. Same loop (forward, then backwards: 402 s, 12060 frames), grade, encodes and checks; the score is muxed after
# (scripts/mux_whole.sh). Usage: run_film_whole.sh <three package dir r185> <ffmpeg dir> <playwright node_modules> <work dir> [workers]
set -u
THREE=$1; FF=$2; export PW_MODULES=$3; WORK=$4; K=${5:-8}
HERE=$(cd "$(dirname "$0")/.." && pwd)
W=1920; H=1080; N=$(python3 -c "import json; print(json.load(open('$HERE/data/events-whole.json'))['frames'])"); NP=$((2 * N))
# JEWELS (DICTO 29 Dec): the old grade (saturation 0.62, gamma 0.714) was tuned to the pale colours and turned the jewels dark and muddy;
# the jewel film keeps the look of the approved trial stills (ungraded), sharpening only. OLD_GRADE=1 gives the 23 Dec grade.
GRADE="unsharp=5:5:0.5:5:5:0.0,format=yuv420p"
[ "${OLD_GRADE:-}" = 1 ] && GRADE="eq=saturation=0.62:contrast=1.10:gamma=0.714286,unsharp=5:5:0.5:5:5:0.0,format=yuv420p"
mkdir -p "$WORK/frames"
pids=()
[ "$(ls "$WORK/frames" | wc -l)" = "$N" ] && K=0 && echo "frames already rendered: encode only"
for w in $(seq 0 $((K - 1))); do
  a=$((w * N / K)); b=$(((w + 1) * N / K))
  node "$HERE/scripts/render_v2.mjs" "$THREE" "$WORK/frames" $a $b 1 $W $H > "$WORK/worker$w.log" 2>&1 &
  pids+=($!)
done
while [ ${#pids[@]} -gt 0 ]; do
  n=$(ls "$WORK/frames" | wc -l); echo "PROGRESS $(python3 -c "print(round(0.8 * $n / $N, 3))") frames ($n of $N)"
  alive=0; for p in "${pids[@]}"; do kill -0 $p 2>/dev/null && alive=1; done
  [ $alive = 0 ] && break; sleep 60
done
ok=1; for p in "${pids[@]}"; do wait $p || ok=0; done
grep -h -E "error" "$WORK"/worker*.log 2>/dev/null | sort | uniq -c | head
n=$(ls "$WORK/frames" | wc -l); echo "frames rendered: $n"
[ "$ok" = 1 ] && [ "$n" = "$N" ] || { echo "FINAL FAIL (render workers: ok=$ok, frames $n of $N)"; exit 1; }
# the loop: frames 0..N-1 then N-1..0 (links in pal/)
mkdir -p "$WORK/pal"; for i in $(seq 0 $((N - 1))); do a=$(printf %05d $i); ln -sfn "$WORK/frames/f$a.png" "$WORK/pal/f$a.png"; ln -sfn "$WORK/frames/f$a.png" "$WORK/pal/f$(printf %05d $((NP - 1 - i))).png"; done
echo "loop frames: $(ls "$WORK/pal" | wc -l)"
IN=(-framerate 30 -i "$WORK/pal/f%05d.png" -vf "$GRADE" -an)
OUT="$WORK/platonic-film-full"
echo "PROGRESS 0.82 encode: high-quality mp4"
"$FF/ffmpeg" -v error -y "${IN[@]}" -c:v libx264 -profile:v high -level:v 4.2 -preset slow -crf 16 -maxrate 20M -bufsize 40M -movflags +faststart "$OUT-hq-video.mp4" || { echo "FINAL FAIL (hq encode)"; exit 1; }
echo "PROGRESS 0.87 encode: web VP9 (two-pass 950 kb/s)"
VP9=(-c:v libvpx-vp9 -b:v 950k -row-mt 1 -tile-columns 2 -threads 16 -deadline good -cpu-used 2 -g 300)
"$FF/ffmpeg" -v error -y "${IN[@]}" "${VP9[@]}" -pass 1 -passlogfile "$WORK/vp9web" -f null - &&
"$FF/ffmpeg" -v error -y "${IN[@]}" "${VP9[@]}" -pass 2 -passlogfile "$WORK/vp9web" "$OUT-web-video.webm" || { echo "FINAL FAIL (webm encode)"; exit 1; }
echo "PROGRESS 0.94 encode: web H.264 Main (two-pass 950 kb/s)"
X264=(-c:v libx264 -profile:v main -level:v 4.0 -preset slow -b:v 950k -maxrate 1600k -bufsize 3200k -g 300)
"$FF/ffmpeg" -v error -y "${IN[@]}" "${X264[@]}" -pass 1 -passlogfile "$WORK/x264web" -f mp4 /dev/null &&
"$FF/ffmpeg" -v error -y "${IN[@]}" "${X264[@]}" -pass 2 -passlogfile "$WORK/x264web" -movflags +faststart "$OUT-web-video.mp4" || { echo "FINAL FAIL (web mp4 encode)"; exit 1; }
ok=1
for f in "$OUT-hq-video.mp4" "$OUT-web-video.webm" "$OUT-web-video.mp4"; do
  frames=$("$FF/ffprobe" -v error -count_frames -select_streams v:0 -show_entries stream=width,height,nb_read_frames -of csv=p=0 "$f")
  errs=$("$FF/ffmpeg" -v error -i "$f" -f null - 2>&1 | wc -l)
  echo "CHECK $(basename "$f"): (width,height,frames) $frames; decode errors (full decode) $errs; $("$FF/ffprobe" -v error -select_streams v:0 -show_entries stream=codec_name,profile,level,pix_fmt -of csv=p=0 "$f"); $(stat -c %s "$f") bytes"
  [ "$frames" = "$W,$H,$NP" ] && [ "$errs" = 0 ] || ok=0
done
# the contact sheet: 12 frames of the graded high-quality encode (10 of the forward half, 2 of the backward half), loop seconds
SHEET_T=$(python3 -c "
import json; T = json.load(open('$HERE/data/events-whole.json')); P = T['passages']; t = [6.5]
for k in 'DICTO': p = P[k]; t += [round(p['shell1'][0] + 0.6 * (p['shell1'][1] - p['shell1'][0]), 1), p['back'][0] - 0.5]
t += [2 * T['tEnd'] - 100]; print(' '.join(f'{x:.1f}' for x in t))")
echo "sheet times (loop s): $SHEET_T"
mkdir -p "$WORK/sheet"; rm -f "$WORK"/sheet/*.png
for t in $SHEET_T; do "$FF/ffmpeg" -v error -y -ss $t -i "$OUT-hq-video.mp4" -frames:v 1 "$WORK/sheet/s$(printf %06.1f $t).png"; done
echo "grade check (frames of the encode; the 0.25-0.29 saturation targets were for the 23 Dec pale colours, not the jewels):"
"$HOME/venvs/plates/bin/python" "$HERE/scripts/grade_check.py" "$WORK"/sheet/*.png
"$HOME/venvs/plates/bin/python" - "$WORK/sheet" "$OUT-sheet.pdf" "$SHEET_T" "$N" <<'EOF'
import sys, glob
from PIL import Image, ImageDraw, ImageFont
d, out, ts, N = sys.argv[1], sys.argv[2], [float(x) for x in sys.argv[3].split()], int(sys.argv[4])
files = sorted(glob.glob(f'{d}/s*.png'))
def cap(t):
    f = round(t * 30); fw = f if f < N else 2 * N - 1 - f
    return f'loop {t:.1f} s ({"forward" if f < N else "backwards"}; film {fw / 30:.1f} s)'
w, h, g, top, cw = 640, 360, 24, 110, 3
S = Image.new('RGB', (cw * w + (cw + 1) * g, 4 * (h + 44) + top + g), 'white'); D = ImageDraw.Draw(S)
try: F = ImageFont.truetype('DejaVuSans.ttf', 18); T = ImageFont.truetype('DejaVuSans.ttf', 28)
except OSError: F = T = ImageFont.load_default()
D.text((g, 28), f'Platonic heptahedra film on whole shells: the loop (forward {N / 30:.0f} s, then backwards; {2 * N / 30:.0f} s), graded, 12 frames', fill='black', font=T)
D.text((g, 68), 'D, I, C, T, O: core, whole shells 1, 2 (outward points lighter, inward points darker, built together), number row', fill='black', font=F)
for i, (f, t) in enumerate(zip(files, ts)):
    x, y = g + (i % cw) * (w + g), top + (i // cw) * (h + 44)
    S.paste(Image.open(f).convert('RGB').resize((w, h), Image.LANCZOS), (x, y)); D.text((x, y + h + 8), cap(t), fill='black', font=F)
S.save(out, resolution=150)
EOF
[ "$(ls "$WORK"/sheet/*.png | wc -l)" = 12 ] && [ -s "$OUT-sheet.pdf" ] || ok=0
ls -la "$OUT"*
if [ "$ok" = 1 ]; then echo "FINAL ok"; else echo "FINAL FAIL (expected $W,$H,$NP with no decode errors for all three files, 12 sheet frames and the PDF)"; fi
