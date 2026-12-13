#!/bin/bash
# usage: sheet.sh <out.png> <img1> ... (up to 6 images, 2 columns of 800 px)
out="$1"; shift
args=(); filt=""; lay=""; i=0
for f in "$@"; do args+=(-i "$f"); filt+="[$i]scale=800:450[v$i];"; lay+="$(( (i%2)*800 ))_$(( (i/2)*450 ))|"; i=$((i+1)); done
ins=""; for ((k=0;k<i;k++)); do ins+="[v$k]"; done
ffmpeg -y -loglevel error "${args[@]}" -filter_complex "${filt}${ins}xstack=inputs=$i:layout=${lay%|}:fill=black" "$out"
