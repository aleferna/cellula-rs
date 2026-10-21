#!/bin/bash

rundir=$1
outfile=$2
framerate=$3
scale=${4:-1}
skip=${5:-0}   # drop 1 frame every $skip frames; 0 disables skipping

filters=()
if [ "$skip" -gt 0 ]; then
    filters+=("select='not(eq(mod(n,$skip),$((skip-1))))',setpts=N/FRAME_RATE/TB")
fi
if [ "$scale" -ne 1 ]; then
    filters+=("scale=iw*$scale:ih*$scale:flags=neighbor")
fi

vf=()
if [ ${#filters[@]} -gt 0 ]; then
    vf=(-vf "$(IFS=,; echo "${filters[*]}")")
fi

ffmpeg -framerate "$framerate" -pattern_type glob -i "$rundir/images/*.webp" \
"${vf[@]}" -c:v libx264 -crf 18 -pix_fmt yuv444p "$outfile"