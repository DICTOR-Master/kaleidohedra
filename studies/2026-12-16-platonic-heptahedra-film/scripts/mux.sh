#!/bin/bash
# The last step of the Platonic heptahedra film: the singing-bowl score (scripts/score.py, the n = 24 tones, 362 s loop) put under the
# three graded video-only encodes of scripts/run_film.sh, copying the video streams (as the Penta-die web release's mux.sh):
#   platonic-heptahedra-film-hq.mp4   (for DICTO: H.264 High + AAC 256 kb/s)
#   platonic-heptahedra-film.mp4      (site: H.264 Main 950 kb/s + AAC 128 kb/s, faststart)
#   platonic-heptahedra-film.webm     (site: VP9 950 kb/s + Opus 112 kb/s)
# FINAL ok only if the score's own checks pass and each output has 10860 video frames at 1920x1080, an audio stream of 362 s, and
# decodes end to end (video and audio) with no errors. FINAL is the last line. Usage: mux.sh <ffmpeg dir> <work dir> <python>
set -u
FF=$1; WORK=$2; PY=$3
HERE=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$HERE/logs"
echo "PROGRESS 0.05 score"
OMP_NUM_THREADS=8 "$PY" -u "$HERE/scripts/score.py" "$HERE/data/tones_n24.json" "$HERE/data/events.json" "$WORK/score" > "$HERE/logs/score.out" 2>&1
cat "$HERE/logs/score.out" | cut -c1-1500
grep -q "^FINAL ok" "$HERE/logs/score.out" || { echo "FINAL FAIL (score)"; exit 1; }
cp "$WORK/score-check.png" "$HERE/data/score-check.png"
A="$WORK/score.wav"; V="$WORK/platonic-heptahedra-film"
da=$("$FF/ffprobe" -v error -show_entries format=duration -of csv=p=0 "$A"); echo "audio duration $da s (video 362 s)"
echo "PROGRESS 0.6 mux"
"$FF/ffmpeg" -v error -y -i "$V-hq-video.mp4" -i "$A" -map 0:v -map 1:a -c:v copy -c:a aac -b:a 256k -ac 2 -ar 48000 -t 362 -movflags +faststart "$V-hq.mp4" &&
"$FF/ffmpeg" -v error -y -i "$V-web-video.mp4" -i "$A" -map 0:v -map 1:a -c:v copy -c:a aac -b:a 128k -ac 2 -ar 48000 -t 362 -movflags +faststart "$V.mp4" &&
"$FF/ffmpeg" -v error -y -i "$V-web-video.webm" -i "$A" -map 0:v -map 1:a -c:v copy -c:a libopus -b:a 112k -ac 2 -ar 48000 -t 362 "$V.webm" || { echo "FINAL FAIL (mux)"; exit 1; }
ok=1
for f in "$V-hq.mp4" "$V.mp4" "$V.webm"; do
  vf=$("$FF/ffprobe" -v error -count_frames -select_streams v:0 -show_entries stream=width,height,nb_read_frames -of csv=p=0 "$f")
  ad=$("$FF/ffprobe" -v error -select_streams a:0 -show_entries stream=codec_name -of csv=p=0 "$f")
  adur=$("$FF/ffmpeg" -i "$f" -map 0:a -f null - 2>&1 | grep -oE "time=[0-9:.]+" | tail -n 1)
  errs=$("$FF/ffmpeg" -v error -i "$f" -f null - 2>&1 | wc -l)
  dur=$("$FF/ffprobe" -v error -show_entries format=duration -of csv=p=0 "$f")
  echo "CHECK $(basename "$f"): video (width,height,frames) $vf; audio $ad decoded to $adur; duration $dur s; decode errors (video + audio, full) $errs; $(stat -c %s "$f") bytes; video bit rate $("$FF/ffprobe" -v error -select_streams v:0 -show_entries stream=bit_rate -of csv=p=0 "$f")"
  [ "$vf" = "1920,1080,10860" ] && [ "$errs" = 0 ] && [ -n "$ad" ] && python3 -c "import sys; sys.exit(0 if abs(float(sys.argv[1]) - 362) < 0.1 else 1)" "$dur" || ok=0
  case "$adur" in time=00:06:0[12]*) ;; *) ok=0;; esac
done
ls -la "$V-hq.mp4" "$V.mp4" "$V.webm"
if [ "$ok" = 1 ]; then echo "FINAL ok"; else echo "FINAL FAIL (frames, audio length or decode errors)"; fi
