#!/bin/bash
# Renders the Play Store icon, feature graphic and phone screenshots from tools/store/shots/
# into fastlane/metadata/android/en-US/images/ (the layout `fastlane supply` and Play Console uploads use).
# Needs Google Chrome. Raw shots are 1344x2992 emulator captures (Pixel 10 Pro XL, demo-mode status bar).
set -euo pipefail
cd "$(dirname "$0")"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
OUT=../../fastlane/metadata/android/en-US/images
mkdir -p "$OUT/phoneScreenshots" "$OUT/tenInchScreenshots"
PAGE="file://$PWD/render.html"

shoot() { # size out hash
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files \
    --force-device-scale-factor=1 --window-size="$1" --screenshot="$2" "$PAGE#$3" 2>/dev/null
}

shoot 512,512 "$OUT/icon.png" "icon"
shoot 1024,500 "$OUT/featureGraphic.png" "feature"

i=1
while IFS='|' read -r img caption theme; do
  shoot 1080,1920 "$OUT/phoneScreenshots/$i.png" "shot|$img|$caption|$theme"
  i=$((i + 1))
done <<'EOF'
01-editor.png|Markdown, styled as you type|light
03-library.png|Every note, one swipe away|light
04-preview.png|A clean preview, rendered on your phone|light
05-pill.png|Select text to format it|light
07-focus.png|Focus on one sentence at a time|light
02-dark.png|Light, dark and pure black|dark
06-settings.png|Typeface, size, theme and little else|light
EOF

cp shots/08-tablet.png "$OUT/tenInchScreenshots/1.png"
ls -R "$OUT"
