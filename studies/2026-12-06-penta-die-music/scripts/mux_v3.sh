#!/bin/bash
# Mux the v2-timeline score (the v3 render has the same event timeline as v2) into the v3 film: WebM (VP9 copied, Opus audio) and
# mp4 (H.264 copied, AAC audio); then decode both end to end. Usage: mux_v3.sh <film-v3.webm> <film-v3.mp4> <score.wav> <out dir> <ffmpeg dir>
set -u
WEBM=$1; MP4=$2; WAV=$3; OUT=$4; FF=$5
"$FF/ffmpeg" -v error -y -i "$WEBM" -i "$WAV" -map 0:v:0 -map 1:a:0 -c:v copy -c:a libopus -b:a 192k "$OUT/penta-die-shells-film-v3-music.webm" || { echo "FINAL FAIL (webm mux)"; exit 1; }
"$FF/ffmpeg" -v error -y -i "$MP4" -i "$WAV" -map 0:v:0 -map 1:a:0 -c:v copy -c:a aac -b:a 256k -movflags +faststart "$OUT/penta-die-shells-film-v3-music.mp4" || { echo "FINAL FAIL (mp4 mux)"; exit 1; }
ok=1
for f in "$OUT/penta-die-shells-film-v3-music.webm" "$OUT/penta-die-shells-film-v3-music.mp4"; do
  err=$("$FF/ffmpeg" -v error -xerror -i "$f" -f null - 2>&1 | head -3)
  fr=$("$FF/ffprobe" -v error -select_streams v:0 -count_frames -show_entries stream=nb_read_frames -of csv=p=0 "$f")
  af=$("$FF/ffprobe" -v error -select_streams a:0 -show_entries stream=codec_name -of csv=p=0 "$f")
  ad=$("$FF/ffmpeg" -i "$f" -map 0:a -f null - 2>&1 | grep -o "time=[0-9:.]*" | tail -1)
  echo "$(basename "$f"): video frames $fr, audio $af, audio decoded to $ad, decode errors: ${err:-none}"
  [ -z "$err" ] && [ "$fr" = 3720 ] || ok=0
done
[ $ok = 1 ] && echo "FINAL ok" || echo "FINAL FAIL"
