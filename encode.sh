#!/bin/sh
# Frames plus sound to a playable file. This is all ffmpeg does here.
#   ./encode.sh FRAMES_DIR SOUND.wav OUT.mp4
set -eu
ffmpeg -v error -stats -y -framerate 24 -start_number 0 -i "$1/f%05d.png" -i "$2" \
  -frames:v 1080 -vf "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p" \
  -c:v libx264 -preset slow -crf 14 -profile:v high -tune film \
  -color_primaries bt709 -color_trc bt709 -colorspace bt709 -color_range tv \
  -c:a aac -b:a 320k -ar 48000 -movflags +faststart -shortest "$3"
