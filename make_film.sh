#!/bin/sh
# Builds the program, renders every missing frame, mixes the sound, and encodes the film.
#   ./make_film.sh [draft|preview|final]
# Stop it whenever you like: finished frames are kept, and the next run carries on from there.
set -eu
cd "$(dirname "$0")"
mode=${1:-final}
case "$mode" in draft|preview|final) ;; *) echo "usage: $0 [draft|preview|final]" >&2; exit 2 ;; esac
frames="out/film_$mode"
film=the_last_elevator.mp4
name="the_last_elevator_$mode.mp4"
[ "$mode" = final ] && name=$film

mkdir -p out
blood build -o out/elevator --opt 3
if [ -f sound/samples/bossa.wav ]; then
  ./out/elevator sound out/sound.wav 16
elif [ -f out/sound.wav ]; then
  echo "no recordings in sound/samples: using the mix in out/sound.wav"
elif [ -f "$film" ]; then
  echo "no recordings in sound/samples: using the sound of $film"
  ffmpeg -v error -i "$film" -vn -c:a pcm_s24le out/sound.wav
else
  echo "The recordings are not in the repository. Download $film from the releases page," >&2
  echo "put it in this folder, and run this again: its sound will be used." >&2
  exit 1
fi
./out/elevator render "$mode" 0:1080 "$frames"
./encode.sh "$frames" out/sound.wav "$name"
