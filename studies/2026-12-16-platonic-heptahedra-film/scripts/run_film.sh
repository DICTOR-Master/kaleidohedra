#!/bin/bash
# The Platonic heptahedra film, full length (DICTO 20 Dec 2026: keep the pilot's colours; end with all five finished solids resting in
# their places; sound and the full encode): the forward film (181 s, 5430 frames at 1920x1080, 30 fps) rendered in parallel workers,
# delivered as the loop (forward, then the same frames backwards: 362 s, 10860 frames; each end frame shown twice, a held moment), graded
# as the Penta-die film (studies/2026-12-06-penta-die-film, "Grade matched to DICTO's screenshots": eq saturation, contrast 1.10, gamma,
# light sharpening; here eq=saturation 0.62, contrast 1.10, gamma 1/1.40, tuned on this film's frames to the same measured targets,
# scripts/grade_check.py), encoded video-only (the score is muxed afterwards, scripts/mux.sh):
#   - one high-quality mp4 for DICTO: H.264 High 4.2, CRF 16, yuv420p, faststart;
#   - the site's light encodes, as the Penta-die web release (full-light.sh): H.264 Main (level 4.0 for 1080p) and VP9, both two-pass
#     at 950 kb/s, keyframe every 300 frames;
# then the grade check on frames of the encode and a 12-frame contact sheet (PDF). Taken from the Penta-die film's run_film.sh.
# FINAL ok only if every frame rendered, each of the three files has exactly 10860 frames at 1920x1080 and decodes end to end with no
# errors, and the sheet exists. Usage: run_film.sh <three package dir r185> <ffmpeg dir> <playwright node_modules> <work dir> [workers]
set -u
THREE=$1; FF=$2; export PW_MODULES=$3; WORK=$4; K=${5:-8}
HERE=$(cd "$(dirname "$0")/.." && pwd)
W=1920; H=1080; N=5430; NP=$((2 * N))
GRADE="eq=saturation=0.62:contrast=1.10:gamma=0.714286,unsharp=5:5:0.5:5:5:0.0,format=yuv420p"
mkdir -p "$WORK/frames"
pids=()
[ "$(ls "$WORK/frames" | wc -l)" = "$N" ] && K=0 && echo "frames already rendered: encode only"
for w in $(seq 0 $((K - 1))); do
  a=$((w * N / K)); b=$(((w + 1) * N / K))
  node "$HERE/scripts/render.mjs" "$THREE" "$WORK/frames" $a $b 1 $W $H > "$WORK/worker$w.log" 2>&1 &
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
OUT="$WORK/platonic-heptahedra-film"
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
SHEET_T="6.5 22 36.5 46 69.5 88 102.5 113 136.5 155 250 355"
mkdir -p "$WORK/sheet"; rm -f "$WORK"/sheet/*.png
for t in $SHEET_T; do "$FF/ffmpeg" -v error -y -ss $t -i "$OUT-hq-video.mp4" -frames:v 1 "$WORK/sheet/s$(printf %06.1f $t).png"; done
echo "grade check (frames of the graded encode; targets from DICTO's screenshots: saturation 0.25-0.29, brightness 0.29-0.33):"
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
D.text((g, 28), 'The Platonic heptahedra film: the loop (forward 181 s, then backwards; 362 s), graded, 12 frames', fill='black', font=T)
D.text((g, 68), 'D, I, C, T, O: each comes forward from its ghost, builds core and shells 1, 2 (number row), and rests in its place', fill='black', font=F)
for i, (f, t) in enumerate(zip(files, ts)):
    x, y = g + (i % cw) * (w + g), top + (i // cw) * (h + 44)
    S.paste(Image.open(f).convert('RGB').resize((w, h), Image.LANCZOS), (x, y)); D.text((x, y + h + 8), cap(t), fill='black', font=F)
S.save(out, resolution=150)
EOF
[ "$(ls "$WORK"/sheet/*.png | wc -l)" = 12 ] && [ -s "$OUT-sheet.pdf" ] || ok=0
ls -la "$OUT"*
if [ "$ok" = 1 ]; then echo "FINAL ok"; else echo "FINAL FAIL (expected $W,$H,$NP with no decode errors for all three files, 12 sheet frames and the PDF)"; fi
