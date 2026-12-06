#!/bin/bash
# Renders the Penta-die film (v4: forward 120 s, delivered as a 240 s loop: forward then reversed) and encodes mp4 (H.264 Main 4.1, 3.5 Mb/s) and WebM (VP9, 3 Mb/s). Usage: run_film.sh <shellflips 0|1> <three package dir r185> <ffmpeg dir> <playwright node_modules> <work dir>
# Frames in parallel workers (frame ranges), then scripts/encode.sh (yuv420p) with the DICTO mark (bottom right, faint)
# (v4: no fades); then a 12-frame contact sheet. FINAL ok only if the mp4 and the WebM each have exactly 7200 frames (240 s) at 1920x1080
# and decode end to end without errors.
set -u
SF=$1; THREE=$2; FF=$3; export PW_MODULES=$4; WORK=$5
HERE=$(cd "$(dirname "$0")/.." && pwd)
# N forward frames rendered; the delivered loop has NP = 2N (forward, then reversed)
N=3600; K=8; NP=$((2 * N)); mkdir -p "$WORK/frames"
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
OUT="$WORK/penta-die-shells-film-v4"
# the loop (v4): frames 0..N-1 then N-1..0 again (a palindrome; each end frame shown twice, a held moment), as links in pal/
mkdir -p "$WORK/pal"; for i in $(seq 0 $((N - 1))); do a=$(printf %05d $i); ln -sfn "$WORK/frames/f$a.png" "$WORK/pal/f$a.png"; ln -sfn "$WORK/frames/f$a.png" "$WORK/pal/f$(printf %05d $((NP - 1 - i))).png"; done
echo "loop frames: $(ls "$WORK/pal" | wc -l)"
# play-everywhere encodes at sensible sizes (DICTO: "a bit pointless to make such a hi-res that won't play anywhere"), both two-pass:
# mp4 H.264 Main profile level 4.1 at 3.5 Mb/s (max 5, buffer 10) with faststart; WebM VP9 at 3 Mb/s; no fades (the film loops).
"$HERE/scripts/encode.sh" "$FF" "$WORK/pal" "$HERE/page/dicto-mark.png" "$OUT" "$WORK" || { echo "FINAL FAIL (encode)"; exit 1; }
"$FF/ffmpeg" -v error -y -i "$OUT.mp4" -vf "select='eq(mod(n+300\,600)\,0)',scale=480:-1,tile=4x3:padding=4:color=0x202020" -frames:v 1 -fps_mode vfr "$OUT-sheet.png"
ok=1
for f in "$OUT.mp4" "$OUT.webm"; do
  frames=$("$FF/ffprobe" -v error -count_frames -select_streams v:0 -show_entries stream=width,height,nb_read_frames -of csv=p=0 "$f")
  errs=$("$FF/ffmpeg" -v error -i "$f" -f null - 2>&1 | wc -l)
  echo "$(basename "$f"): ffprobe (width,height,frames) $frames; decode errors (full decode) $errs"
  [ "$frames" = "1920,1080,$NP" ] && [ "$errs" = 0 ] || ok=0
done
for f in "$OUT.mp4" "$OUT.webm"; do echo "$(basename "$f"): $("$FF/ffprobe" -v error -select_streams v:0 -show_entries stream=codec_name,profile,level,pix_fmt,bit_rate -of csv=p=0 "$f")"; done
ls -la "$OUT"*
if [ "$ok" = 1 ] && [ -s "$OUT-sheet.png" ]; then echo "FINAL ok"; else echo "FINAL FAIL (expected 1920,1080,$NP with no decode errors for mp4 and webm, and a contact sheet)"; fi
