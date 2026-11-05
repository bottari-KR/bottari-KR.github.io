#!/usr/bin/env bash
# 헤더 브랜드 마크 — 흰 배경 PNG/JPG 에서 배경을 지워 작은 투명 WebP 로 만든다. ImageMagick 만 쓴다(Pillow 없음 — 2026-11-05,
# prepare-brand-santa.py 의 numpy+Pillow 판을 magick 으로 옮김).
#
#   scripts/prepare-brand-mark.sh <입력 png/jpg> <이름 접두(예: brand-mangtae)> [출력 높이 px=128]
#
# 배경 제거 = 가장자리에서 시작하는 flood fill(거의 흰 픽셀만, fuzz 8%) — 1px 흰 테두리를 둘렀다 벗겨 네 변 전체가 시작점이 된다.
# 결과: public/media/<접두>-<내용 해시 8자>.webp — 파일명이 내용마다 달라 브라우저·CDN 캐시를 피한다. 옛 파일은 지우고
# 새 경로를 src/site.ts 의 brandMark 에 넣는다(마지막 줄에 출력).
set -euo pipefail
in=$1; prefix=$2; h=${3:-128}
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp --suffix=.png)
magick "$in" -alpha set -bordercolor white -border 1 \
  -fuzz 8% -fill none -draw 'alpha 0,0 floodfill' -shave 1x1 \
  -trim +repage -filter Lanczos -resize "x$h" \
  -channel A -blur 0x0.5 +channel \
  "$tmp"
hash=$(sha1sum "$tmp" | cut -c1-8)
out="$here/../public/media/${prefix}-${hash}.webp"
magick "$tmp" -quality 90 -define webp:alpha-quality=100 "$out"
rm -f "$tmp"
magick identify -format "%f %wx%h\n" "$out"
echo "src/site.ts brandMark: /media/${prefix}-${hash}.webp"
