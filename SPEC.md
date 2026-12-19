# CLASH5 - CROSS DIMENSION 仕様書(要約版)

対象バージョン: ver. 0.9.283(2026-10-21)

> **この文書は要約です。正は次の順です: `CONSTITUTION.md` > 実コード(`js/script.js`) > `IMPLEMENTATION.md`等 > この文書。**
> 食い違いを見つけたら、この文書の方を直すこと。数値はコードの定数(`DB`、`ENEMY_PRESETS`等)が正で、ここには写しているだけ。
>
> **⚠ 取り扱い注意(第8章の秘匿技):** このリポジトリは非公開前提。公開(public)にする場合は、第8章「秘匿ルール」を先に削除すること。
> このファイルはitch.io用zipに入らない(`tools/make_itch.sh`は`index.html`・`manifest.json`・min版CSS/JS・`assets`だけを入れる)。

## 1. 概要

- スマホのブラウザで遊ぶ、3すくみ(PUNCH / UPPER / GUARD)のカードバトルゲーム。1ファイルのHTML+CSS+JS、画像・音は`assets/`。
- 公開: 2026-10-31、itch.ioのみ。データはブラウザのlocalStorage(キー`commandbattle_save_v1`)に保存。サーバーに送るのはONLINE V.S.の対戦情報だけ。
- 作者: Kotaro(BORN MAGAZINE)。

## 2. 技術構成

| 項目 | 内容 |
|---|---|
| ファイル | `index.html` / `css/style.css` / `js/script.js`(編集用)。ゲームが読むのは`js/script.min.js`・`css/style.min.css` |
| ビルド | `tools/build.sh`(esbuildでコメント・空白を除く)。編集後は必ず実行して、元ファイルとmin版を両方コミット |
| itch.io用zip | `tools/build.sh` → `tools/make_itch.sh`(OGPタグを除く) |
| 描画 | canvasにドット絵を`drawImage`。キャラは32×32pxを10倍表示、背景は96×56px |
| 音 | Web Audio(BGM・SE)。`soundOn` / `bgmVolume` / `seVolume`をセーブ |
| 乱数 | シード付き(mulberry32)。オンライン対戦で両者の展開をそろえる |
| オンライン | Firebase Realtime Database+匿名認証。ONLINE V.S.を開いた時だけ読み込む。ルールは`database.rules.json`(戻す用に`database.rules.interim.json`を残している) |
| バージョン表記 | `index.html`の3か所(`.title-version`、`style.min.css?v=`、`SCRIPT_URL ?v=`)と`AI GUIDE.md`の「現在のバージョン表記」をそろえる |

## 3. 画面・シーン構成

ロゴ → タイトル → (NEW GAME)プロローグ → デッキ構築 → バトル → リザルト → ストーリー(章ごと) → エンディング。
タイトルからはCONTINUE / TRAINING / BONUS CONTENTS / OPTION / HOW TO / RECORDSへ。シーン切替は`showScene`。関数の場所は`ARCHITECTURE.md`の関数マップを見る。

## 4. バトルシステム

### 4.1 基本ルール
- 毎ターン、5枠に手を並べ、敵の手と1枚ずつ比べる。3すくみは **PUNCH > UPPER、UPPER > GUARD、GUARD > PUNCH**(`judge`、`CONSTITUTION.md`第3条)。同じ手同士は相討ち(あいこ)。
- HPは通常100(BATTLE RUSHは敵ごとに変わる)。

### 4.2 ダメージ(`DB.DMG`)
| 項目 | 値 |
|---|---|
| PUNCH | 10(地上で連続すると1回ごとに+5) |
| UPPER | 7(空中パンチ +5) |
| METEOR! | 35 |
| CRASH!(フィニッシャー) | 50 |
| あいこ(CLASH) | 3 |
| ガード反撃 | 1 |
| FEINT! | 15 |
| MIRACLE! | 20 |
| 壁ぎわ(WALL_LAUNCH_BONUS / WALL_IMPACT) | +2 / 3 |

### 4.3 技(10種)
CHARGE / METEOR! / RISING!(2ルート) / RUSH! P+G+P / BREAK! G+P+U / CRASH!(5枚) / FEINT! P+U+G / PARRY! G+U+G / MIRACLE!(同じカード5枚)。
発動条件・効果の詳細は`IMPLEMENTATION.md`。ここでは並びだけ載せる。公開向けの資料には**CRASH!とMIRACLE!の並びを載せない**(第8章)。

### 4.4 敵の行動(`generateEnemyTurnHand`)
敵は各枠を重み付き乱数で決める。重みは次を足し合わせたもの。
1. `deck`: PUNCH/UPPER/GUARDの基本の出やすさ。
2. `favoritePatterns`: 直近に出した手が登録パターンの先頭と一致していれば、その続きの手の重みを底上げ(完成は保証しない。複数一致すれば積み上がる)。
3. `avoidPatterns`: 一致していれば続きの手の重みを下げる。
4. `firstMoveBias`: 1枚目だけに加算。
5. `smallHandThreshold`以下の手数の時だけ`smallHandBias`を加算(Alv/VAL)。
6. `noFiveOfAKind`: 5枚目で同じカード5枚(MIRACLE!)がそろわないようにする(Noah)。

### 4.5 敵一覧(`ENEMY_PRESETS`)
被弾倍率`defMult`は大きいほど痛い(0.6なら40%減)。

| キー | 名前 | deck (P/U/G) | atkMult | defMult | 個性 |
|---|---|---|---|---|---|
| ENEMY_01 | Noah | 13/4/4 | 0.8 | 1.1 | パンチ連打。一手目はPUNCH(+10)。MIRACLEを出さない。しびれやすい(numbVulnerableMult 1.5) |
| ENEMY_02 | Rita | 8/10/3 | 0.85(UPPERだけ1.4) | 指定なし(=1) | UPPER始動の空中コンボ。一手目はUPPER(+8)。通常のUPPERも強化版の見た目(alwaysSuperUpperVisual) |
| ENEMY_03 | Gald | 6/3/12 | 1.15(PUNCHだけ1.35) | 0.6(UPPERだけ1.0) | ガードを溜める。チャージ2倍が4、4倍が5。しびれ負けの確率1.25倍。一手目はGUARD(+6)・PUNCH(+3) |
| ENEMY_04 | Jack | 7/7/7 | 1.2 | 1.05 | 全部の技を満遍なく狙う。パンチが当たると半分の威力で2発目(doubleHitMult 0.5)。しびれやすい(1.25)。一手目の偏りなし |
| ENEMY_05 | Alv | 7/7/7 | 1.2 | 0.75 | 全技を狙う。手数2枚以下ならPUNCH連打(+12)。しびれにくい(0.6) |
| VAL | VAL | Alvと同じ | 1.2 | 0.75 | サブストーリーバトル専用(連戦には出ない)。Alvと能力は同じ |

**対戦モード(LOCAL V.S.・ONLINE V.S.)だけの能力の上書き**(2026-12-04、`VERSUS_PRESET_OVERRIDES`): VALは攻撃力・防御力・しびれ耐性がすべて標準(1.0)。Alvは攻撃1.2・防御0.75のまま、しびれ耐性が0.6から1.25(しびれで無条件敗北する確率が30%→62.5%)。STORY MODE・BATTLE RUSH・サブストーリーバトルでは従来どおり(Alv 0.6、VALはAlvと同じ)。
| MIFUNE | MIFUNE | 7/7/7 | 1.3 | 1.3 | LOCAL V.S.専用。攻撃も被弾も大きい |
| (雑魚) | DOLL(`RUSH_MOB_PRESET`) | 1/1/1 | — | — | BATTLE RUSHの雑魚。画像が無ければMIFUNE(training)の見た目で代用 |

連戦の順番: Noah → Rita → Gald → Jack → Alv(`ENEMY_ORDER`)。

### 4.6 BATTLE RUSH(`RUSH_TOTAL`=25、`RUSH_BOSS_EVERY`=5)
- 25人連戦。5の倍数の戦い(5/10/15/20/25人目)が中ボス(Noah→Alvの順に1回ずつ)、他は雑魚。
- 敵HP: 中ボス = min(100, 20 + 5×(何人目の中ボスか − 1))、雑魚 = min(50, 何人目の雑魚か)。
- 敵の攻撃力: 中ボス = パンチ min(10×倍率, 2 + floor(k/2))、アッパー min(7×倍率, 1 + floor((k−1)/2))(kは何人目の中ボスか。倍率はそのボスの`atkMult`/`atkMultByMove`)。雑魚 = それぞれ min(基本値, 1 + 倒した中ボスの数)。
- 回復: 雑魚を倒すと+5、中ボスを倒すと+30(上限100)。
- ランク(クリアタイム): CLASH MASTER 4:30未満 / VETERAN 5:00未満 / CHALLENGER 6:00未満 / それ以外 ROOKIE。OPTION/HOW TOを開いている間は計測停止。
- 背景・BGMは次に控える中ボスのステージ(1〜5)に合わせる。

## 5. ゲームモード

| モード | 内容 | 解放 |
|---|---|---|
| STORY MODE | Noah〜Alvとの5連戦+章ごとのストーリー | 最初から |
| TRAINING MODE | 技の練習(MIFUNEの見た目) | 最初から |
| EXTRA BATTLE | クリア済みのサブストーリーの敵と戦う(Gald/Alv等として戦える場合あり) | STORY後 |
| SUB STORY | 隠しタップで読めるサブストーリー(5体分) | STORYの各シナリオ中の隠しタップ |
| BATTLE RUSH | 25人連戦 | ゲームクリア |
| BATTLE SPEED | 戦闘速度×2の切り替え | ゲームクリア |
| SOUND TEST | 曲・SEの試聴 | BATTLE RUSHクリア |
| COSTUME | プレイヤーの見た目変更 | 対応するSUB STORYクリア |
| LOCAL V.S. | 1台2人対戦(キャラ・ステージ選択) | GIFT CODE |
| MIFUNE | LOCAL V.S.で使えるキャラ | GIFT CODE |
| ONLINE V.S. | 通信対戦 | STORY 1(Noah)クリア |

## 6. セーブデータ(`localStorage` `commandbattle_save_v1`、JSON)
`writeSaveData(patch)`が既存データとマージして書く。主なキー:

| 分類 | キー |
|---|---|
| 進行 | `storyEnemyIndex`、`defeatedEnemyIndices`、`gameClearedOnce`、`storyMaxCombo`、`perfectWins`、`specialsUsed`(技の使用記録) |
| 解放 | `unlockedSubStories`、`unlockedSkins`、`selectedSkin`、`redeemedGiftCodes`、`versusUnlocked`、`rushUnlocked`、`debugAllUnlocked`(BONUS全解放のGIFT CODE) |
| 記録 | `rushBest25`(キー名は記録保護のため据え置き)、`onlineWins` / `onlineLosses` / `onlineStreak` / `onlineBestStreak` |
| 設定 | `soundOn`、`bgmVolume`、`seVolume`、`battleSpeedX2`、`tutorialSeen` |
| オンライン | `onlineName`、`onlineMatchOpen`、`onlineTermsAgreedVer` |
| 案内表示済み | `bonusContentsAnnounced`、`costumeUnlockAnnounced`、`onlineUnlockAnnounced`、`recordsHintAnnounced`、`rushUnlockAnnounced`、`soundTestAnnounced` |

OPTIONの「進行をリセット」は解放・記録を消す(設定は残す)。詳細な対象は`doResetProgress`参照。

## 7. 解放・GIFT CODE
- 条件は第5章の表のとおり。
- GIFT CODEは入力した文字列を**PBKDF2でハッシュ化して照合**する(平文はコードにもリポジトリにも無い)。種類: LOCAL V.S.解放 / MIFUNE / BONUS全解放。
- BONUS全解放は本番にも残す(作者決定)。

## 8. 秘匿ルール(公開向け資料に載せない技)
> **⚠ このリポジトリを公開する場合はこの章ごと削除すること。** 並びはすでに配布JSの中に含まれているため、秘匿は「攻略情報として書かない」運用上のもの。

- **CRASH!**(フィニッシャー、ダメージ50): 5枚の並びが次の4通り。
  - G P G P P
  - P P G G U
  - U G P P G
  - U U G G P
- **MIRACLE!**: 同じカード5枚(P×5 / U×5 / G×5)。ダメージ20。
- 公開向けの攻略ガイド・itch.ioのページ・HOW TOには載せない。HOW TOの技表(TECHNIQUES)にも出さない。

## 9. ONLINE V.S.
- 名前: 英大文字・数字4文字。入力は変換確定時と欄を離れた時に大文字化する。
- RANDOM MATCH(人間と対戦)と FRIEND MATCH(合言葉)。**戦績に数えるのはRANDOM MATCHの人間相手のみ。**(CPUに切り替わる場合は通信なしで、相手の手は`generateEnemyTurnHand`から作る)
- 制限時間: 入力・カード選択・結果表示は各30秒。切断は15秒/60秒の猶予。
- 本番ルールは`database.rules.json`。うまく動かない時は`database.rules.interim.json`に戻す。実機2台での確認項目は`TESTING.md`「オンライン対戦」。
- itch.io上での動作(別ドメインのiframe内で匿名認証が通るか)は公開前に実機で確認する。

## 10. 素材構成(`ASSETS.md`が詳細)
- 命名: 拡張子は`.PNG`(大文字)、ファイル名部は小文字(第22条)。`imgs`のキーは短いファイル名のみ(例`'player.PNG'`)。パス付きは`Image.src` / CSS `url()` のみ。
- 画像フォルダ(`assets/images/`): `characters`(必須12枚、主人公)、`characters_enemy/enemy_1〜5`(敵の専用セット、`enemy_`接頭辞)、`characters_enemy/rush`(雑魚DOLL)、`characters_enemy/training`(MIFUNE)、`backgrounds`、`cards`、`cutscenes/opening|story|substory`(`op_*`・`story_*`・`story_title_*`・`substory_*`。APNG可)、`effects`、`icons`、`logo`、`ui`、`ogp.jpg`(GitHub Pages用。itch zipには入らない)。
- 動的に名前を作る画像がある(`bg_N`、`story_title_N`、`substory_*`等)。**「どこからも書かれていない」だけで消さない**(文字列連結で参照される)。
- 音(`assets/audio/`): `bgm`(title / prologue / story / story_5 / deck / battle / battle_1〜5 / battle_win / battle_lose / ending / jingle_story)、`se`(select / cancel / go / punch / upper / guard(_2,_3) / meteor / kabe / piyo / ko / win / refresh / menu_open / deck_plus / deck_minus)。
- フォント: `assets/fonts/PressStart2P-Regular.ttf`(SIL OFL。ライセンス文書を同梱)。

## 11. 世界観・キャラクター
- 主人公(VAL)と、5人の敵: Noah(素直なパンチ)/ Rita(空中コンボ)/ Gald(鎧・ガード)/ Jack(道化師・トリッキー)/ Alv(最後の敵、VALの裏のような存在)。
- ストーリー本文は`OPENING_SCREENS` / `STORY_SCREENS_BY_ENEMY` / `SUBSTORY_BY_ENEMY`。完成済み。

## 12. 作り直す時の注意
- 1回の変更は1目的。バージョンは上記のとおり4か所そろえる。`script.js` / `style.css`を触ったら`tools/build.sh`。
- 迷ったら: コード > `CONSTITUTION.md`(30条)の順で確認し、`TODO.md` / `KNOWN_ISSUES.md`に書かれた意図を読む。
- 意図的に残しているもの: `database.rules.interim.json`(Firebase本番ルールが確認できるまでの戻し先)、`?net=dummy`、`tools/online_test.html`、`tools/rules_check.js`。
- 公開前の残作業は`TODO.md`の「0. itch.io公開フォロー」。

## 13. 未決事項
- 敵にもFEINT! / PARRY!を使わせるか(様子見、`TODO.md` 2章)。
- VERSUSのキャラ間の強さの偏り(保留)。
- サブストーリー画像(APNG 10枚)の軽量化(任意)。
