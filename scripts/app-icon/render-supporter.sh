#!/usr/bin/env bash
# Renders the four Supporter app icons (light/dark x theme colors/single
# color) with make_svg.py and writes the in-app previews, the iOS alternate
# icon sets and the Android adaptive icons. The default icon (dark, glow) is
# rendered by render.sh. Requires inkscape and ImageMagick (magick).
#
# The first two keep the names of the icons they replaced (the former CC
# icons): an installed app may have that iOS alternate icon or Android
# activity-alias selected, so those names must stay.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
APP="$ROOT/apps/mobile"
res="$APP/android/app/src/main/res"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

render() { # mode -> $work/mode.png (1024)
  python3 "$ROOT/scripts/app-icon/make_svg.py" "$1" > "$work/$1.svg"
  inkscape "$work/$1.svg" --export-type=png \
    --export-filename="$work/$1.png" -w 1024 -h 1024 >/dev/null 2>&1
}

# mode : iOS icon set
for pair in light_theme:SupporterLightOutline dark_theme:SupporterProCopperEmerald \
  light_mono:SupporterLightMono dark_mono:SupporterDarkMono; do
  mode="${pair%%:*}"
  set_dir="$APP/ios/Runner/Assets.xcassets/${pair#*:}.appiconset"
  render "$mode"
  render "${mode}_fg"

  # In-app preview.
  magick "$work/$mode.png" -alpha off -resize 512x512 "$APP/assets/icon_$mode.png"

  # iOS: same files as the default set, no alpha.
  mkdir -p "$set_dir"
  cp "$APP/ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json" "$set_dir/"
  for f in "$APP/ios/Runner/Assets.xcassets/AppIcon.appiconset"/*.png; do
    px="$(sips -g pixelWidth "$f" | awk '/pixelWidth/{print $2}')"
    magick "$work/$mode.png" -alpha off -resize "${px}x${px}" "$set_dir/$(basename "$f")"
  done

  # Android: adaptive foreground, legacy square icon, adaptive icon XML.
  bg="ic_launcher_background"
  [[ "$mode" == light_* ]] && bg="ic_launcher_light_background"
  for d in mdpi:48:108 hdpi:72:162 xhdpi:96:216 xxhdpi:144:324 xxxhdpi:192:432; do
    IFS=: read -r density legacy fg <<< "$d"
    magick "$work/${mode}_fg.png" -resize "${fg}x${fg}" \
      "$res/drawable-$density/ic_launcher_${mode}_foreground.png"
    magick "$work/$mode.png" -alpha off -resize "${legacy}x${legacy}" \
      "$res/mipmap-$density/ic_launcher_$mode.png"
  done
  cat > "$res/mipmap-anydpi-v26/ic_launcher_$mode.xml" <<XML
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
  <background android:drawable="@color/$bg"/>
  <foreground android:drawable="@drawable/ic_launcher_${mode}_foreground"/>
</adaptive-icon>
XML
done
echo "Rendered the Supporter icons."
