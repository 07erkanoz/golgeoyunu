#!/bin/bash
# Yayın derlemesi gerçekten açılıyor mu: Linux paketini iki çiziciyle de
# menüde bekletir, çökerse hata verir. APK yayınlanmadan önce çalıştırılır
# (testler hata ayıklama derlemesidir, yayın derleyicisinin hatalarını
# göremez).
#   tools/acilis_dene.sh [paket] [saniye]
set -u
cd "$(dirname "$0")/.."
P=${1:-build/linux/x64/release/bundle}; S=${2:-25}; H=0
[ $# -eq 0 ] && { flutter build linux --release --dart-define=CARTOON=true >/dev/null || exit 1; }
for A in "" --impeller; do
  E=$(mktemp -d)   # oyuncunun kendi kaydına dokunulmaz
  HOME=$E XDG_DATA_HOME=$E/d XDG_CONFIG_HOME=$E/c XDG_CACHE_HOME=$E/k \
    timeout "$S" "$P/golge" $A >"$E/log" 2>&1
  K=$?
  if [ $K -eq 124 ]; then echo "açıldı, $S sn çalıştı ${A:-(Skia)}"
  else echo "ÇÖKTÜ (kod $K) ${A:-(Skia)}"; tail -5 "$E/log"; H=1; fi
done
exit $H
