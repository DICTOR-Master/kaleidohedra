#!/bin/bash
# Renders the whole Penta-die film (v2) and encodes it. Usage: run_film.sh <shellflips 0|1> <three package dir r185> <ffmpeg dir> <playwright node_modules> <work dir>
# Frames in parallel workers (frame ranges), then H.264 (yuv420p, CRF 18) with the DICTO mark (bottom right, faint), a fade in and a
# fade out; then a 12-frame contact sheet. FINAL ok only if the mp4 has exactly 3720 frames (124 s) at 1920x1080.
set -u
SF=$1; THREE=$2; FF=$3; export PW_MODULES=$4; WORK=$5
HERE=$(cd "$(dirname "$0")/.." && pwd)
N=3720; K=8; mkdir -p "$WORK/frames"
pids=()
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
"$FF/ffmpeg" -v error -y -framerate 30 -i "$WORK/frames/f%05d.png" -i "$HERE/page/dicto-mark.png" \
  -filter_complex "[1:v]scale=64:64,format=rgba,colorchannelmixer=aa=0.55[m];[0:v][m]overlay=W-w-40:H-h-36,fade=t=in:st=0:d=1.5,fade=t=out:st=121:d=3,format=yuv420p[v]" \
  -map "[v]" -c:v libx264 -preset slow -crf 18 -movflags +faststart "$WORK/penta-die-shells-film-v2.mp4" || { echo "FINAL FAIL (ffmpeg)"; exit 1; }
"$FF/ffmpeg" -v error -y -i "$WORK/penta-die-shells-film-v2.mp4" -vf "select='eq(mod(n+155\,310)\,0)',scale=480:-1,tile=4x3:padding=4:color=0x202020" -frames:v 1 -fps_mode vfr "$WORK/penta-die-shells-film-v2-sheet.png"
frames=$("$FF/ffprobe" -v error -count_frames -select_streams v:0 -show_entries stream=width,height,nb_read_frames -of csv=p=0 "$WORK/penta-die-shells-film-v2.mp4")
echo "ffprobe (width,height,frames): $frames"; ls -la "$WORK"/penta-die-shells-film*
if [ "$frames" = "1920,1080,$N" ] && [ -s "$WORK/penta-die-shells-film-v2-sheet.png" ]; then echo "FINAL ok"; else echo "FINAL FAIL (expected 1920,1080,$N and a contact sheet)"; fi
