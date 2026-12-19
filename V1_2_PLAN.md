# CLASH5 ver. 1.2 計画メモ(HARD MODE・EASY MODE)

作成: 2026-11-16。実装はまだ(仕様の決定まで)。新しいチャットへ引き継ぐ時は、この文書と `AI GUIDE.md`、`IMPLEMENTATION.md` を先に読むこと。
リリースは `tools/release.sh <版数> "メッセージ"`(CHANGELOG先頭に該当版の項目を書いてから実行)。

## 1. 概要
STORY MODEに、難易度を2つ足す。ストーリー(会話・演出)は変えず、敵の強さだけが変わる。
- **HARD MODE**: NORMALをクリアすると遊べる。敵が強くなる。
- **EASY MODE**(2026-11-16追加): STORYをクリアする、またはSTORYで通算10回負けると遊べる。敵が弱くなる。「ストーリーを最後まで読んでもらう」ための救済。
内部は「HARDかどうか」のフラグではなく、難易度(`easy` / `normal` / `hard`)を1つ持つ形にする(`state.storyDifficulty`のような名前を想定)。

## 2. 決定した仕様(2026-11-16)

### 画面の流れ
- STORY MODEを押した時、**EASYかHARDのどちらかが解放済みの場合だけ**、先に難易度を選ぶ窓を出す(解放済みのものだけを並べる: EASY / NORMAL / HARD)。NORMALしか選べない間は今までどおり(窓なし)。
- **NORMAL**: 今までどおりの章選択(STORY 1〜5。倒した章と次に挑む章を選べる)。
- **HARD**: NORMALとは別の記録で、STORY 1から始める。**章選択はNORMALと同じ作り**(HARDで倒した章と次の章を選び直せる。まだの章は？？？)。
- バトル画面は、TURNの下のステージ表記(「1st STAGE」「FINAL STAGE」など)が**金色**になる。見た目の違いはこれだけ(ストーリー・BGM・背景・敵の絵は同じ)。

### 敵の強さ(とりあえずの数字。試して調整する)
- **敵の攻撃力 ×1.3 前後**(全員共通の倍率から始める。敵ごとの個別設定は必要になったら足す)。
- **敵の防御力を少し上げる**: 被ダメージ ×0.8(硬さ約1.3倍)。
- **HP 2倍は採用しない**: ノア戦に「ターン数がかかりすぎる」という声があった経緯があり、全敵の戦いが約2倍の長さになってしまうため。
- 既存の `atkMult` / `defMult` / `storyDefMult` に、HARD用の係数をかける形を想定(個性との組み合わせ方は実装時に決める)。

### 記録(保存)
- HARD専用に、進行・撃破済みの章・クリア済みを別に保存する(案: `hardEnemyIndex` / `hardDefeatedIndices` / `hardClearedOnce`)。NORMALの記録には触れない。
- **解放系はNORMALの記録だけを見る**(ONLINE V.S.のキャラ解放、SUB STORYの名前表示、BATTLE RUSH・BATTLE SPEED・COSTUME・SOUND TESTなど)。HARDの記録は影響させない。
- **RECORDSの「最大COMBO」「PERFECT勝利」は、NORMALとHARDで共通**(分けない)。

### OPTIONの「進行状況のリセット」
- **NORMALもHARDも、全部消す**(確認ダイアログの文言は、HARDの記録も消えることが分かるようにする)。

### 実績
- HARDの**FINAL STAGE(5人目)に勝った瞬間**に、トースト(`showUnlockToast`)で「HARD MODE CLEAR」を知らせる(2026-11-16、エンディングの終わりから変更)。ONLINE V.S.の解放をNoahに勝った瞬間に知らせている仕組み(`announceOnlineUnlock`)と同じ作りにする。クリアの記録(`hardClearedOnce`)も、この勝った瞬間に保存する(エンディングの途中で閉じても、実績は残る)。
- **RECORDSに項目を追加**する(UNLOCKSなどの一覧。未達成の間は「？？？」とヒント。達成率にも数える)。
- **報酬は実績だけ**(コスチューム等は付けない)。

## 2.4 難易度の共通ルール(2026-11-16決定)
- **難易度(EASY・NORMAL・HARD)を変えて変わるのは、敵の強さだけ**。ストーリー、背景、BGM、敵の絵、デッキ編成、プレイヤーの強さは変えない。
- **敵の名前の表記**: バトル画面の敵の名前(`#enemyName`)に、難易度の印を付ける。EASY=`E:Noah`、HARD=`H:Noah`のような形。NORMALは今までどおり(`Noah`のまま。**大文字・小文字は今のNORMALの表記に合わせる**: `Noah`/`Rita`/`Gald`/`Jack`/`Alv`は先頭だけ大文字、`VAL`/`MIFUNE`は全部大文字。コード上も「大文字化しない」と決めてある)。STORY MODEのバトルだけに付ける(章選択の窓・決着画面・RECORDS等の名前は、今までどおり)。名前の組み立ては、バトル画面の名前表示(`js/script.js`の`playerName`/敵の名前を作る箇所)の1か所で済む。
- ステージ表記の色(HARD=金色、EASY=緑)と合わせて、バトル中に難易度が分かる。

## 2.5 EASY MODEの仕様(2026-11-16決定)

### 解放条件(どちらかを満たす)
- STORY MODEを一度クリアする(`gameClearedOnce`)。
- **STORY MODEのNORMALでの通算負けが10回に達する**。章に関係なく通算で数え、保存する(案: `storyLossCount`)。K.O.になった時に+1。HARD・EASY・BATTLE RUSH・LOCAL V.S.・ONLINE V.S.での負けは数えない。OPTIONの「進行状況のリセット」で0に戻す。
- 解放済みの印も保存する(案: `easyUnlocked`)。

### 10回負けた時の案内
- 10回目の負けの時に、**チュートリアルのウインドウと同じ形**(`TUTORIAL_PAGES` / `showTutorial`)で案内する。内容の例: 「つまずいても大丈夫。EASY MODEなら、今の章からそのまま、やさしい敵で続きが遊べます」。案内は1度だけ出す(見た印を保存。案: `easyOfferSeen`)。
- STORYをクリアして解放された場合は、案内もトーストも出さない。STORY MODEを押した時の選択窓に、EASYが並ぶだけ。

### NORMALとの連動(2026-11-16に変更: NORMAL → EASY の一方向)
- **NORMALの進行はEASYに影響する**: EASYで選べる章は、NORMALで進んだところまで(倒した章+次に挑む章)。たとえばNORMALでSTORY 2で詰まっていたら、EASYでSTORY 1〜2を選べる。
- **EASYの進行はNORMALに影響しない**: EASYで勝っても、NORMALの進行・選べる章は進まない。EASYには**専用の進行**を持つ(案: `easyEnemyIndex` / `easyDefeatedIndices`)。EASYで選べる章は、「NORMALで進んだところ」と「EASYで進んだところ」の大きい方まで。たとえばNORMALはSTORY 2のままで、EASYでSTORY 2に勝つと、EASYではSTORY 3を選べるが、NORMALはSTORY 2のまま。
- **NORMALの「全章選べる」状態**(`storyChapterPlayable`の`gameClearedOnce ||`)は、NORMALでクリアした時だけ(`normalClearedOnce`)。EASYでクリアしても、NORMALの章選択は広がらない。
- **EASYでクリアした時**: 他の解放要素(BATTLE RUSH、BATTLE SPEED、SUB STORY、COSTUME、SOUND TEST等)は通常どおり解放される(`gameClearedOnce`を立てる)。**HARDの解放はNORMALでのクリア(`normalClearedOnce`)が必要**。
- **倒した敵に結びついた解放**(ONLINE V.S.の解放、オンライン・LOCAL V.S.で選べるキャラ、敵の名前の表示=？？？の解除)は、**NORMALとEASYのどちらかで倒していれば解放する**(2026-11-16決定。オンラインのキャラ選択はEASYで倒しても解放してよい)。EASYの勝利で、NORMALの「章選択」は進まないが、これらは進む、という分け方になる。
- **既存セーブの扱い(必ず入れる)**: すでにクリア済み(`gameClearedOnce`が真)で、`normalClearedOnce`の項目が無い場合は、NORMALでクリアしたものとして扱う(EASYが無い時代にクリアしたので)。EASY専用の進行は、無い場合は0として扱う。

### 10回負けた時の案内の叩き台(`TUTORIAL_PAGES`に`easy`として足す。2ページ)
- ページ1 / タイトル「EASY MODE 解放」/ 本文:
  「敵が弱くなる「EASY MODE」が<br>選べるようになりました。<br><br>タイトルのSTORY MODEを押すと<br>難易度を選べます。<br>今の章から、そのまま続きを<br>遊べます。」
- ページ2 / タイトル「EASY MODEについて」/ 本文:
  「ストーリーはNORMALと同じで、<br>敵の強さだけが変わります。<br><br>EASYで勝っても、NORMALの進行は<br>進みません。ワザの記録は残りますが、<br>最大COMBOなどの記録は残りません。」
- 文体は**ですます調**で、お礼や励ましの言葉は入れず、淡々と説明する(2026-11-16、利用者の指示)。ボタンはNEXT→OK(既存の動き)。
- 出すタイミング: 10回目のK.O.で、K.O.の画面が出たあと(CONTINUE等のボタンを押す前)。

### 敵の強さ(叩き台。試して調整する)
- 敵の攻撃力 ×0.6 前後、被ダメージ ×1.3 前後。全員共通の倍率から始める。
- バトル画面のステージ表記(「1st STAGE」など)は**緑色**(HARDは金色)。

### 記録
- **EASYでの記録は残さない**: RECORDSの「最大COMBO」「PERFECT勝利」は、EASYのバトルでは更新しない。
- RECORDSのTECHNIQUES(ワザを出したかの記録)は、**今のまま**(EASYで出しても記録する。2026-11-16決定)。
- **RECORDSに、EASY用の項目は足さない**(2026-11-16決定。NORMALをクリアした人は、EASYを遊ばなくてよいため)。HARD MODE CLEARの項目だけを足す。

## 3. 触る場所(調査済み)
- `goStoryMode` / `openStorySelect` / `storyChapterPlayable` / `startStoryFrom`(難易度の選択窓と、HARD用の章選択)
- K.O.時の処理(STORYでの通算負けのカウントと、10回目の案内。`showTutorial`の形を流用)
- `advanceToNextEnemy`、`markEnemyDefeated`、`isEnemyDefeated`、`storyChapterPlayable`(HARD・EASYの進行を別に持つ。`state.storyEnemyIndex`は約30箇所で使われているので、難易度(`state.storyDifficulty`)で切り替える形にする)
- 敵の名前の表示(バトル画面の`enemyName`を作る箇所、`js/script.js`の4330行付近)
- `atkMultOf` / `defMultOf`(HARD・EASYの係数)
- `currentStageLabel` / `battleStageLabel`(HARDは金色、EASYは緑のclass)
- FINAL STAGE勝利時の処理(トースト。ONLINE V.S.の解放通知`announceOnlineUnlock`の呼び出し位置が参考になる)、RECORDSの描画(項目追加)、OPTIONのリセット処理
- セーブ項目の追加と読み込み(`loadSaveData`の復元部分)、`IMPLEMENTATION.md`の第6節(セーブ)・第8.5節(解放条件)の更新

## 4. テスト項目(実装時)
(EASY MODE分)
- STORYでK.O.されるたびに通算負けが増え、10回目に案内が1度だけ出る。案内のあと、選択窓にEASYが並ぶ。HARD・EASY・RUSH等での負けは数えない。
- NORMALがSTORY 2まで進んでいる時、EASYではSTORY 1〜2が選べる。EASYでSTORY 2に勝つと、EASYではSTORY 3が選べるようになるが、NORMALの章選択はSTORY 2までのまま(EASYの進行がNORMALに影響しない)。
- EASYでクリアすると、NORMALの章選択は広がらない(NORMALでクリアした時だけ、全章が選べる)。
- 敵の名前が、EASYで`E:`、HARDで`H:`、NORMALで印なしになる。
- EASYでクリアすると、BATTLE RUSH等が解放されるが、HARDは出ない。NORMALでクリアするとHARDが出る。
- EASYでNoah(STORY 1)に勝つと、ONLINE V.S.の解放が知らされる。EASYで倒した敵が、オンライン・LOCAL V.S.のキャラ選択で選べるようになる。
- EASYで、最大COMBO・PERFECT勝利が更新されない。
- 既存のクリア済みセーブで、HARDがそのまま出る(`normalClearedOnce`の移行)。
- OPTIONのリセットで、通算負けも0に戻る。
(HARD MODE分)
- クリア前: STORY MODEを押しても選択窓が出ない(今までどおり)。
- クリア後: 窓が出る。NORMALの章選択が今までどおり。HARDは最初STORY 1だけ。
- HARDで章を倒すと、HARDの進行だけが進み、NORMALは変わらない。逆も同じ。
- HARDのバトル画面でステージ表記が金色。NORMALでは金色でない。
- HARDの強さの係数が、バトルで効いている(攻撃・被ダメージ)。BATTLE RUSH・LOCAL V.S.・ONLINE V.S.には影響しない。
- HARDのFINAL STAGEに勝った瞬間にトーストが出て、RECORDSの項目が埋まる(エンディングを見る前に閉じても残る)。トーストが、勝利演出・RESULT・エンディングへの遷移と重なって見づらくならないかも確認する。
- OPTIONのリセットで、NORMALとHARDの両方が消える。
- K.O.後のCONTINUE/RETRYで、モード(HARD)が保たれる。
- 既存セーブ(HARDの項目が無い)でも、エラーなく動く。

## 5. 未決定・確認したいこと
- EASYの敵の強さの具体値(上の係数は叩き台)。
- 10回負けた時の案内の文面・ページ数(下の叩き台を確認中)。
- HARDの敵の強さの具体値(上の係数は叩き台。実際に遊んで調整する)。
- HARDの選択窓のデザイン(NORMAL / HARD の見た目)。
- HARDのバトルで、画面上にHARDと分かる表示を他に足すか(今は、ステージ表記の金色だけ)。
