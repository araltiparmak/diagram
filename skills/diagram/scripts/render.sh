#!/usr/bin/env bash
# Draw a .d2 source as SVG and PNG, hand-drawn; SKETCH=0 draws it clean.
# Usage: render.sh <file.d2> [out-dir]   (out-dir defaults to ./diagrams-out)
# Prints the files, the size, and what check.mjs finds wrong with the picture. <name>.preview.png is the one to
# read: the picture as a reader sees it, in a page column 700 px wide.
set -euo pipefail

find_chrome() {
  for c in "${CHROME:-}" \
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge" \
    google-chrome chromium chromium-browser microsoft-edge; do
    [[ -n "$c" ]] && { [[ -x "$c" ]] || command -v "$c" >/dev/null 2>&1; } && { echo "$c"; return; }
  done
  echo "no Chrome/Edge found: set CHROME=/path/to/browser" >&2; exit 1
}

src="${1:?usage: render.sh <file.d2> [out-dir]}"
[[ "$src" == *.d2 ]] || { echo "render.sh draws .d2, not $src" >&2; exit 2; }
out="${2:-diagrams-out}"
mkdir -p "$out"; out="$(cd "$out" && pwd)"
base="$(basename "${src%.*}")"
svg="$out/$base.svg" png="$out/$base.png" preview="$out/$base.preview.png"
here="$(cd -P "$(dirname "$0")" && pwd -P)"   # physical path: the skill is symlinked into ~/.claude/skills
skill="$(dirname "$here")"
chrome="$(find_chrome)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
rm -f "$svg" "$png" "$preview"   # a failed run leaves no old picture behind

# ICONS/ in a source stands for the local icon folder; an icon that is not there yet is fetched once.
while IFS= read -r icon; do
  [[ -s "$skill/icons/$icon.svg" ]] || "$here/fetch-icons.sh" >/dev/null || true
  [[ -s "$skill/icons/$icon.svg" ]] ||
    { echo "no icon $icon; known: $(cut -f1 "$here/icons.tsv" | paste -sd' ' -)" >&2; exit 1; }
done < <(grep -o 'ICONS/[a-z0-9/-]*\.svg' "$src" | sed 's|ICONS/||; s|\.svg$||' | sort -u)
# `...@style` in a source finds style.d2 beside it, so both go into the temp folder.
sed "s|ICONS/|$skill/icons/|g" "$src" > "$tmp/$base.d2"
cp "$skill/style.d2" "$tmp/"
# ELK's own gap between columns makes a left-to-right route too wide.
flags=(--elk-nodeNodeBetweenLayers=20 --elk-edgeNodeBetweenLayers=10)
[[ "${SKETCH:-1}" != 0 ]] || flags+=(--sketch=false)
for to in "$svg" "$png"; do
  scale=(); [[ "$to" == "$svg" ]] || scale=(--scale 1)   # a D2 PNG at scale 1 has two pixels per px
  d2 "${flags[@]}" ${scale[@]+"${scale[@]}"} "$tmp/$base.d2" "$to" 2>"$tmp/d2.log" || { cat "$tmp/d2.log" >&2; exit 1; }
done

[[ -s "$png" ]] || { echo "render.sh: no PNG was written for $src" >&2; exit 1; }
printf '%s\n' "$svg" "$png" "$preview"
read -r w h < <(grep -o 'viewBox="[^"]*"' "$svg" | head -1 | tr -d '"' | awk '{ printf "%d %d\n", $3 + .99, $4 + .99 }')
awk -v w="$w" -v h="$h" 'BEGIN { printf "size %d x %d (%.1f:1)\n", w, h, w / h }'

# One browser run takes the preview and prints the page, which holds the report.
read -r pw ph < <(awk -v w="$w" -v h="$h" 'BEGIN { s = 700 / w; if (1000 / h < s) s = 1000 / h; if (s > 1) s = 1; printf "%d %d\n", w * s + .5, h * s + .5 }')
{
  printf '<!doctype html><meta charset="utf-8"><style>body{margin:0}body>svg{display:block;width:%spx;height:%spx}</style>' "$pw" "$ph"
  sed '1s/^<?xml[^>]*?>//' "$svg"
  printf '<pre id="report" hidden>\n\nUNCHECKED check.mjs stopped before its end\n</pre><script type="module">\n'; cat "$here/check.mjs"; printf '</script>\n'
} > "$tmp/check.html"
report="$("$chrome" --headless --disable-gpu --hide-scrollbars --virtual-time-budget=5000 --window-size="$pw,$ph" \
  --screenshot="$preview" --dump-dom "file://$tmp/check.html" 2>/dev/null |
  sed -n '/<pre id="report"/,/<\/pre>/p' | sed '1d;$d; s/&lt;/</g; s/&gt;/>/g; s/&amp;/\&/g')"
[[ -n "$report" && -s "$preview" ]] || { echo "render.sh: the check did not run for $svg" >&2; exit 1; }
echo "$report"
