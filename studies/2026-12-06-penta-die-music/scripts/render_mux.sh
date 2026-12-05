#!/bin/bash
# The whole score for one version of the film: score.py (WAV + check plot + log), AAC/M4A, and the film with the music muxed in
# (video stream copied unchanged). Usage: render_mux.sh <tones.json> <events.json> <film.mp4> <out prefix> <ffmpeg dir>
# FINAL ok only if score.py ends FINAL ok and the muxed film has the same video frames as the film, one audio stream, and the
# audio is as long as the film (within 0.1 s).
set -u
TONES=$1; EVENTS=$2; FILM=$3; OUT=$4; FF=$5; HERE=$(cd "$(dirname "$0")/.." && pwd)
echo "PROGRESS 0.0 score"
"$HOME/venvs/plates/bin/python" -u "$HERE/scripts/score.py" "$TONES" "$EVENTS" "$OUT-music" | tee "$OUT-music.out"
tail -n 1 "$OUT-music.out" | grep -q "^FINAL ok" || { echo "FINAL FAIL (score)"; exit 1; }
echo "PROGRESS 0.7 encode"
"$FF/ffmpeg" -v error -y -i "$OUT-music.wav" -c:a aac -b:a 256k "$OUT-music.m4a" || { echo "FINAL FAIL (aac)"; exit 1; }
"$FF/ffmpeg" -v error -y -i "$OUT-music.wav" -c:a libvorbis -q:a 7 "$OUT-music.ogg" || { echo "FINAL FAIL (ogg)"; exit 1; }
echo "PROGRESS 0.8 mux"
"$FF/ffmpeg" -v error -y -i "$FILM" -i "$OUT-music.wav" -map 0:v:0 -map 1:a:0 -c:v copy -c:a aac -b:a 256k -movflags +faststart "$OUT.mp4" || { echo "FINAL FAIL (mux)"; exit 1; }
vf=$("$FF/ffprobe" -v error -select_streams v:0 -count_packets -show_entries stream=nb_read_packets -of csv=p=0 "$FILM")
mf=$("$FF/ffprobe" -v error -select_streams v:0 -count_packets -show_entries stream=nb_read_packets -of csv=p=0 "$OUT.mp4")
na=$("$FF/ffprobe" -v error -select_streams a -show_entries stream=index -of csv=p=0 "$OUT.mp4" | wc -l)
ad=$("$FF/ffprobe" -v error -select_streams a:0 -show_entries stream=duration -of csv=p=0 "$OUT.mp4")
vd=$("$FF/ffprobe" -v error -select_streams v:0 -show_entries stream=duration -of csv=p=0 "$FILM")
"$FF/ffmpeg" -v info -i "$OUT-music.m4a" -af volumedetect -f null - 2>&1 | grep -E "max_volume|mean_volume"
echo "video frames: film $vf, muxed $mf; audio streams $na; durations: audio $ad s, video $vd s"; (cd "$(dirname "$OUT")" && ls -la "$(basename "$OUT")"*)
python3 -c "import sys; sys.exit(0 if abs($ad - $vd) < 0.1 else 1)" && [ "$vf" = "$mf" ] && [ "$na" = 1 ] && echo "FINAL ok" || echo "FINAL FAIL (checks)"
