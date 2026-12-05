#!/bin/bash
# Renders the whole Penta-die film (v3) and encodes it as mp4 (H.264 Main 4.1, 3.5 Mb/s) and WebM (VP9, 3 Mb/s). Usage: run_film.sh <shellflips 0|1> <three package dir r185> <ffmpeg dir> <playwright node_modules> <work dir>
# Frames in parallel workers (frame ranges), then scripts/encode.sh (yuv420p) with the DICTO mark (bottom right, faint), a fade in and a
# fade out; then a 12-frame contact sheet. FINAL ok only if the mp4 and the WebM each have exactly 3720 frames (124 s) at 1920x1080
# and decode end to end without errors.
set -u
SF=$1; THREE=$2; FF=$3; export PW_MODULES=$4; WORK=$5
HERE=$(cd "$(dirname "$0")/.." && pwd)
N=3720; K=8; mkdir -p "$WORK/frames"
pids=()
# frames already complete (e.g. a re-encode only): skip the render
[ "$(ls "$WORK/frames" | wc -l)" = "$N" ] && K=0 && echo "frames already rendered: encode only"
for w in $(seq 0 $((K - 1))); do
  a=$((w * N / K)); b=$(((w + 1) * N / K))
  node "$HERE/scripts/render.mjs" "$THREE" "$WORK/frames" $a $b $SF 1 > "$WORK/worker$w.log" 2>&1 &
  pids+=($!)
done
while :; do
  n=$(ls "$WORK/frames" | wc -l); echo "PROGRESS $(python3 -c "print(round($n / $N, 3))") frames ($n of $N)"
  alive=0; for p in "${pids[@]}"; do kill -0 $p 2>/dev/null && alive=1; done
  [ $alive = 0 ] && break; sleep 60
done
ok=1; for p in "${pids[@]}"; do wait $p || ok=0; done
grep -h -E "error|FILM" "$WORK"/worker*.log | sort | uniq -c | head
n=$(ls "$WORK/frames" | wc -l); echo "frames rendered: $n"
[ "$ok" = 1 ] && [ "$n" = "$N" ] || { echo "FINAL FAIL (render workers: ok=$ok, frames $n of $N)"; exit 1; }
OUT="$WORK/penta-die-shells-film-v3"
FILT="[1:v]scale=64:64,format=rgba,colorchannelmixer=aa=0.55[m];[0:v][m]overlay=W-w-40:H-h-36,fade=t=in:st=0:d=1.5,fade=t=out:st=121:d=3,format=yuv420p[v]"
# play-everywhere encodes at sensible sizes (DICTO: "a bit pointless to make such a hi-res that won't play anywhere"), both two-pass:
# mp4 H.264 Main profile level 4.1 at 3.5 Mb/s (max 5, buffer 10) with faststart; WebM VP9 at 3 Mb/s. About 50 MB each for 124 s.
"$HERE/scripts/encode.sh" "$FF" "$WORK/frames" "$HERE/page/dicto-mark.png" "$OUT" "$WORK" || { echo "FINAL FAIL (encode)"; exit 1; }
"$FF/ffmpeg" -v error -y -i "$OUT.mp4" -vf "select='eq(mod(n+155\,310)\,0)',scale=480:-1,tile=4x3:padding=4:color=0x202020" -frames:v 1 -fps_mode vfr "$OUT-sheet.png"
ok=1
for f in "$OUT.mp4" "$OUT.webm"; do
  frames=$("$FF/ffprobe" -v error -count_frames -select_streams v:0 -show_entries stream=width,height,nb_read_frames -of csv=p=0 "$f")
  errs=$("$FF/ffmpeg" -v error -i "$f" -f null - 2>&1 | wc -l)
  echo "$(basename "$f"): ffprobe (width,height,frames) $frames; decode errors (full decode) $errs"
  [ "$frames" = "1920,1080,$N" ] && [ "$errs" = 0 ] || ok=0
done
for f in "$OUT.mp4" "$OUT.webm"; do echo "$(basename "$f"): $("$FF/ffprobe" -v error -select_streams v:0 -show_entries stream=codec_name,profile,level,pix_fmt,bit_rate -of csv=p=0 "$f")"; done
ls -la "$OUT"*
if [ "$ok" = 1 ] && [ -s "$OUT-sheet.png" ]; then echo "FINAL ok"; else echo "FINAL FAIL (expected 1920,1080,$N with no decode errors for mp4 and webm, and a contact sheet)"; fi
