#!/bin/bash
# Encodes the film frames for playing everywhere: mp4 (H.264 Main profile level 4.1, 3.5 Mb/s two-pass, max 5 Mb/s, faststart) and
# WebM (VP9, 3 Mb/s two-pass), both yuv420p 1920x1080 30 fps, with the DICTO mark (bottom right, faint), fade in 1.5 s, fade out 121-124 s.
# Usage: encode.sh <ffmpeg dir> <frames dir> <mark png> <output path without extension> <work dir for pass logs>
set -u
FF=$1; FR=$2; MARK=$3; OUT=$4; W=$5
FILT="[1:v]scale=64:64,format=rgba,colorchannelmixer=aa=0.55[m];[0:v][m]overlay=W-w-40:H-h-36,fade=t=in:st=0:d=1.5,fade=t=out:st=121:d=3,format=yuv420p[v]"
IN=(-framerate 30 -i "$FR/f%05d.png" -i "$MARK" -filter_complex "$FILT" -map "[v]")
X264=(-c:v libx264 -profile:v main -level:v 4.1 -preset slow -b:v 3500k -maxrate 5M -bufsize 10M)
"$FF/ffmpeg" -v error -y "${IN[@]}" "${X264[@]}" -pass 1 -passlogfile "$W/x264" -an -f null - &&
"$FF/ffmpeg" -v error -y "${IN[@]}" "${X264[@]}" -pass 2 -passlogfile "$W/x264" -movflags +faststart "$OUT.mp4" || exit 1
echo "PROGRESS 0.5 encode: mp4 done"
VP9=(-c:v libvpx-vp9 -b:v 3000k -row-mt 1 -threads 16 -deadline good -cpu-used 2)
"$FF/ffmpeg" -v error -y "${IN[@]}" "${VP9[@]}" -pass 1 -passlogfile "$W/vp9" -an -f null - &&
"$FF/ffmpeg" -v error -y "${IN[@]}" "${VP9[@]}" -pass 2 -passlogfile "$W/vp9" "$OUT.webm" || exit 1
echo "PROGRESS 1.0 encode: webm done"
