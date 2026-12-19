#!/bin/sh
# itch.io用のzipを作る(2026-10-04)。使い方: tools/make_itch.sh [出力先.zip]
# ・index.htmlがzipの直下に来る形(itch.ioの「HTML5」アップロードの条件)。
# ・ゲームが読み込まない物(元のjs/script.js・css/style.css、ドキュメント、tools、Firebaseのルール)は入れない。
# ・OGPタグ(og:*・twitter:card)はGitHub PagesのURLを指すため外す(itch.ioのページ側のカバー画像・説明が使われる)。assets/images/ogp.jpgも入れない。
# ・先に tools/build.sh で軽量版(.min)を作り直しておくこと。
set -e
cd "$(dirname "$0")/.."
OUT="${1:-itch_build.zip}"
case "$OUT" in /*) ;; *) OUT="$PWD/$OUT" ;; esac
TMP="$(mktemp -d)"
git archive HEAD index.html manifest.json css/style.min.css js/script.min.js assets | tar -x -C "$TMP"
rm -f "$TMP/assets/images/ogp.jpg"
grep -v -E '<meta property="og:|<meta name="twitter:card"' "$TMP/index.html" > "$TMP/index.html.new" && mv "$TMP/index.html.new" "$TMP/index.html"
rm -f "$OUT"
(cd "$TMP" && zip -q -r -X "$OUT" .)
echo "built: $OUT ($(du -h "$OUT" | cut -f1), $(unzip -Z1 "$OUT" | wc -l) entries)"
rm -rf "$TMP"
