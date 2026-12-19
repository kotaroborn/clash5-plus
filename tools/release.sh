#!/bin/bash
# リリース一括実行(2026-11-07)。使い方: tools/release.sh 1.0.6 "コミットメッセージ"
# 先に CHANGELOG.md の先頭へ「- ver. 1.0.6」を含む項目を書いておくこと(無ければ中断する)。
# 版数の更新 → ビルド → 非公開版にcommit/push → 公開版(clash5)を作り直して push → Cloudflare Pages用zip作成(itch用は2026-12-15にやめた)。
# DRY=1 を付けると、push を行わず(commitまで)確認だけできる。
set -e
VER="$1"; MSG="${2:-ver. $1}"
[ -n "$VER" ] || { echo "使い方: $0 1.0.6 \"メッセージ\""; exit 1; }
NUM="${VER//./}"            # 1.0.6 → 106 → v=1006 の形にするため下で整形
V4=$(printf '%d%02d%d' "${VER%%.*}" "$(echo "$VER" | cut -d. -f2)" "$(echo "$VER" | cut -d. -f3)")
cd "$(dirname "$0")/.."
ROOT=$(pwd)
head -20 CHANGELOG.md | grep -q "ver. $VER" || { echo "CHANGELOG.md の先頭に 'ver. $VER' の項目がありません"; exit 1; }
sed -i -E "s/ver\. [0-9]+\.[0-9]+\.[0-9]+/ver. $VER/; s/\?v=[0-9]+/?v=$V4/g" index.html
sed -i -E "s/ver\. [0-9]+\.[0-9]+\.[0-9]+(\`\(css)/ver. $VER\1/; s/\?v=[0-9]+/?v=$V4/g" "AI GUIDE.md"
export ESBUILD="${ESBUILD:-/opt/npm-tools/node_modules/@esbuild/linux-x64/bin/esbuild}"
sh tools/build.sh
ZIP="clash5_cloudflare_$VER.zip"
git add -A
git commit -q -m "$MSG (ver. $VER)

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01J8mamwxEfGRUR5mo5BybqR" || echo "(コミットする変更なし)"
if [ -z "$DRY" ]; then git fetch -q origin main && git rebase -q origin/main && git push -q origin HEAD:main; fi
# 公開版
PUB=/home/claude/clash5-public
rm -rf "$PUB"; git clone -q --depth 1 https://github.com/kotaroborn/clash5 "$PUB"
# 2026-12-12: 公開版はCloudflare Pages用のURL(OGP等)で作る。GitHub Pagesにも同じ内容がそのまま出る(動作は同じ)
bash tools/make_public.sh "$PUB" https://clash5-game.pages.dev/ >/dev/null
( cd "$PUB" && git add -A && git commit -q -m "ver. $VER

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01J8mamwxEfGRUR5mo5BybqR" && { [ -n "$DRY" ] || git push -q origin HEAD:main; } || echo "(公開版に変更なし)" )
# 2026-12-15: itch.io版は作らない。配るzipはCloudflare Pages用(公開版と同じ内容。GitHub Pages用の補助ファイルを除く)だけ。tools/make_itch.shは残してある。
CFDIR=$(mktemp -d)
bash tools/make_public.sh "$CFDIR" https://clash5-game.pages.dev/ >/dev/null
rm -f "$CFDIR/.nojekyll" "$CFDIR/README.md" "$ROOT"/clash5_cloudflare_*.zip
( cd "$CFDIR" && zip -q -r -X "$ROOT/$ZIP" . )
rm -rf "$CFDIR"
echo "完了: ver. $VER  zip=$ROOT/$ZIP"
