#!/bin/bash
# Canlı izleme için küçük kareler (eksik olanları tamamlar)
cd "$(dirname "$0")"
for d in oyun/*; do a=$(basename $d); mkdir -p hafif/$a; for f in $d/a*.png; do n=$(basename $f .png); b=b${n#a}; [ -s $d/$b.png ] && [ ! -s hafif/$a/$b.webp ] && echo "$d $n $b $a"; done; done | xargs -P4 -L1 sh -c 'magick $0/$1.png -resize 1056x -quality 82 hafif/$3/$1.webp && magick $0/$2.png -resize 1056x -quality 82 hafif/$3/$2.webp'
for d in hafif/*; do echo "$(basename $d) $(ls $d/b* 2>/dev/null | wc -l)"; done
