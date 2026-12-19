#!/bin/sh
# GitHub Pages「公開用」リポジトリに置くファイル一式を書き出す(2026-11-01)。
# 使い方: tools/make_public.sh <出力先フォルダ> <公開するURL(末尾の/あり)>
#   例:   tools/make_public.sh ../clash5-public https://kotaroborn.github.io/clash5/
# ・元のリポジトリ(非公開)はそのままにして、「遊ぶのに必要なファイルだけ」を別のフォルダへ書き出す。
#   元のjs/script.js・css/style.css、ドキュメント、tools、Firebaseのルール、コミット履歴は含まれない。
# ・出力先フォルダの中身は、.git以外をすべて消してから書き出す(出力先に公開用リポジトリをクローンしておく使い方を想定)。
# ・index.htmlのOGPタグ(og:url / og:image)は、引数のURLに書き換える。
# ・先に tools/build.sh で軽量版(.min)を作り直し、変更をコミットしておくこと(git archive HEADから書き出すため)。
set -e
cd "$(dirname "$0")/.."
[ $# -eq 2 ] || { echo "使い方: tools/make_public.sh <出力先フォルダ> <公開するURL(末尾の/あり)>" >&2; exit 1; }
OUT="$1"; BASE="$2"
case "$BASE" in */) ;; *) echo "公開URLは末尾に/を付けてください: $BASE" >&2; exit 1 ;; esac
mkdir -p "$OUT"
find "$OUT" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
git archive HEAD index.html manifest.json css/style.min.css js/script.min.js assets | tar -x -C "$OUT"
sed -e "s#https://kotaroborn.github.io/combotest/#${BASE}#g" "$OUT/index.html" > "$OUT/index.html.new" && mv "$OUT/index.html.new" "$OUT/index.html"
touch "$OUT/.nojekyll"   # GitHub Pagesのjekyll処理を使わない(ファイルをそのまま配信する)
printf '# CLASH5 - CROSS DIMENSION\n\n%s\n' "$BASE" > "$OUT/README.md"
# 404.html(2026-12-11): Cloudflare Pagesはルートに404.htmlが無いと、存在しないURLにindex.htmlを200で返す(SPA扱い)。
# このゲームは「mp3が無ければwav、画像が無ければ代替」のように404を見て分岐するため、読み込みが終わらなくなる(TRAINING/BATTLE RUSHで発生)。
printf '<!doctype html><meta charset="utf-8"><title>404</title><p>404 Not Found</p>\n' > "$OUT/404.html"
echo "wrote: $OUT ($(du -sh "$OUT" --exclude=.git | cut -f1), $(find "$OUT" -path "$OUT/.git" -prune -o -type f -print | wc -l) files)"
