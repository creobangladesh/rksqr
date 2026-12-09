#!/usr/bin/env bash
# Downloads every image and PDF from the current rksqr.com WordPress site into ./assets,
# and converts the renders to responsive WebP (1200w + 2400w).
# Needs: curl, and either ImageMagick (`magick`) or libwebp (`cwebp`).
#   macOS:  brew install imagemagick     (or: brew install webp)
#   Ubuntu: sudo apt install imagemagick (or: sudo apt install webp)
set -euo pipefail
cd "$(dirname "$0")"

U="https://rksqr.com/wp-content/uploads"
mkdir -p assets/src assets/img assets/icons assets/docs

if command -v magick >/dev/null; then IM="magick"
elif command -v convert >/dev/null; then IM="convert"
else IM=""; fi
if [ -z "$IM" ] && ! command -v cwebp >/dev/null; then
  echo "Install ImageMagick or cwebp first (see the top of this script)."; exit 1
fi

get() { # url dest
  if [ -s "$2" ]; then echo "  ✓ $2 (cached)"; return; fi
  echo "  ↓ $2"; curl -fsSL --retry 3 -o "$2" "$1"
}
webp() { # src dest maxwidth
  if [ -n "$IM" ]; then
    $IM "$1" -resize "${3}x${3}>" -strip -quality 80 "$2"
  else
    cwebp -quiet -q 80 -resize "$3" 0 "$1" -o "$2"
  fi
}

echo "Downloading originals…"
# name|url  (renders get 1200 + 2400 WebP variants)
RENDERS=(
  "hero|$U/2026/09/Final-01A-scaled.png"
  "facade|$U/2026/09/Final-04-scaled.png"
  "render-a|$U/2026/09/Final-06-Large.png"
  "office-floor|$U/2025/11/1625659226HPFKv.jpg"
  "render-b|$U/2026/09/Final-04B-Large.png"
  "render-c|$U/2025/11/1625659159yxCmY.jpg"
  "render-d|$U/2026/09/Final-05-Large.png"
  "render-e|$U/2025/11/16256592260pfUS.jpg"
  "coming-soon|$U/2025/11/1625659159l7E0l.jpg"
)
# single-size images
SINGLES=(
  "lobby|$U/elementor/thumbs/162565922626hcF-rf4ht1hqnzylrr88awlmbqzif2hklavn281ms9tef4.jpg|800"
  "interior|$U/elementor/thumbs/1625659159F60z4-rf4ht4b98i2gql44ufti189w783o8e6u2m0383p7wg.jpg|800"
  "brochure-cover|$U/2025/10/B-01.RGB_color.jpg|1000"
)
ICONS=(
  "pool|$U/elementor/thumbs/1554028839ZgJIn-rejl3w0efwlf8hf8aqawegl6eozw328og193awmy2s.png"
  "elevator|$U/elementor/thumbs/1630470663PS3FZ-rejl3w0efwlf8hf8aqawegl6eozw328og193awmy2s.png"
  "reception|$U/elementor/thumbs/1554029051C1yJg-rejl3v2k92k4wvglg7w9tytptb4ivd4y3wlltmoc90.png"
  "generator|$U/elementor/thumbs/1630470809J4jhU-rejl3v2k92k4wvglg7w9tytptb4ivd4y3wlltmoc90.png"
  "glazing|$U/elementor/thumbs/15541012108OdMk-rejl3t6vvehk9njbr730ozasmjdsfyxhfnamv2r4lg.png"
  "vrf|$U/elementor/thumbs/1554103797SmGBL-rejl3u4q28iul9hylphn9h297x95no17rry4ccpqf8.png"
  "rain|$U/elementor/thumbs/1630470895chv4x-rejl3u4q28iul9hylphn9h297x95no17rry4ccpqf8.png"
  "fire|$U/elementor/thumbs/1554107439zNgXI-rejl3v2k92k4wvglg7w9tytptb4ivd4y3wlltmoc90.png"
)

for row in "${RENDERS[@]}"; do
  IFS='|' read -r name url <<<"$row"; ext="${url##*.}"
  get "$url" "assets/src/$name.$ext"
  webp "assets/src/$name.$ext" "assets/img/$name-1200.webp" 1200
  webp "assets/src/$name.$ext" "assets/img/$name-2400.webp" 2400
done
for row in "${SINGLES[@]}"; do
  IFS='|' read -r name url w <<<"$row"; ext="${url##*.}"
  get "$url" "assets/src/$name.$ext"
  webp "assets/src/$name.$ext" "assets/img/$name.webp" "$w"
done
for row in "${ICONS[@]}"; do
  IFS='|' read -r name url <<<"$row"; get "$url" "assets/icons/$name.png"
done

get "$U/2025/10/rk2-768x768.png" "assets/img/logo.png"
get "$U/2026/06/RK-Square-compressed.pdf" "assets/docs/rk2-brochure.pdf"
get "$U/2026/06/Gulshan-Rancon-RK2-for-Rent-01933558822-Plans-Low-Res.pdf" "assets/docs/rk2-floor-plans.pdf"

echo
echo "Done. Sizes:"; du -sh assets/img assets/icons assets/docs
echo "assets/src holds the originals; it is git-ignored by default."
