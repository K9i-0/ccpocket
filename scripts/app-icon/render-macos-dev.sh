#!/usr/bin/env bash
# Renders the icon of the macOS development app ("Sozoro Dev", the Debug and
# Profile builds) from the release icon: the same picture with a yellow band
# across the bottom, labelled DEV where the size allows. Requires ImageMagick.
#
# Run after render.sh whenever the release icon changes.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
ASSETS="$ROOT/apps/mobile/macos/Runner/Assets.xcassets"
SRC="$ASSETS/AppIcon.appiconset"
OUT="$ASSETS/AppIcon-Dev.appiconset"
BAND="#FFC400"

mkdir -p "$OUT"
cp "$SRC/Contents.json" "$OUT/Contents.json"

for size in 16 32 64 128 256 512 1024; do
  band=$((size * 28 / 100))
  top=$((size - band))
  args=("$SRC/app_icon_$size.png"
    -fill "$BAND" -draw "rectangle 0,$top $size,$size")
  # Below 64px the letters turn to mush; the band alone marks the icon.
  if [ "$size" -ge 64 ]; then
    args+=(-fill black -font Helvetica-Bold -pointsize $((band * 78 / 100))
      -gravity south -annotate "+0+$((band * 12 / 100))" DEV)
  fi
  magick "${args[@]}" "$OUT/app_icon_$size.png"
done
echo "Wrote $OUT"
