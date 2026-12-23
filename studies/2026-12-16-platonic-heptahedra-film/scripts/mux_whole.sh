#!/bin/bash
# FULL FILM on whole shells: mux.sh unchanged except that the score (scripts/score.py, the existing Penta-die-rule score from the pieces'
# own tones, n = 24) is fitted to data/events-whole.json (the whole-shell timings, forward 201 s, loop 402 s) and put under the
# platonic-film-full-* encodes of scripts/run_film_whole.sh, outputs platonic-film-full-hq.mp4, platonic-film-full.mp4, .webm.
# FINAL is the last line. Usage: mux_whole.sh <ffmpeg dir> <work dir> <python>
set -u
FF=$1; WORK=$2; PY=$3
HERE=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$HERE/logs"
echo "PROGRESS 0.05 score"
OMP_NUM_THREADS=8 "$PY" -u "$HERE/scripts/score.py" "$HERE/data/tones_n24.json" "$HERE/data/events-whole.json" "$WORK/score" > "$HERE/logs/score-whole.out" 2>&1
cat "$HERE/logs/score-whole.out" | cut -c1-1500
grep -q "^FINAL ok" "$HERE/logs/score-whole.out" || { echo "FINAL FAIL (score)"; exit 1; }
cp "$WORK/score-check.png" "$HERE/data/score-check-whole.png"
A="$WORK/score.wav"; V="$WORK/platonic-film-full"; L=$(python3 -c "import json; print(2 * json.load(open('$HERE/data/events-whole.json'))['tEnd'])"); NP=$(python3 -c "import json; print(2 * json.load(open('$HERE/data/events-whole.json'))['frames'])")
da=$("$FF/ffprobe" -v error -show_entries format=duration -of csv=p=0 "$A"); echo "audio duration $da s (video $L s)"
echo "PROGRESS 0.6 mux"
"$FF/ffmpeg" -v error -y -i "$V-hq-video.mp4" -i "$A" -map 0:v -map 1:a -c:v copy -c:a aac -b:a 256k -ac 2 -ar 48000 -t $L -movflags +faststart "$V-hq.mp4" &&
"$FF/ffmpeg" -v error -y -i "$V-web-video.mp4" -i "$A" -map 0:v -map 1:a -c:v copy -c:a aac -b:a 128k -ac 2 -ar 48000 -t $L -movflags +faststart "$V.mp4" &&
"$FF/ffmpeg" -v error -y -i "$V-web-video.webm" -i "$A" -map 0:v -map 1:a -c:v copy -c:a libopus -b:a 112k -ac 2 -ar 48000 -t $L "$V.webm" || { echo "FINAL FAIL (mux)"; exit 1; }
ok=1
for f in "$V-hq.mp4" "$V.mp4" "$V.webm"; do
  vf=$("$FF/ffprobe" -v error -count_frames -select_streams v:0 -show_entries stream=width,height,nb_read_frames -of csv=p=0 "$f")
  ad=$("$FF/ffprobe" -v error -select_streams a:0 -show_entries stream=codec_name -of csv=p=0 "$f")
  adur=$("$FF/ffmpeg" -i "$f" -map 0:a -f null - 2>&1 | grep -oE "time=[0-9:.]+" | tail -n 1)
  errs=$("$FF/ffmpeg" -v error -i "$f" -f null - 2>&1 | wc -l)
  dur=$("$FF/ffprobe" -v error -show_entries format=duration -of csv=p=0 "$f")
  echo "CHECK $(basename "$f"): video (width,height,frames) $vf; audio $ad decoded to $adur; duration $dur s; decode errors (video + audio, full) $errs; $(stat -c %s "$f") bytes; video bit rate $("$FF/ffprobe" -v error -select_streams v:0 -show_entries stream=bit_rate -of csv=p=0 "$f")"
  [ "$vf" = "1920,1080,$NP" ] && [ "$errs" = 0 ] && [ -n "$ad" ] && python3 -c "import sys; sys.exit(0 if abs(float(sys.argv[1]) - float(sys.argv[2])) < 0.1 else 1)" "$dur" "$L" || ok=0
  python3 -c "import sys; h, mi, se = sys.argv[1][5:].split(':'); sys.exit(0 if abs(3600 * int(h) + 60 * int(mi) + float(se) - float(sys.argv[2])) < 0.1 else 1)" "$adur" "$L" || ok=0
done
ls -la "$V-hq.mp4" "$V.mp4" "$V.webm"
if [ "$ok" = 1 ]; then echo "FINAL ok"; else echo "FINAL FAIL (frames, audio length or decode errors)"; fi
