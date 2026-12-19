# TODO(未実装・予定)

実装済みの内容は [`IMPLEMENTATION.md`](./IMPLEMENTATION.md) を参照。
ここに記載する内容は、コード内のコメントで「今後実装予定」「準備中」等と明記されている、または関数が定義済みでも呼び出されておらず機能していないことをコードから確認できたものに限る。

**2026-09-27に全項目を実コードと突き合わせて再確認し、優先度順に並べ替えた。** サウンド再生・敵の行動パターン(favoritePatterns等)・STORY MODEの敵進行・敵ごとの専用グラフィック・HOW TOの本文は、いずれもこの時点で実装済みであることを確認できたため一覧から削除した(詳細は`CHANGELOG.md`参照)。同日、`IMPLEMENTATION.md`に一切記載が無かったBONUS CONTENTS/COSTUME/SOUND TEST/SPEED/GIFT CODE/SUB STORY/EXTRA BATTLE/実際のBGM・SE再生システムのドキュメント化も完了した。

## 0. itch.io公開フォロー(2026-10-05、次のチャットへの引き継ぎ。ここを最初に読むこと)

現在地: GitHub本番版は ver. 0.9.281(デバッグ解放ブロック削除済み)。itch.io用zipは10月5日(ver. 0.9.252)に作ったもので、公開前に最新版で作り直して上げ直すこと(`tools/make_itch.sh`で作り直せる。先に`tools/build.sh`。esbuildがPATHに無い環境では `ESBUILD=<esbuildのパス>` を指定する)。デバッグ解放版はコミット bdf32bd(ver. 0.9.250)。

利用者(Kotaro)が行う作業と、フォローしてほしいこと:
- [ ] Cloudflare Pagesで公開する場合(2026-12-01): コードの変更は不要(通信は`https://clash5-14a47-default-rtdb.firebaseio.com`とgstatic CDNへ直接つなぐだけで、ドメインを見ていない)。①Firebaseコンソール→Authentication→設定→承認済みドメインに`<プロジェクト名>.pages.dev`(独自ドメインならそれも。`*.pages.dev`のワイルドカードは不可、プレビュー用の`<ハッシュ>.<プロジェクト名>.pages.dev`は別扱い)を追加。②APIキーにHTTPリファラ制限があるなら、Google CloudコンソールのAPIとサービス→認証情報で同じドメインを追加。③Cloudflare Pagesはルートに`404.html`が無いと存在しないURLにindex.htmlを200で返すため、TRAINING/BATTLE RUSHが読み込み中のまま止まる(2026-12-11に判明)。`tools/make_public.sh`が`404.html`を入れる。④公開用フォルダは`tools/make_public.sh <出力先> https://<プロジェクト名>.pages.dev/`で作る(OGPのURLだけがそのURLに変わる)。ビルドコマンドは無し、出力ディレクトリはリポジトリ直下。
- [ ] itch.ioにzipをHTML5としてアップロード・Play in browser設定・画面サイズ(縦長の携帯向け、例: 420×780から調整)。
- [ ] Firebaseコンソールで、itch.ioの配信ドメインを認証の許可ドメインに追加。APIキーにHTTPリファラ制限があれば、そちらにも追加(匿名認証がitch.ioの埋め込み=別ドメインから通るか、実機で要確認)。通らない場合の切り分けと対処を手伝う。
- [ ] itch.io上(非公開のまま)で、2台でオンライン対戦(RANDOM MATCH・FRIEND MATCH)・名前変更・BONUS ALLリセット・ギフトコードを確認。
- [ ] 不具合が出たら、直してGitHub版・itch.io版の両方のzipを作り直す(バージョンは`index.html`3か所と`AI GUIDE.md`をそろえて上げる)。
- [ ] 攻略ガイド(.docx、あれば)の解放条件を更新(ONLINE V.S.=STORY 1クリア、BATTLE RUSH・BATTLE SPEED=ゲームクリア、SOUND TEST=BATTLE RUSHクリア、SUB STORY=STORY nシナリオ中の隠しタップ、COSTUME=SUB STORY nクリア、LOCAL V.S.・MIFUNE=GIFT CODE)。

任意(決めていない): リザルトの「NEW RECORD!」の表記/サブストーリー閲覧画面の「◀︎戻る」。(大きい画像2枚の軽量化は2026-10-21に実施済み)
BONUS全解放のGIFT CODEは本番にも残す(利用者決定)。コードの平文はリポジトリに無い。

## 1. リリース前に必ず対応(最優先)

- **リリースの段取り(2026-10-01、利用者の方針)**: 最終調整が終わったら、一度すべてのファイルを渡し、①GitHub用のデバッグ解放版、②GitHub用の本番版(下記のデバッグ解放ブロックを削除)を作る。その後③itch.io用の本番版を適用して終了する予定。
  - ~~本番版では`js/script.js`の圧縮(minify)も行う~~ → 2026-10-02に対応済み(`tools/build.sh`で軽量版`js/script.min.js`/`css/style.min.css`を作り、ゲームはそちらを読み込む)。
  - itch.io版では、`index.html`のOGPタグ(og:url / og:image)がGitHub PagesのURLを指しているため、差し替えるか削除する。→ 2026-10-04、`tools/make_itch.sh`でzipを作る時に削除するようにした(GitHub版のindex.htmlはそのまま)。

- ~~動作確認用のデバッグ解放ブロック~~ → 2026-10-04(ver. 0.9.251)に`boot()`から削除済み(GitHub本番版)。デバッグ解放版は、削除の直前のコミット bdf32bd(ver. 0.9.250)。BONUS全解放のGIFT CODEは本番にも残している。

## 1.5 リリース後のアップデート予定

- **オンライン対戦(合言葉対戦+ランダムマッチ)**: v1リリース後に追加する予定(2026-10-03、利用者と相談済み)。決まったこと・進め方・コードの接点は [`ONLINE_PLAN.md`](./ONLINE_PLAN.md) にまとめてある。着手時は新しい会話でまずそれを読むこと。
  - 段階1〜4はすべて実装済み(段階4: 制限時間・HOW TO・本番用セキュリティルール、ver. 0.9.223)。
  - **本番用のルール(`database.rules.json`)をFirebaseコンソールのルールに貼ること**(ver. 0.9.223以降)。貼った後、実機2台で`TESTING.md`「オンライン対戦」を確認する。うまく動かない時は、暫定ルール(`database.rules.interim.json`)を貼り直せば元に戻る。
  - 2026-10-04: BONUS全解放のGIFT CODEは本番版にも残す(利用者決定)。コードの平文はリポジトリに無く、知らなければ使えない。公開前にやること: 起動時のデバッグ解放ブロック(`boot()`)だけを外す。このGIFT CODEは外さない。
  - 2026-10-04: ONLINE V.S.はv1から入れる方針に変わった(STORY 1クリアで解放、GIFT CODEなし)。Firebaseを読み込むのはONLINE V.S.を使った時だけ。itch.io版(iframe内)での動作確認が残っている。

## 2. 保留(対応するかどうかは未定、意図的に据え置き)

- ~~`specialsUsed`の実績としての活用~~ → 2026-09-30、RECORDSのTECHNIQUESとして表示するようになった(全10種)。SOUND TESTの解放条件はゲームクリアに一本化済み。
- **敵もFEINT!・PARRY!を出す**(2026-10-01): 敵の手札にP U G / G U Gが並ぶと敵も発動する。特にPARRY!は「次の1枚は必ず負け」なので、理不尽に感じるようなら敵だけ発動率を下げる等を検討(様子見)。
- **VERSUSのキャラ間の強さの偏り(特にVAL=Alvと同じ能力値)の調整は、とりあえずおいておく**(2026-09-27、利用者の判断により保留)。

## 3. テキスト・シナリオ

- プロローグ・本編ストーリー(`OPENING_SCREENS`/`STORY_SCREENS_BY_ENEMY`)、および各敵のサブストーリー(`SUBSTORY_BY_ENEMY`、隠しタップで見られる5体分)の本文はいずれも完成済み。
- 隠しタップの座標(`STORY_HIDDEN_TAP_POS_BY_ENEMY`)は5人目(ENEMY_05)まで設定済み(2026-09-27完了。ENEMY_05のみ判定矩形の高さを35%に広げてある)。

## 4. HOW TO(遊び方)

- 2026-10-01、モード別のHOW TO(TRAINING / BATTLE RUSH / EXTRA BATTLE / LOCAL V.S.)とワザ表(TECHNIQUES)を実装済み(`IMPLEMENTATION.md`「7. UI機能」参照)。

## 5. ローカル対戦(VERSUS)まわりの調整

- キャラ・ステージの解放条件自体(`vsCharUnlocked`/`vsAvailableStages`)は実装済みだが、上記1.のデバッグブロックにより現状は常に全解放されて見える点に注意。
- キャラ間の強さの偏り調整は上記2.の通り保留中。

## 6. 不明点: ドキュメントの欠落期間(2026-09-27判明)

- GitHub上の `CONSTITUTION.md` / `AI_GUIDE.md` は2026-08-06の版(当時の第26条まで)以降、一度も再アップロードされていなかったことが判明した。一方、実コード(`js/script.js`)や他のMarkdown(`CHANGELOG.md`等)はその後も継続的に更新されており、コード自体は最新の状態にある。
- 2026-08-06以降に作られていたはずの第27〜33条相当(本来の条文番号・内容は不明)の原文そのものは復元できなかったが、同日、利用者の指示によりClaude(このセッション)がプロジェクト用に書き溜めてきたメモ(overview/technical-notes等)を参照し、EXTRA BATTLE・SUB STORY・BONUS CONTENTS・SPEED・GIFT CODE・VERSUS・デバッグ解放ブロック等、既知の実装内容の裏付けとして活用した。これらのメモは開発の経緯・意図の要約であり、条文の原文そのものではないため、`CONSTITUTION.md`には実コードから確認できる内容のみを新条文(第27〜30条)として追記済み。
- もし上記メモにも残っていない、コードにコメントとしても残っていない意図(演出の細かい調整値の理由など)に心当たりがあれば教えてほしい。見つかり次第、正式な条文として追記する。

## 7. 画像アセット

- ローカルの作業ディレクトリには`assets/`フォルダが存在しないが、これは実際の画像ファイル(バイナリ)をこの作業環境に同期していないためであり、**GitHub上には既にアップロード済みで実際に動作している**(2026-09-27、利用者確認済み)。ローカル側の見た目だけの制約であり、対応不要。
