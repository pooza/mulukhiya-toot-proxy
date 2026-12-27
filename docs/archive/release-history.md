# リリース履歴

CLAUDE.md から分離した過去のリリースノート。直近リリースは [CLAUDE.md](../CLAUDE.md) を参照。

## リリース済み: 5.49.0（2026-11-28）

本番 4 台へデプロイ済み（12:04〜12:08・shallu → zugoga → gomander → vulcan・`main` の `af03e96d`・Ruby 4.0.10 据え置き）。[リリースノート](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.49.0)（PR #4951）。全台 version 5.49.0・health 200・`config: OK`・FreeBSD 3 台は monit 復帰・vulcan は 3 ユニットとも `NRestarts=0`。

- vulcan は上げる前に `schedules` に個人の `decoration_initialize_<名前>` が無い＝実況中の人がいないことを確かめた
- デプロイ直後の error は shallu の Threads のリモートアカウントの 404 が 1 件だけ（平常）


- #4936（about の `features` に、利用者向けのハンドラの切り替えが使えるかのフラグ。capsicum#1398 の依頼・**最低条件**）
- #4832（ナウプレで無関係な曲の URL が載る。2026-11-23 に on-hold を外した）
- #4938（Akkoma の残りの棚卸し: 投稿テンプレートと投稿の一括削除の確認・`false` のままの設定を「作れる（次の段階として起票）」と「対象外」に仕分ける。実装はしない）
- #4939（Akkoma: Annict の連携）
- #4850（Mastodon 5.0 の harness 検証。2026-11-26 に「Mastodon 5.0 対応」から移した＝ v5.0.0-rc.1（11-25）が出たので、RC での実走をこの版で受ける。閉じるのは stable での実走と `verified` の昇格のあと。この版のうちに stable が出なければ、RC の記録を残して次の版へ送る）
  - 2026-11-28: v5.0.0-rc.2 で実走して 0 failures / 0 errors（2021 tests・189 omissions）。stable は週明けの見込みで、5.49.0 は週末に出す（ユーザー判断）ため、#4850 は 5.50.0 へ送った

範囲を決めたときの判断（2026-11-23・ユーザー）:
- #3877（Mastodon 形式のタグづけ）は念のために残すが、よほどでなければ戻さない。Misskey が `Update` に対応しておらず、分かって使わないとむしろ有害
- on-hold のほかの 5 件（#4893・#4873・#4301・#4298・#3157）は条件がそろっていない
- Akkoma のデコは Misskey だけの機能なので対象外（`docs/pleroma.md` を直した）
- Akkoma は「淡々と実装していけばよい」（2 件を切らさない決まりのまま）

- ✅ **Misskey 2026.11.1 を harness で検証し、verified を昇格した**（2026-11-26）。develop `f38ecdec` で 2013 tests / **0 failures / 0 errors** / 173 omissions（5.48.0 のゲートと omission 同数）。重大な脆弱性の修正を含む版

2026-11-28 の進み具合: #4936（PR #4943）・#4832（PR #4944）・#4938（PR #4947）を develop へマージした（Issue はリリースで閉じる）。#4938 で、Mastodon 系の全部でテスト用アカウントの添付の一括削除が動いていなかったのを直した。棚卸しで起票した #4945（Akkoma の ALT 編集）・#4946（Akkoma のリピート）は急がないので、[マイルストーン 5.50.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/654) を作って載せた（ユーザー: 緊急性の無い新しい Issue を開発中の版に足すのは不自然）。

2026-11-26（ユーザー）: #4851（新 UI への移植待ち）と #4893（用語の追従。同日 on-hold を外した＝ pooza/mastodon の台帳の知らせ待ち）は「Mastodon 5.0 対応」に置いたまま。待っているものが届いた時点の開発中の版で受ける。
2026-12-03: v5.0.0 の stable が出たので、マイルストーン「Mastodon 5.0 対応」の説明からリリース待ちを外した。#4851・#4893 はリリースではなく pooza/mastodon の作業（移植のステージング適用・用語台帳の確定）を待っているので、置き場所は変えない。#4893 の stable の ja 訳は rc.2 と同じ（Issue にコメント）。

2026-11-28: #4939（PR #4948）をマージ。#4850 は stable 待ちのため 5.50.0 へ送った（RC の記録は上）。

### リリース前レビュー（5 観点）の結果（2026-11-28）

`v5.48.0..develop`（製品コード 150 行ほど）を Sonnet 5 本で。**赤 0**。行き先はユーザーが決めた（私の案どおり）。

- 黄（本リリースで直した）: `DecorationApplyWorker#save_live` を `update!` に変えたとき（d22660c4）、`update` が持っていた `e.alert` が落ちて、実況のデコの記録が書けなかったことが log にしか残らなくなっていた → PR #4949 で `alert` してから raise し直す
- 記録のみ: ナウプレの曲名照合は 1〜2 文字の曲名だと包含判定が緩い（#4832 の前より悪くはない）
- 記録のみ: `AnnictService#crawl` の `touch` が全件の投稿の後にあり、途中で webhook が落ちると同じ記録を毎分投稿し直す（2023 年から・今回の差分ではない）
- 記録のみ（緑）: `media_statuses` が Hash の応答を `to_a` で崩す（ginseng は 2xx 以外を例外にするのでまず通らない）／`AnnictService.accounts` を 1 回の取り込みで 3 回作る／`DEFAULT_LIMIT` の `private_constant`・「ハンドラー」表記の混在・`status_delete_limit` の二重定義

### リリース準備の結果（2026-11-28）

- **セキュリティ**: Dependabot の open 0・bundler-audit 問題なし。5.48.0 のあとで lock の addressable が 2.10.0 に上がっており、その上で ginseng-redis 2.1.3 は DSN のパスワードを例外の `cause` に平文で載せうる・ginseng-core 7.1.1 は読めない URL の例外を包まずに抜けさせる → **PR #4950 で ginseng-core v7.2.0・ginseng-redis v2.1.5 を取り込み**、`bundle update` のルーチン分も同梱。ginseng-fediverse v10.0.1（全角＃のフッタ・Misskey でタグが増える）は v10.0.0 と同じく③見送り
- **harness 3 系統**（develop `c411cac6`・各系とも別シェルで相手以外の変数 0 本）:
  - Mastodon v4.7.6: `controller=mastodon url=http://localhost:3000` 2022 tests / **0 failures / 0 errors** / 189 omissions
  - Misskey 2026.11.1: `controller=misskey url=http://localhost:3001` 2022 tests / **0 failures / 0 errors** / 173 omissions
  - Pleroma（dev29・Akkoma 3.20.1）: `controller=pleroma url=https://st.akkoma.b-shock.org` 2022 tests / **0 failures / 0 errors** / 180 omissions
- **ステージング 5 台**（dev24〜27・dev29、`c411cac6`）: `config: OK`・外から health 200（全項目 OK）・version 5.49.0・about に `user_handler_config: true`。dev29 は `feature/4939-pleroma-annict` から develop へ戻した。dev29 のテスト用アカウントの Annict 連携は残してある（ユーザー判断）


## リリース済み: 5.48.0（2026-11-22）

本番 4 台へデプロイ済み（21:30〜21:34・shallu → zugoga → gomander → vulcan・`main` の `fc377360`・Ruby 4.0.10 据え置き）。[リリースノート](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.48.0)（PR #4937）。全台 version 5.48.0・health 200・`config: OK`・FreeBSD 3 台は monit 復帰・vulcan は 3 ユニットとも `NRestarts=0`。起動時の libheif は 4 台とも `enabled: false`（FreeBSD 3 台 1.23.6・vulcan 1.21.2。基準 1.23.7）。

- vulcan は上げる前に、Sidekiq の Redis（db 2）の `schedules` に個人の `decoration_initialize_<名前>` が無い＝実況中の人がいないことを確かめた（あるのは定期の `decoration_initialize` だけ）
- デプロイ直後の shallu のログの error 2 件は Annict の `Net::ReadTimeout`（#4801 の平常）

[マイルストーン 5.48.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/650)。`config/application.yaml` は 5.48.0 へバンプ済み（2026-11-18）。

- #4912（実況のデコ。付けたデコの ID を別に保存して、それだけを外す・通知に番組名とデコ名・実況中かどうかと外れる時刻を返す API。範囲は 2026-11-17 にユーザーが決めた）
- #4880 の手順 4（`MecabRemoteDictionary` とスキーマの `mecab` 型を消す）。注意書きは 5.47.0 の wiki とリリースノートで出した
- #4920（Akkoma のメディアカタログで、項目ごとの Redis の接続と同期の取得。引き金は Akkoma の本番投入）
- ginseng-core v7.1.0・ginseng-piefed v0.7.0 の取り込み（2026-11-18 のピンのずれ）
- #4928（ginseng-youtube v4.0.1・ginseng-redis v2.1.3 の取り込み。どちらも patch で急ぎではない）
- #4924（HEIF を開く libheif の基準の版を設定で上げられるようにする。⚠ 設定はコードの値より下げられない形に）

5 件とも PR で develop へ入った（#4930〜#4934・2026-11-21）。

### リリース前レビュー（5 観点）の結果（2026-11-21）

範囲は `v5.47.2..develop`（32 ファイル・+835/−241）。**赤は 0 件**、セキュリティは指摘なし。黄 5・緑 3 の行き先はユーザーが決めた。

- **掃除 PR で直した**（ステージング検証の前）: デコを付けてから記録を書いていた順番（書き込みが落ちると外れなくなる）・`docs/api.md` にデコの 3 つの口・
  メタデータの取得に落ちた側が別のスレッドのファイルを消しうる件（#4920 で入れた行）・廃止した辞書の型の案内を wiki と同じ `relative` に・`compose_template_container.rb` の古いコメント
- **リリース後の更新で直す**: wiki（`実況に関する設定項目`・`ImageFormatConvertHandler`・MeCab の 3 ページの「予定」の書き方）
- **直さない**: 定数の置き場所・`VALID_KEYS` の重複（読みにくさだけ）
- ⚠⚠ **デプロイの直前に見る（記録のみ）**: 更新をまたいで実況中だった人は、1 回限りデコが外れずに残る（5.47.2 にあった「記録が無ければ設定のデコを外す」逃げ道が無くなった）。
  デコは Misskey だけなので **vulcan で、デプロイの時点に実況中の人がいないこと**を見てから上げる（Sidekiq の `decoration_initialize_*` の予約）

### リリース準備の結果（2026-11-22）

- **セキュリティ**: Dependabot 0 件・bundler-audit 0 件（advisory-db 2026-11-21）。`bundle update` は `ecaf3086`（11-21）。main から develop への戻し漏れなし
- **harness**（develop `9bb753c8`・3 系統とも 0 failures / 0 errors）:

  | 系 | 結果 |
  | --- | --- |
  | `controller=mastodon url=http://localhost:3000`（v4.7.6） | 2012 tests / 4228 assertions / 189 omissions |
  | `controller=misskey url=http://localhost:3001`（2026.11.0） | 2012 tests / 4283 assertions / 173 omissions |
  | `controller=pleroma url=https://st.akkoma.b-shock.org`（3.20.1） | 2012 tests / 4349 assertions / 180 omissions |

  omission は 5.47.2 と同数（Mastodon・Misskey）。⚠ Mastodon と Misskey を**並べて走らせると、モロヘイヤの Redis（6379）を取り合ってログに `Background save already in progress` が出る**（結果は緑。気になるなら 1 系統ずつ）
- **ステージング**: dev24〜27 は 11-21 13:14 に `ecaf3086` で再起動済み（docs だけの差）。4 台とも health 200・version 5.48.0。dev29 は 5.47.0 のままだったので develop へ上げた（health 200）
  - #4912: dev27 で `decoration/list` 200・`decoration/live` は `{"live":false}`・`decoration/restore` は 404（外すデコが無い）、dev25（Mastodon）の `decoration/live` は 404。⚠ 実況の始まりから終わりまでの通しは見ていない（単体テストのみ）
  - #4880: ステージング 5 台・本番 4 台の `local.yaml` に `mecab` は 0 件（上げても設定エラーにならない）
  - #4924: `LibHeif.summary` は dev25 `1.23.6`・dev27 `1.21.2` とも `safe_version: "1.23.7"`・`enabled: false`（閉じたまま）
  - #4920: dev29 の `/mulukhiya/api/media` は 200・メタデータあり・1 回目 0.52 秒 → 2 回目 0.18 秒。再起動の後にエラーなし
  - WebUI: 画面のファイル（`views/`・`public/`）の変更は無し。dev29 のメディアカタログはユーザーが目視で OK。dev27 の設定画面はデコが未登録で選択肢が出ない（ダイスキーで出る想定・ユーザー判断で省略）。`docs/api.md` の認証の表記を Bearer に直した（`1a2b3105`）

## リリース済み: 5.47.2（2026-11-19・ホットフィックス）

本番 4 台へデプロイ済み（21:35〜21:37・shallu → zugoga → gomander → vulcan・`main` の `769b71b5`・**Ruby 4.0.9 → 4.0.10**）。[リリースノート](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.47.2)。全台 version 5.47.2・Ruby 4.0.10・YJIT 有効・health 200・`config: OK`・monit 復帰・vulcan は 3 ユニットとも `NRestarts=0`。

- **PR #4927（#4926）**: `.ruby-version` を 4.0.10 へ。Ruby の正規表現と String の脆弱性 7 件（2026-11-18 の告知）。うち 2 件は細工した文字列を `downcase` するだけで起き、モロヘイヤは投稿本文のハッシュタグを `downcase` しているので当たる。起票は ginseng-style の配布（pooza/ginseng-style#156）、サーバー側は pooza/chubo2#316
  - 同梱の bundler は 4.0.20 のままで `BUNDLED WITH` は動かず、`Gemfile.lock` の差分なし
  - harness（ブランチ・4.0.10）: Mastodon v4.7.6 1992 tests / 189 omissions・Misskey 2026.11.0 1992 tests / 173 omissions。両系とも **0 failures / 0 errors**。Pleroma 系は回していない（ホットフィックス）
  - ステージングは dev25 / dev27 にブランチのまま載せて health・version・YJIT を確かめた
- ⚠ **Ruby を上げる回は、本番で先に `RBENV_VERSION=<新しい版> bundle install` を流しておくと、止めている時間が短くなる**（lock が動かない回に限る。サービスは止めずに gem だけ入る）。今回は 4 台とも 1 分前後で済んだ
- ⚠ zugoga だけ再起動 20 秒後の health が 503 で、直後に取り直すと 200。内訳は取れていない（再起動直後の一過性と見ている）
- ⚠ CI の Mastodon 系は `apt install` の 10 分タイムアウト（Ubuntu のミラーにつながらない）で 2 回落ち、3 回目で緑
- ⚠ ステージングで別ブランチを `git fetch origin` だけで取れないことがある（refspec が develop だけ）。`+refs/heads/<branch>:refs/remotes/origin/<branch>` を明示する。**取得が成功してから sidekiq を止める**（dev25 で止めたまま数十秒 503 にした）

## リリース済み: 5.47.1（2026-11-18・ホットフィックス）

本番 4 台へデプロイ済み（07:21〜07:22・`main` の `4e46cad0`）。[リリースノート](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.47.1)。全台 version 5.47.1・health 200・`config: OK`・monit 復帰・vulcan は `NRestarts=0`。develop へは PR #4925 で戻した（version 行は develop の 5.48.0 を採った）。

- **PR #4923**: HEIF を開く libheif の基準（`LibHeif::SAFE_VERSION`）を 1.23.4 → 1.23.7。5.47.0 のデプロイ後に、ユーザーの「ダイスキーで HEIF を使うには」という質問から調べて分かった
  - 1.23.4 のあとも勧告が続いていた（1.23.5 は 09-21・1.23.6 は 10-05 で high 4 件・1.23.7 は 10-26 で high 13 件。ヒープの解放後の使用・バッファ溢れを含む）。未修正の high が 1 件（`stsc` の二乗の CPU 消費・GHSA-74mj-m37q-h3q9）
  - FreeBSD 3 台（quarterly の pkg は 1.23.6）は 07:02〜07:22 の間だけ HEIF を開いていた。その間に HEIF の取り込みは無かった
  - dev25（1.23.6）でブランチのまま `enabled: false` と、HEIF の取り込みが 422 になることを確かめた
- ⚠ **固定の版はすぐ古くなる。**基準を上げるときは `gh api repos/strukturag/libheif/security-advisories` の `patched_versions` の最大を見る。設定で上げられるようにする件は #4924（5.48.0）
- ⚠ **vulcan（Ubuntu 26.04 LTS）は版の判定では開かない。**LTS は修正を版の番号を変えずに取り込み（`1.21.2-3ubuntu0.7`）、libheif の GHSA には CVE 番号が無いので、Ubuntu の変更履歴と突き合わせられない
- ⚠ HEIF の取り込みを試すとき、`X-Mulukhiya` ヘッダを付けるとモロヘイヤを素通りする（Mastodon が 500 を返す）

## リリース済み: 5.47.0（2026-11-18）

本番 4 台へデプロイ済み（07:02〜07:04・shallu → zugoga → gomander → vulcan・`main` の `cc57848c`・Ruby 4.0.9 据え置き）。[リリースノート](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.47.0)。全台 version 5.47.0・health 200・`config: OK`・monit 復帰・vulcan は 3 ユニットとも `NRestarts=0`。デプロイ後の Sentry の新着なし。
起動時の libheif のログは、FreeBSD 3 台が 1.23.6 で開き、vulcan は 1.21.2 で閉じている（#4734 の設計どおり）。

[マイルストーン 5.47.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/647)（クローズ済み・#4880 は 5.48.0 へ移した）。2026-10-31 に on-hold を見直し、止める条件が無くなっていたものを載せた。

- リリースの準備（2026-11-18）:
  - 掃除 PR #4921 をマージした（CI 緑・Codex 指摘なし）。`bundle update`（puma 8.1.2・sinatra 4.2.2・websocket-driver 0.9.0 ほか）は develop へ直接（`c426c559`）。Dependabot 0 件・bundler-audit 脆弱性なし
  - harness（`c426c559`）: Mastodon v4.7.5 1992 tests / 189 omissions・Misskey 2026.11.0 1992 tests / 173 omissions・Akkoma 3.20.1 1992 tests / 180 omissions。3 系統とも **0 failures / 0 errors**
  - ステージング 4 台（`c426c559`）: `config: OK`・health 200・version 5.47.0。dev25 / dev27 で `GET /handler/list` に alert のハンドラが出ないこと、libheif のログ（dev25 は開く・dev27 は閉じる）を確かめた。設定画面のハンドラの節（Y1）はユーザーが目視した
  - リリース PR #4922。リリースノートに #4880 の注意書き（mecab 型は 5.48.0 で読めなくなる予定）を入れた

- ✅ **2026-11-10（5.46.0 のリリース後）に develop へ 3 本マージした**（ユーザー承認・どれも CI 緑・Codex 指摘なし）:
  - #4902（手順 12 の掃除）: 元の投稿が公開・未収載でなければ、リアクションの返信は相手だけに送る（Misskey は `visibleUserIds` も渡す）／Pleroma の絵文字をパスへ符号化／`docs/api.md` に Pleroma の口。
    ⚠ 非公開の投稿への返信を実際に送る経路（特に Misskey の `specified`）は未確認。5.47.0 の harness とステージングで見る
  - #4894（#4195・利用者向けのハンドラ一覧）→ #4895（#4196・切り替え）。#4895 に develop を取り込むとき、`api_controller.rb`・`handler.rb`・`docs/api.md` の競合を両方残す形で解いた。
    ⚠ 噛み合わせを 1 か所直した: `toggleable: false` のハンドラは一覧の `disabled` を常に false にする（利用者の設定が効かないので、動いているのに無効と見えていた）
  - ✅ **#4197（設定画面）も同日に PR #4903 でマージした**（ユーザー承認・CI 緑）。環境設定の画面に「ハンドラ」の節を足した。
    Codex の P2（同じチェックを続けて切り替えると、返る順で逆の値が保存される）は `2da431b7` で直し、返信・👍 済み。
    dev25 でブランチのまま API（一覧 31 件・切り替え 200・切り替えられないもの 422）とユーザーの目視で確かめた。⚠ `/mulukhiya/app/test` の JS のテストは未実行（ブラウザ拡張が Vivaldi で使えない）。
    ⚠ `POST /handler/config` は本文の `token` だけでは 403。`Authorization` ヘッダが要る（画面は axios の既定のヘッダで送るので問題ない）
- ✅ **#4896 + #4899 を PR #4904 でマージした**（2026-11-10・ユーザー承認・CI 緑・Codex 指摘なし）。ginseng-core v7.0.0・fediverse v8.0.0（ほか style v1.1.15・postgres v2.0.3・web / youtube v4.0.0）。
  `Listener` はストリーミングのトークンをヘッダで渡す。harness 3 系統とも 0 failures / 0 errors（`2c55b4ab`）。
  dev25 / dev27 でブランチのままデーモンを止めて起動し直し（7.0.0 の身元の確認で止まらない）、info の bot へのメンションで listener の最後のイベントが更新されることを確かめた（Misskey の `main` も認証されている）。
  ⚠ Mastodon はフォローしていない相手からの DM を通知のリクエストへ回すので、listener の確かめは**未収載のメンション**で送る。
  ⚠ **#4895 のテスト（`UserHandlerConfigTest`）は harness でだけ 4 件落ちていた**（偽物を `sns` で差していて、`before` が作る本物が残る）。`sns_class` の差し替えに直した（`af9911c7`）。CI には harness が無いので表に出なかった
- 🟡 **#4898 の 1・3・4 を PR #4905 でマージした**（2026-11-10・ユーザー承認・CI 緑・Codex 指摘なし）。
  gem と同じ中身の写しを消した（`MisskeyService#oauth_server_metadata`・`Environment.name` / `test?` / `development?` / `production?`・`Postgres.config?`）。
  ginseng-redis は v2.1.0。JSON の `get` / `set` の写し 7 本を `JSONStorage` へ寄せた。写しの `MediaMetadataStorage#get` は、無い鍵で NameError を投げていた（`supernil`）。
  ロックの道具と Postgres の `connected?` / `reconnect` / `pool` は残すと決めた（ユーザー判断）。返せる余地は pooza/ginseng-redis#81・pooza/ginseng-postgres#122 で伝えた。
  dev25 / dev27 で health 200 を確かめ、`ScheduledStatusStorage` の往復と `MediaMetadataStorage` の無い鍵（nil）も確かめた。
  ✅ 残りの 2（`Mulukhiya::Redis#initialize` の写し）は、pooza/ginseng-redis#80 の着地を受けて 2026-11-15 に消した（`74a0b5fd`・ginseng-redis v2.1.1）。#4898 の作業はすべて済んだ
- ✅ **#4897 を PR #4906 でマージした**（2026-11-10・ユーザー承認・CI 緑・Codex 指摘なし）。`ItunesMusicVideoURI` で `/music-video/` を `/jp/music-video/<id>` へ短縮する。
  ユーザー判断で、曲（`/song/`）の短縮でも `?uo=4` を落とすようにした。dev25 / dev27 で、MV と曲の URL がハンドラで書き換わることを確かめた。
  ⚠ CI の Misskey 系は、この日 2 回とも `apt install` の 10 分タイムアウトで落ちた（テストより前）。落ちたジョブだけ流し直すと緑になった
- ✅ **#4900 を PR #4907 でマージした**（2026-11-10・ユーザー承認・CI 緑・Codex 指摘なし）。Pleroma 系（Akkoma）で WebUI の自分の投稿の一覧（`data.account_timeline`）を使えるようにした。
  `app/query/pleroma/statuses.sql.erb` で activities から公開・未収載・フォロワー限定の自分の投稿を引き、`Status` は API から読む（`service` にトークンを持たせてフォロワー限定も読む）。
  dev29 で一覧・検索・2 ページ目を確かめた。Pleroma 系の全件は 1957 tests / 0 failures / 0 errors。dev29 は develop に戻し、dev25 / dev27 へも反映した（health 200）。
  CI の omission の上限は Mastodon 384・Misskey 371 に上げた（アカウント依存のテストが 2 件増えた）。⚠ この日の CI は `apt install` の 10 分タイムアウトで計 5 回落ちた。落ちたジョブだけ流し直すと緑になる
- ✅ **2026-11-15 に PR #4916（#4734・HEIF を libheif の版で戻す）・#4917（ginseng-fediverse 9.0.0）・#4918（#4910・Akkoma の残りのハンドラとお知らせ）をマージした**（ユーザー承認・CI 緑・Codex 指摘なし）。
  HEIF は dev25（libheif 1.23.6）で HEIC が WebP になり、dev27・dev29（1.21.2）では閉じたまま。#4910 は Pleroma 系で外すハンドラが無く、お知らせ（`features/announcement`）を戻した
- ✅ develop へ直接: puma 8.1.0（bundler-audit の勧告 3 件・`e8e222c0`）
- ✅ **#4911（Akkoma のメディアカタログ）を PR #4919 でマージした**（2026-11-15・ユーザー承認・CI 緑）。Codex の P2（キーワードを投稿単位で当てていた）は添付 1 件ごとに直し、返信・👍 済み。dev29 は develop に戻した（health 200・`/api/media` 200）。
  CI の omission の上限は Mastodon 389・Misskey 376 に上げた（Akkoma の DB が要るテストが 2 本増えた）。経緯: PR を出した時点でdev29 で偽の大量データを入れて EXPLAIN を取り（ROLLBACK 済み）、Pleroma 系の全件 1982 tests / 0 failures / 0 errors。
  ⚠ dev29 に info の公開の投稿（添付 2 枚 × 3 件）を置いた（カタログのテストの材料）。⚠ 偽のデータの分だけ `objects` の連番が 31 万へ飛んでいる（害なし）
- 🟡 **#4880 の手順 2 を終えた**（2026-11-15）。precure.ml の `tags.json` の口は pooza/chubo2#314（はじめ pooza/mastodon#1006 で頼んだが、nginx の設定なので移した）。
  gomander の `local.yaml` を `tags.json`（`type: related`）へ切り替え、再起動した（ユーザー承認）。切り替え前後とも 10/10・空 0・3,968 語。dev25 も同じ切り替え。元の設定は両機の `config/local.yaml.bak-4880`。
  残りは手順 3（注意書き）・4（`MecabRemoteDictionary` を消す・注意書きの次の版）・5（`dic.json` を止める）
  - ✅ 手順 3 の wiki を 2026-11-17 に書いた（wiki `ba86fa5`・「公開されている辞書」「ハッシュタグ辞書」「タグ付けに関する設定項目」）。mecab 型は 5.48.0 で読めなくなる予定と案内した。
    ⚠ **リリースノート（5.47.0）にも同じ注意書きを入れる。**#4880 は閉じずに 5.48.0 へ移し、手順 4 を行う
- 📌 #4912（5.48.0）の範囲を 2026-11-17 に決めた（ユーザー判断・Issue にコメント済み）。**5.47.0 を出してから着手する。**
  付けたデコ 1 つだけを外す（ID を別に保存・丸ごとの上書きをやめる・PR #4914 の Codex の P2 も直る）、通知に番組名とデコ名、実況中かどうかと外れる時刻を返す API
- ⚠ dev25 / dev27 は次に develop を載せるとき `bundle install` が要る（puma 8.1.0）
- Akkoma の「2 件を切らさない」: 5.46.0 で #4861・#4884 を閉じたので、#4900（自分の投稿の一覧・`account_timeline`）と #4901（ストリーミング・段階 6）を起票して 5.47.0 に載せた
- ✅ **Misskey 2026.11.0 を harness で検証し、verified を昇格した**（2026-11-12）。develop `05383a94` で 1962 tests / **0 failures / 0 errors** / 168 omissions。
  ⚠ 本番の Misskey 系へ上げる前に **Node.js の版を確かめる**（22 は起動しない・24.22.3 / 26.13.1 以上）。インフラ側（chubo2）の話

- #4195 → #4196 → #4197（ユーザー向けハンドラートグル。依存の #4194 はクローズ済み）
  - ✅ 2026-11-06 に #4195（PR #4894）・#4196（PR #4895）を draft で出した。⚠ **develop は 5.46.0 のリリース PR の元なので、5.46.0 を出すまでマージしない**（ユーザー判断）。
    2 本は別々に develop から切った（`docs/api.md` の同じ箇所に足しているので、後の方で衝突を解く）
  - #4196 で `Handler#disable?` が `toggleable` を見ていなかったのを直した（ユーザー判断 A）。`invalid_command`・`remote_tag` は利用者の設定では止まらなくなる。既に止めている設定も無視される
  - #4197（設定画面）は **2 本のマージを待って着手する**（ユーザー判断）
- #4229（rails-erb-lint の更新が無いので外して `ostruct` を消す）。⚠ **`erb_lint` へは替えなかった**（2026-11-13・ユーザー判断）。
  erb_lint 0.9.0 は HTML 向けで、わざと壊した .erb（`<%= foo( %>`・end の無い if）を見逃した。
  `rake erb:lint` は標準の ERB（`Ginseng::Template` と同じ `trim_mode: '-'`）でコンパイルして構文エラーを見るだけにした（旧 lint と同じ判定・gem は足さない）。gli・ostruct・actionpack が lock から消えた
- #4880（`dic.json` を related 形式へ・5.46.0 から送った）。本番で引くのは gomander だけ。読む側の削除は注意書きを出した版の次にする
- #4734（HEIF を戻す）。FreeBSD は quarterly の pkg に `libheif` 1.23.6 が来ている（ports のビルドは要らない）。⚠ `pkg update` していないホストは古いカタログで 1.22.2_3 に見える。凍結（11/1〜11/4）の後に上げる。vulcan は Ubuntu の 1.21.2-3ubuntu0.6 で、版の条件を満たさない
- #4898（ginseng-\* 由来の上書きの見直し・size:M・2026-11-07 起票）。上流に入っている写し（`MisskeyService#oauth_server_metadata`）と、gem の決め打ちで写すしかなかった `Redis#initialize` を消し、Redis のロックの道具・JSON の `get` / `set`・Postgres の接続まわりを返すか決める。規約側のたたき台は pooza/ginseng-style#147
- #4896（ginseng-core 6.0.0 への追随・破壊的変更あり）。2026-11-08 に載せた（ユーザー判断）。ginseng-style v1.1.15・postgres v2.0.3 も一緒に上げる。#4898 と同じ面を触るので続けて進める
- #4899（ginseng-core 7.0.0 / ginseng-fediverse 8.0.0 への追随・破壊的変更あり）。2026-11-10 に載せた（ユーザー判断）。core 7.0.0 は 6.0.0 を含むので #4896 とまとめて上げる。
  ⚠ fediverse 8.0.0 は `Mulukhiya::Listener` に `headers: @sns.streaming_headers` を足さないと Misskey が黙って匿名で繋がる。上げたら認証の要るチャンネルのイベントが届くことを確かめる
- #4897（Apple Music の MV の URL `/music-video/` が短縮されない）。2026-11-08 に載せた（ユーザー判断。5.46.0 は Mastodon 5.0 対応の回なので混ぜない）
- on-hold のまま: #3877（本文が無く設計から）/ #4301（capsicum#344 が open）/ #4298・#3157（相手側待ち）/ #4893（Mastodon 5.0 の用語の ja 訳待ち・2026-11-06 に on-hold へ）/ #4832・#4873（報告待ち）/ #4846（総まとめ）

### リリース前レビュー（5 観点）の結果（2026-11-17）

対象は `v5.46.1..develop`（72 コミット・docs を除き 66 ファイル・+1542 / −228）。**赤 0・黄 6・緑 8**（重なりをまとめた数）。lint は全通過。モデルは 5 観点とも Opus。

- **掃除 PR で直す**（ユーザー判断・ステージング検証の前）:
  - 黄 Y1: 別々のハンドラを続けて切り替えると片方の設定が消える（`UserConfigStorage#update` が読む → まとめる → 書くの 3 段）。画面で、書き込み中はどのチェックも押せなくした
  - 黄 Y2: 切り替えのたびに同期の `SAVE`。定期の BGSAVE と重なると、書けているのに 500 になり、チェックが戻る。`BGSAVE SCHEDULE` にし、失敗しても要求は失敗させない
  - 黄 Y3: `GET /handler/list` に、このサーバーでは動かないハンドラ（Spotify 未設定・リアクションの無いサーバーなど）と通知（`alert`）のハンドラが並んでいた。利用者のトークンで作ったハンドラの `disable?` で外す（利用者が自分で止めたものは見せる）
  - 黄 Y4: Akkoma の自分の投稿の一覧が、上流の障害で 200 の空になっていた。飛ばすのは消された投稿（404・410）だけにした
  - 黄 Y5: HEIF を開けたか閉じたかが残らない。起動時に版・ローダ・答えを info で 1 回残す
  - 緑: `PleromaListener` のコメント（クエリで渡る → 実際は `Sec-WebSocket-Protocol`）・`PleromaService#streaming_protocols` のテスト・libheif は soname を先に引く・`docs/api.md` の `/media` と `/handler/list` に Akkoma と除外の説明・`visibleUserIds` を設定から引く・アルバムの中の曲の短縮で `uo=4` を落とす
- **Issue**: 黄 Y6（Akkoma のメディアカタログで項目ごとに Redis の接続を作り直す・同期取得・空のメタデータが 100 日）→ #4920（5.48.0・引き金は Akkoma の本番投入）
- **記録のみ**:
  - 緑: ハンドラの一覧が読めない（設定の破損）とき `POST /handler/config` は 404 として黙る。利用者の入力が長さの制限なしに例外のメッセージへ入る
  - 緑: ginseng-core 7 は、プロセスの身元を確かめられないと stop が止まり、古い版が動き続ける。リリース手順で health の version を確かめているので見逃さない

## リリース済み: 5.46.1（2026-11-14・ホットフィックス）

本番 4 台へデプロイ済み（07:33〜07:36・shallu → zugoga → gomander → vulcan・`main` の `2c50587c`・Ruby 4.0.9 据え置き）。[リリースノート](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.46.1)。全台 version 5.46.1・health 200・`config: OK`・monit 復帰・vulcan は 3 ユニットとも `NRestarts=0`。

[マイルストーン 5.46.1](https://github.com/pooza/mulukhiya-toot-proxy/milestone/649)。

- **#4912（PR #4913）**: 実況のデコを手で戻した（`/decoration/restore`）あとも、番組の終わりの予約 `decoration_initialize_<username>` が残っていた。
  `saved_state` はもう消えているので、2 回目の処理が `saved || []` で利用者のデコを全部消していた（2026-08-23・11-12 にダイスキーで起きた）。
  手で戻したときは予約も消す。保存が無いときは空で上書きせず、付けたデコだけを外す
- ⚠ **`UserConfigStorage#update` の `deep_compact` は空の配列も消す。**「付ける前にデコが無かった」と「もう戻した」は、どちらも `saved_state` が nil になって区別が付かない
- ⚠ 最初は「仕様の分かりにくさ」と見立てて、ログを見る前に方針を出した。**vulcan の journalctl で restore が 2 回走っていたのを見て不具合と分かった**
- 日曜 10:15 のダイスキーの実況の前（土曜の朝）に出した（ユーザー判断）
- 📌 #4912 は open のまま **5.48.0 へ移した**（size:M。5.47.0 は重みが上限＝ユーザー判断「枠の大きさを守った範囲で次に」）。残りは通知の文面・保存がある場合も付けた 1 つだけを外すか・capsicum での表示。マイルストーン 5.46.1 はクローズ
- develop へは PR #4914 で戻す（version 行は develop の 5.47.0 を採った）

## リリース済み: 5.46.0（2026-11-10）

本番 4 台へデプロイ済み（07:18〜07:24・shallu → zugoga → gomander → vulcan・`main` の `8f3994ad`・Ruby 4.0.9 据え置き）。[リリースノート](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.46.0)。全台 health 200・`config: OK`・monit 復帰・vulcan は 3 ユニットとも `NRestarts=0`。デプロイ後の Sentry の新着なし

[マイルストーン 5.46.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/645)。`config/application.yaml` は 5.46.0 へバンプ済み（2026-11-05）。

- 5.46.0 は ~~#4850 / #4851~~（11-10 に「Mastodon 5.0 対応」へ移した） / #4861 / #4864 / #4884 / #4874 / #4875 / #4876 （ginseng-\* の告知 3 件は 2026-10-30 に追加。緊急性なし＝ユーザー判断）
- ✅ **2026-11-05 に PR 6 本を出し、同日にマージした**（ユーザー承認・どれも CI 緑・Issue は open のまま＝クローズはラップ時の判断）:
  - #4886（#4876・ginseng-core v5.0.0・`TestCase.load` を core に任せる）。⚠ **写しは 50 ファイルを黙って読み飛ばしていた**（手元は DB が無く `disable?` の判定で落ちる）。`skip_case?` で理由を添えて omission にした
  - #4887（#4875・ginseng-fediverse v7.1.0）/ #4888（#4874・ginseng-piefed v0.6.1）
  - #4889（#4864・Akkoma のタイムゾーンの無い時刻。`founded_at` も同じ原因で一緒に直した）
  - #4890（#4861・Akkoma の添付。v4 の `attachment.sql.erb` は v4 でも死んでいたので戻さない）
  - #4891（#4884・Akkoma の `post_reaction`。`akkoma.capabilities.reaction` を立てた＝ Misskey 系から Akkoma の利用者へのリアクションも返信しなくなる）。dev29 はマージ後に develop（`4863f797`）へ戻した（health 200・`config: OK`）
    Codex の P2（リアクションした投稿を本人のサービスで読む）は `668ac53d` で直し、返信・👍 済み
  - 4 本（#4886 / #4889 / #4890 / #4891）が CI の omission の上限（#4503）を上げていたので、マージのたびに衝突を足し算で解いた。
    develop の上限は **mastodon 382 / misskey 369**。衝突を解いた状態でも、そのつど手元の全件と CI を通した
  - ⚠ **CI の misskey のジョブが `apt install` で止まることが 3 回あった**（10 分以上・`apt update` のミラー待ち）。ステップに時間の上限が無いので、
    取り消して回し直した。上限を付けるかは未判断
- ✅ develop へ直接: Rails 8.1.4.1 ほか bundler-audit の勧告 12 件（`9d70fa5d`）。同期の時点の Dependabot は 0 件だった（勧告のデータベースが先に更新された）
- ~~5.46.0 は Mastodon 5.0 RC 待ち~~（2026-11-05 ユーザー）→ **2026-11-10 に切り離した**（ユーザー判断 A）。Mastodon 5.0 が beta.1 から進まず、
  develop の 50 本と 5.47.0（#4894 / #4895 のマージ・#4896 / #4899）を止めるブロッカーになっていた。
  - #4850 / #4851 は新しいマイルストーン [Mastodon 5.0 対応](https://github.com/pooza/mulukhiya-toot-proxy/milestone/648) へ移した。RC / stable が出た時点の開発中の版で受ける。beta の段階の検証はいつ回してもよい
  - **5.46.0 はマージ済みの 6 件で出す**（harness-gate → リリース）
  - ⚠ Misskey の次の stable（2026.11.0・11-09 に beta.1）の harness 検証は **5.46.0 では待たない**。出たときの開発中の版（5.47.0）で検証する（メジャーでなくても検証する、は変わらない）
- ✅ **harness-gate（develop `10b9b8b2`、`bundle update` 後の `5e2f6b1a` でも走らせ直し・2026-11-10）**: 3 系統とも 0 failures / 0 errors（2 回とも同じ数）
  - `controller=mastodon url=http://localhost:3000`（v4.7.5）: 1922 tests・184 omissions
  - `controller=misskey url=http://localhost:3001`（2026.10.1）: 1922 tests・168 omissions
  - `controller=pleroma url=https://st.akkoma.b-shock.org`（Akkoma 3.20.1）: 1917 tests・214 omissions
  - omission が 5.45.0（159 / 146 / 189）から 25 / 22 / 25 増えたのは、ほぼ #4886 の「テストファイルを読まなかった（`skip_case?`: disabled）」の行（21 / 18 / 25 件）。
    写しが黙って読み飛ばしていたファイルが表に出ただけで、退行ではない
  - ⚠ **手元の Mastodon harness の `.env` が v5.0.0-beta.1 になっていた**（gitignore・#4850 の作業の名残）。最初の実走は beta.1 で走り、
    それも 0 failures / 0 errors（1922 tests・184 omissions）だった＝ #4850 の beta 段階の材料。ゲートは `update-version.sh` で v4.7.5 へ戻し、`reset.sh` で作り直してから走らせ直した
- ✅ **セキュリティ**: Dependabot 0 件・bundler-audit 脆弱性なし。`bundle update` は `5e2f6b1a`（sequel 5.110・sanitize 7.0.2・addressable・facets ほか。ginseng-\* は動かず）。lock が動いたので 3 系統を走らせ直した

- ✅ **ステージング 4 台**（dev24〜27・`a8492565`）: `config: OK`・health 200（外から noah 経由で全項目 OK）・version 5.46.0。
  WebUI は dev25 / dev27 の `/mulukhiya/`・`app/status`・`app/handler` を HTML で確認（200・タイトル正常）。⚠ ブラウザ（Claude in Chrome）はタブがグループから外れて使えず、目視はしていない

### リリース前レビュー（5 観点）の結果（2026-11-10）

対象は `v5.45.0..develop`（コードは 7 ファイル・+92 / −36）。**赤 0・黄 2・緑 5**。lint は全通過。モデルはセキュリティだけ Opus、ほかは Sonnet。

- **掃除 PR（手順 12）で直す**（ユーザー判断）:
  - 黄: 非公開の投稿へのリアクションに、返信が未収載で付く（`reply_reaction_handler.rb:15`）。元の投稿の本文は出ないが、非公開の投稿があることと acct が未収載で見える。
    Mastodon・Misskey は以前から同じで、5.46.0 で Akkoma にも広がった。元の投稿が非公開なら返信も同じ公開範囲に絞る（3 系とも）
  - 緑: `pleroma_service.rb:58` の絵文字をパスへエスケープせずに入れている（本人の権限の範囲。1 行）
  - 緑: `docs/api.md` に Pleroma のリアクションの口（PUT / DELETE）が無い
- **記録のみ**:
  - 黄: `NaiveTime.utc` は Time 以外を渡すと落ちる。列は timestamp で Sequel は Time を返すので起きない
  - 緑: リモートの投稿へのリアクションで nodeinfo を 2〜3 回キャッシュなしで引き、応答が遅れうる（Misskey も同じ）
  - 緑: ハンドラの失敗は `handler.errors` に回収されて Sentry に出ない（Misskey も同じ設計）
  - 緑: `skip_case?` は判定で例外が出たファイルを理由付きで飛ばす（CI の omission の上限で見張れている）
- ⚠ **#4880 は 2026-11-05 の実測で 5.47.0 へ送った**（[実測](https://github.com/pooza/mulukhiya-toot-proxy/issues/4880)）。形式を変えても同じ 2,407 語を載せるので誤爆は減らない。手順 1 の deploy は pooza/cure-api#389 待ち

## リリース済み: 5.45.0（2026-10-31）

本番 4 台へデプロイ済み（12:07〜12:13・shallu → zugoga → gomander → vulcan・`main` の `c02001d6`・Ruby 4.0.9 据え置き）。[リリースノート](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.45.0)。

- ⚠ デプロイ直後の `/nodeinfo/2.0` は、次の `nodeinfo_update`（5 分ごと）まで旧版を返す。公開面で版を見るなら 10 分待つか `/mulukhiya/api/about` を見る
- Issue 6 件とマイルストーンは 2026-10-31 に閉じた（ユーザー判断）。Akkoma の次は段階 4 の #4884（`docs/pleroma.md`「2 件を切らさない」）

[マイルストーン 5.45.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/644)。`config/application.yaml` は 5.45.0 へバンプ済み（2026-10-28）。

- ⚠ **#4850 / #4851（Mastodon 5.0）は 2026-10-30 に 5.46.0 へ送った**（ユーザー判断: リリースの見込みが分からないものをブロッカーにできない。5.46.0 の間に出なければまた送る）
- ✅ **2026-10-28 に PR 4 本をマージ（ユーザー承認・CI 両系緑）**: #4868（rack-test 2.3.0）/ #4863（#4847 Akkoma の webhook）/ #4862（#4848・**マージ前に v4.2.0 へ上げた** `46f3942a`・手元で rubocop 無指摘・`rake test` 1793 tests・0 failures / 0 errors）/ #4870（#4869）。Issue は open のまま（クローズはラップ時の判断）
- ✅ **2026-10-31 に PR 3 本をマージ（ユーザー承認・CI 緑）**: #4877（#4854）/ #4878（#4860）/ #4879（手順 12 の掃除）。Issue は open のまま（クローズはラップ時の判断）
- **#4857**: Pleroma 系をリリースゲートの必須にした。dev29（Akkoma 3.20.1）で develop `480834ee` が 1871 tests・0 failures / 0 errors・189 omissions。台帳に `pleroma` を追加
- **#4854 は 2026-10-28 の調査で size:L → S に縮めた**（ユーザー承認）。本番 2 台の 30 日分をなぞると、人名とふつうの言葉が同じ形の誤爆はほぼ無く、
  多いのは**短いカタカナの語が長いカタカナ語の中に当たる誤爆**（gomander 2,687 当たり中 250・zugoga 186 中 25。3 文字以下の語に集中）。
  方針は 3 文字以下・カタカナの語の前後にカタカナがあれば当てない（[調査結果のコメント](https://github.com/pooza/mulukhiya-toot-proxy/issues/4854#issuecomment-6455055573)）。
  「印＋手がかり」の設計は **#4873（on-hold）** へ切り出した。この版の「機能が前へ進む」枠は #4854 のまま

### リリース準備の結果（2026-10-31）

- **セキュリティ**: Dependabot 0 件・bundler-audit 脆弱性なし。`bundle update` は `ac9c86b3`（ginseng-\* は動かず・bundler 4.0.20 のまま）
- **3 系統の実走**（develop `ac9c86b3`）: すべて 0 failures / 0 errors
  - `controller=mastodon url=http://localhost:3000`（v4.7.4）: 1887 tests・159 omissions
  - `controller=misskey url=http://localhost:3001`（2026.10.1）: 1890 tests・146 omissions
  - `controller=pleroma url=https://st.akkoma.b-shock.org`（3.20.1）: 1877 tests・189 omissions
- **ステージング 4 台**（dev24〜27・`ac9c86b3`）: `config: OK`・health 200・version 5.45.0。WebUI は dev25 / dev27 を目視。dev24 の `/feed/media` の 503 は `media_catalog: false` の設定どおり
- **dev29**: develop へ切り替えた（古い feature ブランチのままだった）。存在しないタグは 404、タグのリンクは `/tag/…` を実機で確認

### リリース前レビュー（5 観点）の結果（2026-10-31）

対象は `v5.44.0..develop`。**赤 0・黄 5・緑 7**。size:S は掃除 PR で直した。

- **掃除 PR で直したもの**: Akkoma のタグの URL（`/tags/` は HTML に 406。dev29 で確認）／Akkoma で存在しないタグのフィードが 200／nodeinfo の取得失敗で空を書く／テストの追加（`media_ids` の文字列化・`NodeInfo#update`・`PATTERN_VERSION`）／コメントと文書（`docs/pleroma.md` の版と「表は無い」・`docs/api.md` の favorites・廃止語ほか）
- **記録のみ**:
  - 常に失敗する辞書のソースがあるサーバーでは、#4854 の新規則が最大 24 時間効かない。台帳の 🔴 死亡は 0 件（10-31）なので今の本番では起きない。コメントだけ足した
  - 辞書の口で断ると syslog が 3 行（従来は 2 行）。応答の本文を変えずに 1 本へまとめる利点が小さい
  - `AnnictEpisodeDictionary.key?` は本番から呼ばれなくなった（テストの読みやすさのために残す）
- **デプロイで見ること**: #4869 で `/service/*` の検査が初めて効く。4 台の `rake config:lint` は出力の `config: OK` まで確かめる（短い鍵・`peer_tube/hosts` の型）

## リリース済み: 5.44.0（2026-10-26）

**本番デプロイ: 4 台完了**（2026-10-26 12:07〜12:10、shallu → zugoga → gomander → vulcan の順・月曜の昼）。
全台 version 5.44.0 / health 200 / Ruby 4.0.9（YJIT 有効）/ `postgres.pool.waiting` 0 / `config: OK` / bundler 4.0.20（追加の `gem install` 不要）/ FreeBSD 3 台は monit 復帰 / vulcan は 3 ユニットとも `NRestarts=0`。
`main` の `8751623d` / [v5.44.0](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.44.0)（PR #4872）。
[マイルストーン 5.44.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/646)。

- ✅ **辞書の鍵の実物**: 配る側の gomander（鍵 1 本）・zugoga（2 本）とも、鍵ありで 200・鍵なし / 違う鍵で 403。取りに来る側の gomander・zugoga は再起動後の更新で `empty_sources: 0`・語数も前と同じ。syslog に `Bad response 403` なし
- ✅ wiki（Annictの設定項目・公開API）に他の運用者向けの注意書き → ✅ **Annict の運営者（榛葉さん）へリリースの報告（10-26 15:31 JST・ユーザーが送信）**。返事は無いが了解されている理解。残りは #4865 のクローズ

### 開発の記録

⚠⚠ **割り込みの版（2026-10-25 ユーザー判断）。**Annict の API 利用規約（**2026-11-25 施行**）への対応 #4865 と、あれば脆弱性・バグの修正だけを載せる。**施行日までに出す。**
もとの 5.44.0 の Issue は名前ごと 1 つ後ろへずらした（旧 5.44.0 → [5.45.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/644)、旧 5.45.0 → [5.46.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/645)）。
develop にすでに載っている bundler 4.0.20・ginseng-piefed v0.4.1・docs は、そのまま 5.44.0 で出る。

- open 1 件: #4865。**2026-10-26 に Annict の運営者から回答**（[要旨と改めた計画](https://github.com/pooza/mulukhiya-toot-proxy/issues/4865#issuecomment-6399902495)）。2（タグ照会）・4（番組表）は変えない。⚠ **施行日（11-25）を過ぎてもよいと言われたが、間に合わせる**（ユーザー）
  - **PR #4866**: エピソードブラウザの口に SNS の認証（capsicum v2.6.0 は 10-25 に出た＝マージしてよい）
  - **PR #4867**: エピソード辞書の口に鍵（`/service/annict/dictionary/keys` ＋ `?key=`）。✅ **本番 3 台の鍵は 10-26 に設置済み**（PR のコメント）。今の 5.43.0 は `?key=` を読み飛ばすので、辞書は途切れない
    ⚠ 10-26 の同期で Codex の P1（鍵がリクエストログに平文）・P2（16 文字の検査が効かない）を `7d19e82c` で直し、`@codex review` 待ち。**配る側の syslog に 10-26 から鍵が残っている**が、**作り直さない**（10-26 ユーザー判断: syslog は流れる。syslog を外から読める状況では、`local.yaml` から直接鍵を読める）
  - ✅ **2 本とも 10-26 にマージ**（#4867 は Codex の再レビューで指摘なし）。PR #4870 は develop へ rebase 済み（lint・テスト緑）
  - 残り: リリース → wiki（Annictの設定項目・公開API）に他の運用者向けの注意書き → **Annict の運営者へリリースの報告**（10-26 に方針を返信した際に約束した）。きゅあすきーの管理人への連絡はユーザーがする
- ⚠ **旧 5.44.0 の PR #4862（#4848 ginseng-core v4.1.0）・#4863（#4847 Akkoma の webhook）は 5.45.0 の分。**develop へマージすると割り込みの版に混ざるので、5.44.0 を出すまで待つ
- ✅ **リリース前レビュー（5 観点・`v5.43.0..develop`・2026-10-26）: 赤 1 / 黄 4 / 緑 1**（重複は 1 件に数えた）。行き先はユーザーが決めた
  - 🔴 **未ログインでエピソードブラウザを開くと 403 のダイアログ**（#4866 の認証に画面が追いついていなかった）→ **PR #4871 で本リリースに入れた**。docs/api.md の「Bearer 認証不要」の残り（黄）と、鍵を付けない未使用の `getEpisodeTags`（緑）も同じ PR
  - 黄・**手順 12 の掃除 PR へ**: 辞書の口で断った理由（鍵が無い・違う・16 文字未満で無視・ボットの Annict トークンが無い）がログで区別できない。姉妹サーバーが鍵を設定するときに原因が読めない
  - 黄・**記録のみ**: 配る側の nginx の access log の伏せ字（`combined_masked`）が `key=` を見ていないかもしれない（実機の conf は未確認）。syslog と同じ理由（そのログを読める人は `local.yaml` も読める）で直さない
  - 黄・**wiki の注意書きへ**: 鍵を切り替える順序。合わないと取りに来る側の辞書は last-good で最大 24 時間しのいだあと、エピソードの語が抜ける（本番 3 台は 10-26 に切り替え済み）
- ✅ **harness（develop `7cdb9668`・2026-10-26）**: `TestHarness: controller=mastodon url=http://localhost:3000` 1866 tests・0 failures・0 errors・158 omissions /
  `controller=misskey url=http://localhost:3001` 1869 tests・0 failures・0 errors・145 omissions。omission は 5.43.0 と同数
- ✅ **ステージング 4 台（`54fc149b`・2026-10-26）**: `config: OK`・3 サービスの restart rc=0・health 200（全項目 OK・Ruby 4.0.9・YJIT 有効）・about 5.44.0・`/app/home` と `/app/episode` 200。
  未認証の `/program/works` と鍵なしの辞書は 403（dev27 の辞書は Annict 無効で 404）。配られた HTML に PR #4871 の修正（リンクの `v-if`・ログイン時だけ `getWorks()`）が入っていることを確認。
  ⚠ トークン付きの `/program/works` も 403 になるのは、ステージングのお知らせボットに Annict のトークンが無いため（`/config` は 200 で、SNS のトークンは通っている）。
  ⚠ **dev25 の test bot のトークンが Mastodon 側で失効している**（公開 URL の `verify_credentials` が 401）。今回の差分とは無関係・未対処。
  ブラウザでの目視は Chrome の許可待ちで取れなかった
- ✅ **手順 3（セキュリティ）**: Dependabot アラート 0・bundler-audit 脆弱性なし。rack-test（PR #4868・開発用）と ginseng-core v4（PR #4862）は 5.45.0 で扱う
- ✅ **頭でやること（済み・`9861ba4b`）**: `BUNDLED WITH` を Ruby 4.0.9 の同梱版 4.0.20 へそろえ、ginseng-piefed を v0.4.1 へ（login の排他のみ）。`rake lint` / `rake test` 通過（1785 tests・0 failures / 0 errors）。
  ⚠ ステージング・本番は bundler 4.0.20 が Ruby 4.0.9 に同梱なので追加の `gem install` は要らない見込み
- 📌 **手順 12（掃除 PR）**: 5.43.0 のリリース前レビューの②は PR #4858 で消化済み＝持ち越しなし
- bundler の件は pooza/ginseng-style#131 に申し送った（2026-10-24。横展開の判断はあちら）

## リリース済み: 5.43.0（2026-10-24）

**本番デプロイ: 4 台完了**（2026-10-24 11:13〜11:22、shallu → zugoga → gomander → vulcan の順・土曜の昼前）。
全台 version 5.43.0 / health 200 / **Ruby 4.0.9**（YJIT 有効）/ `postgres.pool.waiting` 0 / `config: OK` / FreeBSD 3 台は monit 復帰 / vulcan は 3 ユニットとも `NRestarts=0`。
`main` の `c14f1a64` / [v5.43.0](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.43.0)（PR #4859）。
[マイルストーン 5.43.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/643)。

### 本番デプロイで見たこと

- 4 台とも 1 回で通った。事前は 4 台とも `main` の `41c0d4e0`（5.42.0）・作業ツリーに変更なし（vulcan の `vendor/` は未追跡で従来どおり）
- ⚠ **bundler 4.0.18**: FreeBSD 3 台は Ruby 4.0.9 側に入っていた（`gem list` で `default: 4.0.20, 4.0.18`）。vulcan だけ `gem install bundler -v 4.0.18` が走った
- ⚠ **vulcan の rbenv は `~/.bash_profile` でしか読まれない**（ログインシェルは zsh）。`$SHELL -lc` だと `rbenv: command not found` になるので `bash -lc` で回す（systemd の unit も `bash -lc`）
- vulcan の `/mulukhiya/api/media` 200（0.88 秒・`media_catalog: true` は local.yaml で以前から）
- デプロイ後の Sentry に新しいイシューなし

### 開発時の記録

[マイルストーン 5.43.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/643)。`config/application.yaml` は 5.43.0 へバンプ済み。

- open 4 件（`gh issue list --milestone 5.43.0`）。2026-10-18 に #4845 を足し、#4722 / #4375 / #4323 をクローズ（ユーザー判断）。次の [5.44.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/644) を作った（#4847 Pleroma の webhook・#4848 ginseng-core）。5.42.0 から #4375 / #4323（Misskey のメディアカタログ）を引き継いだ
- 📌 **Misskey のメディアカタログの残り**: ✅ **ダイスキー（vulcan）で有効にした（2026-10-16 06:29・ユーザー承認・#4375 にコメント）**。
  ワーカー 10.5 秒・`/api/media` 200（0.31 秒）・`/feed/media` 200（1.20 秒）・health 全 OK。バックアップは vulcan の `config/local.yaml.bak-4375`。
  ダイスキーの実況は不定期でごく稀なので、日曜の見直しは要らない（2026-10-16 ユーザー指摘）。
  → 24 時間観測（〜10-17 06:30）→ ✅ #4375 / #4323 をクローズ（10-18）→ **次は Misskey の既定値を `true` に戻す（#4838）**
  → **PR #4852（#4838）**: `/misskey/data/media_catalog` の既定を `true` に。lint・test とも 0 failures。**2026-10-23 時点で CI・Codex の結果待ち**。
  ⚠ リリースノートに戻し方と見るもの（`postgres.pool.waiting`）を書く・Wiki（メディアカタログ）はリリース時に反映
- ✅ **PR #4841**（PR #4840 の Codex P2）: pgbouncer の WARN の割合が範囲の外（0 以下・1 超）なら `pgbouncer_warn_config`。**2026-10-16 マージ（`3187aaa2`）**
- **PR #4849（#4845）**: `/mulukhiya/api/*` の書き込みの要求（GET / HEAD / OPTIONS 以外）では、`write` / `write:*` を持たないトークンを外す（403）。
  読み取りの POST 3 本（is_cat・nowplaying/resolve・resolve-url）は除外、Misskey の本人のトークンは通す。harness 両系 0 failures、実トークンで通る側・弾く側とも確認済み。
  **2026-10-18 時点で CI・Codex の結果待ち・マージ待ち**
- ✅ **2026-10-24 に 4 本マージ（ユーザー承認）**: PR #4849（#4845・`ad41ea57`）/ #4852（#4838・`90bba540`）/ #4855（#4853・`1141725e`）/ #4856（#4566・`626879f7`）。
  develop の CI 緑（`626879f7`）。Issue 4 件は open のまま（クローズはラップ時の判断）。
  Pleroma のゲートを必須にするのは**もう少し後**（ユーザー判断）→ 受け皿 **#4857**（5.44.0）
- **PR #4855（#4853）**: `.ruby-version` を 4.0.9 へ。mulukhiya が動く 9 台（本番 4 台・dev24〜27・dev29）すべてに 4.0.9（YJIT 有効）が入ったのを 2026-10-24 に確認してから出した。
  ローカルの 4.0.9 で lint・test とも 0 failures。⚠ **4.0.9 の同梱 bundler は 4.0.20 だけ＝デプロイ時は `bundle install` の前に `gem install bundler -v 4.0.18`**（4.0.7 のときと同じ罠）。
  lint の途中で出た crass 1.0.7 の advisory（GHSA-pq4g-8rxf-4g29）は 4.0.9 と無関係で、develop へ直接（`1c5a2f48`）
- ⚠ **本番のどの辞書ソースに `interval`（5.41.0・#4690）を入れるかは未決**（ユーザー「後で決める」・2026-10-12）。こちらから急かさない
- ✅ `bundle update` は 2026-10-16 に develop へ直接（`a141799d`・json 3.1.0 / webmock 3.34.0 / domain_name / net-imap 0.6.8・rubocop は ginseng-style の固定で据え置き）。lint・test とも 0 failures
- ✅ **PR #4842（#4677）**: **2026-10-18 マージ（`880f5756`）**。is_cat は取れなかった acct も 600 秒覚え、1 件の取得全体を 4 秒・再送なしで諦める。本体は `IsCatService` へ。
  ダイスキーの 504 は 09-08 が最後（相手が通知一覧から外れたと見られる）だが、美食丼は今も 1 日 1〜3 件の 499。
  Codex の P1（締切が要求ごとに数え直されて 2 倍に延びる）を `5a5af9d5` で直し、`@codex review` 済み
- ✅ **PR #4843（#4722）**: **2026-10-16 マージ（`1cd535ac`）**。メディア変換の締切切れはハンドラごとに 300 秒に 1 回だけ alert（残りは log）・動画は段を残す。
  `AlertThrottle` へ寄せてコントローラと共有。#4722 の 2・3 は 5.39.0 で済んでいた
- ✅ #4685（Idempotency-Key の再送で孤児メディア）は**上流に任せてクローズ**（2026-10-16 ユーザー判断）。Mastodon の Vacuum が未添付のメディアを 1 日で消す。`docs/api.md` に一文
- ✅ #4233 はクローズ（表の 5 件はすべて 5.19.0〜5.25.0 で完了していた・2026-10-16 ユーザー判断）。いま長いのは `POST /annict/review` / `record` で対象外
- **#4566（Akkoma）= この版の「前へ進む」枠**。✅ 2026-10-16 に dev29 へモロヘイヤを設置（pooza/chubo2 `3dd85d9`）し、
  **PR #4844**（controller `pleroma`・最初の段階）で health 200・アカウント解決・pre_toot パイプラインまで dev29 で通った。
  🔴 Akkoma の API のアカウント ID は uuid ではなく FlakeId の base62 → 照合を `api_id` に。残りはゲート（harness で dev29 に対して緑）
  ✅ **PR #4844 は 2026-10-18 マージ（`28d80436`）**。Codex の指摘はすべて返信・リアクション済み。
  ✅ **ゲート（手順 4）: PR #4856**（2026-10-24）。dev29 に向けて 1824 tests・0 failures / 0 errors（最初は 5 / 32）。Mastodon・Misskey の harness も 0 failures。
  dev29 に info ユーザーを作った（pooza/chubo2 `5337c6e`）。⚠ **リリースゲートの「省略不可」に 3 系統目を入れるかはユーザー判断待ち**。
  `~/.claude/settings.json` の `autoMode.allow` に dev29 のステージング操作全般を足した（ユーザー承認）
  先送りの受け皿: **#4845**（スコープを見ずにトークンからアカウントを解決している・全系統・5.43.0）/
  **#4846**（#4566 の非ゴール＝ハンドラ・listener・SQL 7 本・on-hold）。⚠ Pleroma では `post_reaction` を流していない（#4846 に記載）

### リリース準備の現在地（2026-10-24）

- ✅ 掃除 PR #4858 をマージ（`3f2ca5cd`）。CI の mastodon が 40 分かかったのは `apt install` の段（38 分・ミラー側）で、テストは 49 秒
- ✅ **harness（develop `3f2ca5cd`）**: `TestHarness: controller=mastodon url=http://localhost:3000` 1858 tests・0 failures・0 errors・158 omissions /
  `controller=misskey url=http://localhost:3001` 1861 tests・0 failures・0 errors・145 omissions /
  （参考・必須外）`controller=pleroma url=https://st.akkoma.b-shock.org` 1846 tests・0 failures・0 errors・201 omissions
- ✅ **ステージング 4 台（`3f2ca5cd`）**: health 200（全項目 OK）・about 5.43.0・Ruby 4.0.9・YJIT 有効・`/mulukhiya/app/home` 200。
  ⚠ 4 台とも `gem install bundler -v 4.0.18` が要った（4.0.9 同梱は 4.0.20 だけ）。dev27 は `/api/media` 200（0.65 秒）・`/feed/media` 200（1.25 秒）・`media_catalog: true`
- 同日に別セッションで Mastodon 本体も 4.0.9 へ上げている（ユーザー）。デプロイ後に 4 台の health を取り直して puma の脱落が無いことを確認

### リリース前レビュー（5 観点）の結果（2026-10-24）

対象は `v5.42.0..develop`（PR 8 本・66 ファイル）。**赤 0・黄 6・緑 6**。行き先はユーザーが承認（「提案どおり」）。

- **掃除 PR #4858**（size:S を全部）: Pleroma の `find_status` が nil を返さず 502 とアラートに化ける／`GET /config` が読み取り専用のトークンで保存トークンを上書き／
  is_cat の Redis の読み書きが再送を踏む／is_cat の締切で打ち切った acct が無言／音声の ffmpeg の段が残らない／文書 5 件（`docs/api.md` の「5.43.x まで」の誤りほか）
- **記録のみ**:
  - `write:*` を 1 つ持てば管理者向けの口（ハンドラ設定・ボットのトークン・puma 再起動）も通る。意図した粗さ。管理者が狭いスコープでサードパーティのアプリを認可したときだけ
  - Misskey の media_catalog 既定 true で、未認証の `/feed/media` と cursor つきの `/api/media` が生の SQL を撃つ。Mastodon と同じ構造。戻し方はリリースノートと `docs/media_catalog.md`
  - `POST /program/update` に認証が無い（`67080251` から・今回の差分の外）。番組表の更新ジョブを積むだけ
  - `SNSServiceMethods#account` / `#access_token` の `rescue nil` で、DB の一部障害が 403 の log 止めに化ける（既存・#4845 は悪化させていない）

## リリース済み: 5.42.0（2026-10-14）

**本番デプロイ: 4 台完了**（2026-10-14 07:53〜07:56、shallu → zugoga → gomander → vulcan の順・水曜の朝。
全台 version 5.42.0 / health 200 / Ruby 4.0.7（据え置き）/ `postgres.pool.waiting` 0 / FreeBSD 3 台は monit 復帰 / vulcan は 3 ユニットとも `NRestarts=0`）。
`main` の `41c0d4e0` / [v5.42.0](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.42.0)（PR #4840）。
[マイルストーン 5.42.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/642)（7 件・クローズ済み）。

### 本番デプロイで見たこと

- **4 台とも 1 回で通った**（1 台あたり約 45 秒）。`config:lint` は 4 台とも `config: OK`・起動後のエラー行 0。rc.d / systemd unit・Ruby・gem の変更なし
- 事前確認: 4 台とも `main` の `95855040`・作業ツリーに変更なし（vulcan の `vendor/` は未追跡で従来どおり）
- **pgbouncer の実物で WARN の判定を通した**（ステージングは pgbouncer を挟んでいないので、ここが初めて）: shallu 15 / 500・zugoga 9 / 500・gomander 15 / 500 で `postgres` は `OK`・`reason` なし
- **再起動の直後に `rake mulukhiya:media_catalog:update` を打った**（FreeBSD 3 台）。キャッシュの鍵は `media_catalog_v3`（shallu 4 本・zugoga 6 本・gomander 6 本）。
  外から `/mulukhiya/api/media?page=2` は 3 台とも 200（0.07〜0.10 秒）・`/feed/media` は 0.86〜1.10 秒
- vulcan は `/mulukhiya/api/media` が 503（メディアカタログは無効のまま＝ flip は別途）
- ⚠ **リリースノートの「アップグレードの前に」は 3 点**: pgbouncer の WARN と通知／キャッシュの鍵（更新タスク）／Misskey の `next_cursor` の形
- ⚠ **Wiki**: 公開API（health の WARN・`/media` の cursor）と PostgreSQL の設定項目（`clients_ratio`）を更新

### 開発時の記録


- ✅ **2026-10-14 に PR を 3 本マージした（ユーザー承認・CI 両系 SUCCESS・Codex の P2 は対処済み）**: #4835（`52a4e4fd`）/ #4836（`ebc31225`）/ #4837（`d5a07b24`）。**#4695 はクローズ**
  - **ステージング 4 台（dev24〜27）を develop（`d5a07b24`）へ揃えた**（`config: OK`・3 サービスの restart rc=0・health 200）
  - **develop（`d5a07b24`）で harness を実走（系ごとに別シェル）**:
    Mastodon 1798 tests / 3829 assertions / **0 failures / 0 errors** / 158 omissions（`TestHarness: controller=mastodon url=http://localhost:3000`）、
    Misskey 1797 tests / 3877 assertions / **0 failures / 0 errors** / 145 omissions（`TestHarness: controller=misskey url=http://localhost:3001`）。
    ⚠ リリースゲートとして読むなら、この後に develop へコードが入っていないこと
  - **Misskey のメディアカタログの段取り（2026-10-14 ユーザー判断）**: 5.42.0 を出荷 → **ダイスキー（vulcan）で有効にする**（#4375）→ 観測 →
    Misskey の既定値を `true` に戻す（**#4838・5.43.0**）。既定値は一旦据え置き。
    ⚠ vulcan の flip は 5.42.0 の出荷後（5.41.0 のままだと、cursor で辿ったときに添付が抜ける）
- ✅ **リリース前レビュー（5 観点・`v5.41.0..develop`・2026-10-14）: 赤 0 / 黄 6 / 緑 9**（重複は 1 件に数えた）。行き先はユーザーが決めた
  - **本リリースで直した（PR #4839・`b6b1003b`・Codex は指摘なし）**:
    割合の設定が壊れていても health を NG にしない（`pgbouncer_warn_config`。NG だと monit が再起動し続ける）／
    上限に達した後も WARN のまま（`pgbouncer_clients_exhausted`。観測が `no more connections allowed` で断られると OK に戻り、いちばん悪い瞬間に「WARN → OK」が飛ぶ形だった）／
    Annict のキーワードが 1 語でも落とさない／通知の WARN に理由を添える／Misskey の `catalog_cursor` の整理／コメント・`docs/api.md`・スキーマの並び
  - **記録のみ（ユーザー判断・Issue にしない）**:
    - WARN の判定が境目で揺れると、通知が 5 分ごとに届く。本番 3 台の平常は 500 のうち 10〜16（10-14 の公開 health）＝揺れるのは詰まりかけている間だけ
    - キーワードの変更と Annict の不調が重なると、凌ぐ用のキャッシュが空になる（変えた直後だけ）
    - `cursor_pagination?` が両系 `true` になり、分岐の意味が無い（Akkoma で 3 系目が要るかもしれないので残した）
    - 設定名 `warn/clients_ratio` は既存の `threshold` 系と不揃い（意味は通るのでそのまま）
  - **デプロイ手順に織り込む**: キャッシュの鍵が `media_catalog_v3` に変わるので、再起動の直後に `rake mulukhiya:media_catalog:update` を打つ
    （打たないと、最初の巡回まで最長 30 分、2・3 ページ目の要求ごとに SQL が走る）
- ✅ **リリースゲート（`b6b1003b`・2026-10-14・系ごとに別シェル）**:
  Mastodon 1802 tests / 3840 assertions / **0 failures / 0 errors** / 158 omissions（`TestHarness: controller=mastodon url=http://localhost:3000`）、
  Misskey 1801 tests / 3888 assertions / **0 failures / 0 errors** / 145 omissions（`TestHarness: controller=misskey url=http://localhost:3001`）。
  ステージング 4 台も `b6b1003b`（`config: OK`・3 サービスの restart rc=0・health 200・`/api/about` は 5.42.0・`/app/media` 200）。
  ⚠ この後に develop へコードが入ったら回し直す
  - **dev27 でメディアカタログを有効にした（ダイスキーの flip のリハーサル）**: `config/local.yaml` に `misskey.data.media_catalog: true`（バックアップは `config/local.yaml.bak-4375`）。
    再起動 → `rake mulukhiya:media_catalog:update` → `media_catalog_v3:page:1:*` が 2 本。`/api/media` 200（13 件）・`?cursor=asas0399u2.1` は同じノートの 2 枚目から・
    位置の無い cursor は次のノートから・不正な形 4 種は 422・`/feed/media` 200。**dev27 は有効のまま慣らす**
  - **リリース前の `bundle update` は入れていない**: Dependabot 0 件・bundler-audit 指摘なし。動くのは json 3.1.0 / net-imap / rubocop など（セキュリティ上の理由が無いので次の周回で）
- 3 本の中身:
  - **PR #4835**: Annict のエピソード辞書は、キーワード（`/service/annict/works`）を入れ替えた後の空でキャッシュを置き換える（PR #4834 にマージ後に届いた Codex P2）。
    ⚠ 見分けるのは設定のキーワードで、Annict が返した作品の ID ではない（不調のときは作品の検索も欠ける）
  - **PR #4836（#4695 の残り 1 件）**: pgbouncer の `clients_used / clients_max` が `/postgres/pgbouncer/warn/clients_ratio`（既定 0.8）以上で
    `postgres` を `WARN`（`reason: pgbouncer_clients_high`）。HTTP は 200 のまま・管理者へ「ヘルスステータス変更」が飛ぶ。
    ⚠ **ステージング 4 台は pgbouncer を挟んでいない**ので実物では未確認（出荷後に本番 3 台の health で見る）
  - **PR #4837（#4375 の手順 3）**: Misskey の cursor を `<note_id>.<fileIds の中の位置>` の 2 つ組に。`cursor_pagination?` は両系 `true`。キャッシュの鍵は `media_catalog_v3`。
    dev27 で添付 3 枚のノート 2 本を作って全 13 行と突き合わせた（修正前は cursor で 9〜11 行）。
    ⚠ **位置は `generate_subscripts` で取る**（`LATERAL unnest ... WITH ORDINALITY` は副問い合わせが平坦化され、note の主キーを逆順に舐める計画に変わる。
    vulcan で OFFSET 2500 が 583 ms・note 33 万行のうち 31 万行を捨てた）
  - **#4375 の残りは判断だけ**: ダイスキー（vulcan）は追加の index なしで 1 ページ目 69 ms / OFFSET 2500 で 153 ms（#4375 にコメント）。
    有効にするか（本番の設定変更）・Misskey の既定値を戻すかはユーザーが決める。#4323（メタ）は #4375 が閉じれば閉じられる
- ⚠ **本番のどの辞書ソースに `interval`（5.41.0・#4690）を入れるかは未決**（ユーザー「後で決める」・2026-10-12）。こちらから急かさない
- capsicum のメディアカタログのぼかしは pooza/capsicum#1284（依頼済み）
- zugoga にだけある index を揃えるかは pooza/chubo2#272（先送り・pooza のインフラだけの話）

## リリース済み: 5.41.0（2026-10-12）

**本番デプロイ: 4 台完了**（2026-10-12 17:17〜17:22、shallu → zugoga → gomander → vulcan の順。
全台 version 5.41.0 / health 200 / Ruby 4.0.7（据え置き）/ `postgres.pool.waiting` 0 / FreeBSD 3 台は monit 復帰 / vulcan は 3 ユニットとも `NRestarts=0`）。
`main` の `95855040` / [v5.41.0](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.41.0)（PR #4834）。
[マイルストーン 5.41.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/641)。

### 本番デプロイで見たこと

- **4 台とも 1 回で通った**（1 台あたり約 1 分）。`config:lint` は 4 台とも `config: OK`・起動後のエラー行 0。rc.d / systemd unit の変更なし
- 事前確認: 4 台とも作業ツリーに変更なし・設定の `disabled:` は 0 行
- **`/mulukhiya/api/media` の 1 ページ目**（Mastodon 3 台）: shallu 100 件中 閲覧注意 4 / zugoga 50 件中 10 / gomander 100 件中 3。CW つきで本文が返るものは 0 件。51 ページ目は 422
- ⚠ 本番 3 台は以前から明示の `media_catalog: true` なので、既定の変更そのものは効いていない。効くのは他の運用者の Mastodon
- ⚠ FreeBSD 3 台の `bundle install` に `Source locally installed gems is ignoring ... missing extensions`（zlib / json / etc / date）が出る。通知だけでインストールは通る
- ⚠ **本番の SSH は `pooza@<host>` で着地する**（`~/.ssh/config` の既定は mastodon）。手順は chubo2 `docs/infra-mastodon.md`「デプロイ手順」
- リリースの手順 3 で `bundle update`: ginseng-youtube 3.0.1 → 3.0.2（⚠ 9 月 26 日のリリースにピンが追従していなかった＝**毎同期のピンの突き合わせは全 gem を見る**）/ icalendar 2.13.0。
  harness（`612b2f8c`）は両系 0 failures / 0 errors
- Wiki: メディアカタログ・タグ付けに関する設定項目（`interval`・キャッシュが切れたときの振る舞い）・設定ファイル（`disabled`）・EmojiSpacingHandler を更新

### 手順 12（小粒の掃除）の持ち越し

- なし（リリース前レビューの「その場で直せる規模」は PR #4833 で本リリースに入れた）。記録のみにした 5 件は下の「リリース前レビュー（5 観点）の結果（2026-10-12）」

### 開発時の記録

### マージ済み（develop）

- ✅ **PR #4819（5.40.0 の手順 12・掃除 8 件）— 2026-10-12（`6010f8e6`）**。⚠ **この PR 単独では harness とステージングを回していない**
  （下の #4823 / #4826 の実走が、この変更を含む HEAD を通っている）
- ✅ **PR #4822（#4821）— 2026-10-12（`1bff88cb`）・ユーザー承認**: 自サーバーの名前が引けないだけなら、health の `streaming` を NG にしない
  （`{status: 'OK', unresolved: true, error: ...}`）。外すのは名前解決の失敗だけ。#4821 はクローズ
  - **きっかけ**: 2026-10-11 23:57〜10-12 01:16 JST に `.ml` の名前解決が落ち、gomander で monit がモロヘイヤを 4 回再起動した（10-12 の同期の記録）
  - ⚠⚠ **dev25（`st2.precure.ml`）にもう 1 つの壊れ方が残っていた**: 再起動された listener が再試行 20 回（約 16 分）で終了し、
    **以後 7 時間 503 のまま**。monit の `exec` は状態が変わったときに 1 回だけなので、503 が続く間は撃ち直さない。手で再起動して復帰
  - 修正後は、名前が引けない間は 200 → listener が終了したら NG → monit が 1 回再起動、の周回になる（止まったまま残らない）
  - dev25（FreeBSD）の実物の HTTP で、解決できない名前は OK（`unresolved`）・接続拒否は NG を確認。⚠ 自ドメインだけ引けない状態そのものは作っていない
  - ⚠ **テストに `omit` を足すと、CI の omission の上限（mastodon 327 / misskey 316）を超えて落ちる。**コントローラの判定を固定して両系で実行する形にした
- ✅ **PR #4823（#4820）— 2026-10-12（`f069b95a`）・ユーザー承認**: ginseng-core v2.4.2 / ginseng-fediverse v6.0.0。#4820 はクローズ
  - 署名付き URL のクエリ（`signature` / `sig` / `x-amz-signature` / `hm` / `jwt` など）がログでマスクされる。
    `/logger/mask_query_params` は gem の既定に**足す**形なので設定は変えなくてよい（`Mulukhiya::Logger` で実測）
  - fediverse 6.0.0 の破壊的変更は届かない（`upload_remote_resource` を上書きしていて、取得は `MediaFile.download`）
  - `TooLargeError` を受け直す 3 か所のコメントを直した（上流の文言が URL を持つのは core 2.4.0 まで）
  - **harness（`8a721b24`）**: Mastodon 1706 tests / 0 failures / 0 errors / 159 omissions（`controller=mastodon`）、
    Misskey 1709 tests / 0 failures / 0 errors / 145 omissions（`controller=misskey`）。
    ⚠ **2 回目。**1 回目は Mastodon 2 failures / Misskey 1 failure（どれも実物の辞書 `mstdn.delmulin.com` → GAS を引くテスト・
    Mastodon のログに `No route to host` 3 行）。新しい gem で同じ辞書を 6 回引いて全部 200 だったので、外部要因として同じ HEAD で回し直した
  - ステージング dev24 / dev26 / dev27 で health 200・エラー行 0
- ✅ **PR #4824 — 2026-10-12（`6116104f`）・ユーザー承認**: ginseng-style v1.1.14（rubocop 1.91.0 / rubocop-minitest 0.41.0）。新しい指摘は 0 件

- ✅ **PR #4825（#4700）— 2026-10-12（`34923a92`）・ユーザー承認**: 設定スキーマの穴 3 件。ハンドラのスキーマ 41 本の `disabled` を `disable` に揃え、
  `disabled` と書いたら検査で落とす（`default.yaml`・`not: {}`）／`dics[].fields`／`program.auto_update`。#4700 はクローズ
  - Codex P2 × 1 に対処: `scheduled_status_save` はスキーマのファイルが無く、検査が素通りだった → ファイルを足し、全ハンドラがスキーマを持つことをテストで見る
  - 本番 4 台・ステージング 4 台の設定に `disabled:` は 0 行
  - ⚠ **リリースノートに書く**: `disabled:` を書いていると警告が出る・`/config/validation/strict: true` なら起動が止まる
- ✅ **PR #4827（#4817）— 2026-10-12（`847f0186`）・ユーザー承認**: デーモンの身元確認を gem の `process_pattern` へ。自前の `alive_state_of` ほかを削除
  （`identity_tag` だけ残る）。#4817 はクローズ。dev27（systemd）・dev26（rc.d）で、pid ファイルへ無関係な `sleep` の番号を書いた状態から
  3 デーモンとも起動し、`sleep` は生きたまま。⚠ ログが変わる: info の `pid file points to another process` → warn の `process identity mismatch`
- ✅ **PR #4826 — 2026-10-12（`8d8e7e02`）・ユーザー承認**: `bundle update`（net-http 0.10.0 / redis-client 0.31.0 / mime-types-data / webmock 3.29.0）。
  harness（`d6bc419e`）は両系 0 failures / 0 errors
- ✅ **6 本をマージした後の develop（`8d8e7e02`）で harness を実走（2026-10-12 07:35〜07:50 JST・系ごとに別シェル）**:
  Mastodon 1719 tests / 3652 assertions / **0 failures / 0 errors** / 159 omissions（`TestHarness: controller=mastodon url=http://localhost:3000`）、
  Misskey 1722 tests / 3705 assertions / **0 failures / 0 errors** / 145 omissions（`TestHarness: controller=misskey url=http://localhost:3001`）。
  ＝ ginseng-core 2.4.2 ＋ net-http 0.10.0 の組み合わせも通っている。⚠ このあと develop にコードが入ったら、リリースゲートは回し直す
- ✅ **ステージング 4 台（dev24〜27）を develop（`8d8e7e02`）へ揃えた**（`config: OK`・3 サービスの restart rc=0・health 200）

### リリース前レビュー（5 観点）の結果（2026-10-12）

対象は `v5.40.0..develop`（`ca56bd56` 時点）。**赤 1 / 黄 10 / 緑 7**（観点をまたぐ重複は 1 件に数えた）。行き先はユーザーが指摘ごとに決めた。

**本リリースで直した（PR #4833・`a6c540a1`）**

- 🔴 **赤 1: 辞書ソースが 0 本のサーバーで、タグ検索 API が 500**（#4628 の回帰）。本体キャッシュが無いと `TaggingDictionary#cache` が nil になり、
  `TagSearchService#search` の `cache.each` が落ちる。ソースが無いと更新ワーカーも動かない（`disable?`）ので、本体を書く者がいない
  ＝**デプロイから最大 1 時間後（5.40.0 が書いた空の payload の TTL 切れ）に出始める**。`fill_cold_cache` が空の Hash を置く。
  ⚠ **「呼び出し元が何も書かなくなる」変更は、書き手が居ない設定（ソース 0 本）を必ず見る**
- **media_catalog の見直し（既定が有効になる #4789 に伴う・Mastodon / Misskey とも）** — 行き先はユーザー判断:
  - **未収載（Misskey はホーム公開）を載せない**（公開だけ）。本番 3 台の直近 1 年では一覧の 2〜5%
  - **閲覧注意・CW は印を付けて載せる**: `items[].sensitive`（CW つきも true）/ `status.spoiler_text` / CW つきは `status.body: null`。
    RSS（`/feed/media`）はぼかせないので載せない（`safe: true`）。WebUI は押すまで表示しない。**capsicum への依頼は pooza/capsicum#1284**
  - **ページの上限** `/webui/media/catalog/max_page`（既定 50・超えると 422・上限のページは `has_next: false`・cursor で辿る限り掛からない）
  - 知らないパラメータを `catalog` へ渡さない（未認証の `skip_cache` / `limit` / `rule`）・`cursor` の形と範囲を検証
  - キャッシュの鍵を `media_catalog_v2` に（古い形の応答が最大 24 時間返るのを避ける）・鍵に `max_page` を含める
- その場で直した黄・緑: `'cold'` のジョブの空振りにログ 1 行／依頼を出せなかった回は本体を読み直さない（`cache discarded` が 2 行ずつ出る）／
  last-good の鍵から `interval` を外し、印の鍵にだけ入れる／使い回した回も last-good の寿命を置き直す／コメントと実装の食い違い 3 件／`docs/api.md` の例

**記録のみ（ユーザー判断・Issue にしない）** — どれも障害時だけの話

- `/feed/media` はキャッシュを通らず、要求ごとに SQL が走る（大きいサーバーで同時要求が重なったときだけ）。リリースノートの注意書きに含める
- 名前解決の失敗（`unresolved`）はどの通知にも乗らない。`StartupNotificationWorker#extract_status` は `:status` しか見ない
- 名前解決の障害が長引くと、約 16〜20 分周期の再起動ループが残る（listener の再接続が `/websocket/retry/max_count: 20` で `exit 1` → health NG → monit）
- 辞書が cold のまま続いても Sentry に出ない（`tagging dictionary cold` は `logger.error` だけ。Sidekiq が生きたまま詰まったとき）
- Annict が「200 で空」を返し続けても、古さのアラート（6 時間）が鳴らない（`keep_cache` は warn だけ）

**リリース時にやること（レビュー由来）**

- リリースノート: 設定の `disabled:` はエラー文に直し方が出ない（`matched the disallowed schema`）ので、「`disable` に書き直す・strict なら起動しない」を明記。Wiki の `EmojiSpacingHandler.md` の「共通の `disabled`」も直す
- リリースノート: メディアカタログは公開だけ・印が付く・ページの上限・未収載は載らなくなる
- Wiki「メディアカタログ」は旧既定（5.23.0 から無効）のまま

**Codex（PR #4833）**: P2 を 6 件。⚠⚠ **`@codex review` を 6 回投げた＝回しすぎ。**ginseng-style の codex-review スキルでは **P2 は直して返信するだけ・再レビューは P1 だけ**。
直すたびに新しいコードへ P2 が 1 件ずつ付き、後ろへ行くほど条件が狭くなった（4・5 回目は「`max_page` を変えた直後の 24 時間」）。
⚠ 途中で CI を 1 回落とした（cursor のテストが Mastodon 前提・Misskey の ID は英数字）。**テストを足したら CI 相当の設定で両系を回してから push する**

**ステージングでの確認**: dev25 / dev27 に info アカウントから検証用の投稿を 4 件ずつ（公開・未収載・閲覧注意・CW）。未収載は載らず、印が付き、CW の本文は返らず、
RSS から外れる。WebUI のぼかしは `https://st2.precure.ml/mulukhiya/app/media` をブラウザで押して確認。
⚠ dev25 の WebUI はサムネイルが 5 件とも表示されなかった（今回の変更の前からかは未確認）

### 2026-10-12 にマージしたもの（4 回目）

- **PR #4831（#4789・`ca56bd56`）**: Mastodon の `media_catalog` の既定を `true` に戻す（Misskey は `false` のまま）。変更は既定値 1 行＋文書＋既定値のテスト。
  CI 両系 SUCCESS・Codex は P2 を 1 件（文書に partial index の適用手順が残っていた）直して指摘なし（HEAD `be65376c`）。
  harness（`1d8fec04`）両系 0 failures / 0 errors（Mastodon 1763 tests・omission 159 → 158 / Misskey 1762 tests）
  - **#4353 は 2026-10-12 にクローズ**（ユーザー判断）。本番 3 台を読み取りだけで確認: index があるのは zugoga だけ（`idx_scan` 累計 1541 万回＝使われている）、
    無い shallu（48 アカウント）/ gomander（384）も `/feed/media` は 1 秒未満。**「あれば役に立つ・なくても成立する・作成の案内は不要」**。
    揃えるかは pooza のインフラだけの話で、**決定は先送り＝受け皿は pooza/chubo2#272**
  - **dev25 で確認**: 明示の `media_catalog: false` があると 503 のまま（＝戻し方が効く）→ 行を外すと `features.media_catalog: true`・`/feed/media` 200（0.05〜0.9 秒）・`pool.waiting` 0。
    ⚠ dev25 は明示の行を外したまま（既定で慣らす。バックアップは `config/local.yaml.bak-4789`）
  - ⚠ dev24 も `config/local.yaml` に明示の `false` がある（＝ 5.41.0 でも無効のまま）。dev26 は明示の `true`
  - 入れなかったもの: 深いページの上限（Issue の「できれば」）・Wiki（リリース時）
  - ⚠ shallu の `/feed/media` は 1 回だけ 6.4 秒だった（続く 3 回は 0.25〜0.31 秒）。原因は未特定＝キャッシュが空のときの型と同じ見え方

### 2026-10-12 にマージしたもの（3 回目）

- **PR #4830（#4628 の残り 2 件・振る舞いは 2026-10-12 にユーザーと決めた・`55fe80b5`）**: 本体キャッシュが無いとき、**投稿の経路（`TaggingDictionary.new`）は上流へ取りにいかない**。
  更新ワーカーへ依頼を 10 分に 1 回だけ出し（印 `tagging_dictionary/refresh_request`・`'cold' => true`）、ソースごとの last-good からメモリの中で組み立てる。
  last-good も無ければ空の辞書で投稿を通す。依頼は、走る時点で本体が埋まっていれば何もしない（Sidekiq 復帰時にまとめて上流を叩かない）。
  据え置いた回は本体の寿命を延ばす（作ってから `source_ttl`＝24 時間まで・延ばす先も残り時間で切る＝ Codex P2）。更新ワーカーは `new(lazy: true)`（二重取得をやめた）。
  - harness（`388ffa64`）両系 0 failures / 0 errors（Mastodon 1756 / Misskey 1759 tests）・CI 両系 SUCCESS・Codex は P2 を 1 件直して指摘なし（HEAD `a478d21d`）
  - **dev25 で実測**: Sidekiq を止めて本体キャッシュを消す → `new` は 3965 語（温かいときと同数）を約 90 ms で返し（温かいとき約 50 ms）、ジョブは 1 本だけ積まれた。
    Sidekiq を戻すと 20 秒ほどで本体が埋まった。syslog に `tagging dictionary cold` が 1 行（`restored_sources: 10`）
  - ⚠ development / test は `Worker.perform_async` が同期なので、依頼を出したその場で本体が埋まる（テストの見え方は以前と同じ）

### 2026-10-12 にマージしたもの（2 回目）

- **PR #4828（#4690・機能が前へ進む枠・`dec45a09`）**: 辞書ソースごとの取得間隔 `dics[].interval`（秒）。間隔の内側は上流を引かず、直前の成功分（last-good）を使う。
  既定は今までどおり毎回。印の寿命は `interval` − 600 秒（ワーカーの周期ぶん）・失敗した回は印を置かない・世代ログに `reused_sources`。
  - **前提の実測（#4690 にコメント）**: GAS は `ETag` も `Last-Modified` も返さず `no-store` ＝ **条件付き GET は使えない**
  - **dev25 で実物の GAS を通した**（`5d1c0b38`）: `singer.json` / `series.json` に `interval: 3600` → 2 回目の更新から `reused_sources: 2`・語数 3965 のまま。
    ⚠ dev25 は設定に `interval: 3600` を 2 か所入れたまま（機能は develop に入ったので、そのまま慣らす。バックアップは `config/local.yaml.bak-4690`）
  - **Codex P2 × 3 に対処**（再レビューは指摘なし・CI 両系 SUCCESS・HEAD は `965569ac`）: ① 手動の更新（`POST /tagging/dic/update`・rake）は
    `force` を渡して間隔を無視する ② 実際に取りにいって失敗した回は「新しい」印を消す（残すと定時の更新が取り直さない）
    ③ `force` は文字列・シンボルどちらのキーでも受ける（development / test は `Worker.perform_async` がシンボルにして同期で呼ぶ）。
    dev25 で、定時と同じ呼び方は `reused_sources: 2`・`rake mulukhiya:tagging:dic:update` は `reused_sources: 0` を確認
  - ⚠ **手動更新が間隔を無視するので、ニチアサの直前に辞書を直したら「更新」を押せば届く**
  - 📌 **本番のどのソースにどの間隔を入れるかは未決**（設定の話・ユーザーと決める）。⚠ ニチアサの直前に直す運用があるソースには長い間隔を付けない

- **PR #4829（#4678・`4b6d1031`）**: 同時アクセス下でトークンが取り違えられないことの回帰テスト（`test/unit/controller/concurrent_token_isolation.rb`・4 本）。実コントローラを継いだプローブを、Rack 直呼びと**テスト内の Puma**（keep-alive 8 本・500 リクエスト）で叩き、上流（WebMock）へ出たトークンを応答ごとに突き合わせる。防御策（`verify_token_integrity!`）の発火が 0 回だったことも別に見る。わざと状態を共有させたプローブで「防御策が発火する」「防御策を外すと突き合わせが検出する」も確かめる。CI 両系 SUCCESS・Codex は P2 を 1 件（`/puma/threads` が 1 だと壊したプローブが直列になる）直して指摘なし。
  - 🔴 **事故の版（rack 3.2.3 + sinatra 4.2.0）へ下げても緑だった**（puma 8.0.2 / Ruby 4.0.7・3 回）。＝このテストは事故を再現しない。`Gemfile` の注記を「上げた版でこのテストを回す・緑は安全の証明ではない・ステージングの通し確認は省かない」に改めた。
  - ⚠ 罠: 本物のサービスは `default_token` を DB から引くので、DB の無い環境では `before` が黙って落ちて `sns` が nil になる（500 の本文は `Internal Server Error` だけ）。プローブは `default_token` だけ外した子を `sns_class` で返す。

### ステージングの現在地（2026-10-12 17:30 JST）

dev24 / dev25 / dev26 / dev27 とも develop（`a6c540a1`）・health 200。`media_catalog` は dev25（既定）・dev26（明示の `true`）が有効、
dev24（明示の `false`）・dev27（Misskey）が無効。dev25 は設定に `interval: 3600` を 2 か所入れたまま。
⚠ dev27 は `misskey@dev27.b-shock.local`（Linux・systemd）。`mastodon@dev27` では入れない。

**develop（`a6c540a1`）で harness 両系 0 failures / 0 errors**（Mastodon 1788 tests / 158 omissions、Misskey 1787 tests / 145 omissions）。
⚠ リリースゲートとして読むなら、この後に develop へコードが入っていないこと。

### 残り

- **open は 0 件**（2026-10-12）。リリース前レビュー（5 観点）も済み、**5.41.0 は 2026-10-12 にリリース済み**。⚠ リリース時にやること: Wiki（メディアカタログ・`interval` の運用注意・`EmojiSpacingHandler.md` の `disabled`）、リリースノート冒頭の注意点（#4789 の 5 項目＋メディアカタログの範囲と印＋`disabled:`）、本番のどのソースに `interval` を入れるかの決定
- **2026-10-12 にクローズ（ユーザー判断・not planned）**: #4465（照合の索引化・削れるのは 1 ms 前後で、実測が前提を否定）/ #4756（辞書のプロセス内キャッシュ・約 9 ms に対して、共有した辞書が壊れるとタグ付けが黙って狂う）。
  ⚠ どちらも「辞書の語数が桁で増えたら起こし直す」。**次の大玉として選択肢に出さない**
- ⚠ **Issue は develop へのマージでは自動で閉じない**（`Closes` が効くのは既定ブランチ main だけ）。マージしたら手で閉じる
- ⚠ **作業ツリーを harness が使っている間は、別の worktree で作業する**（ブランチを切り替えると実走中の HEAD が変わる）。
  worktree には `config/local.yaml` が無いので、harness を回すブランチは主ツリーに置く
  （worktree の `rake test` は `'/crypt/password' not found` で errors 2 が出る・変更と無関係）
- ⚠ **辞書のキャッシュを消すテストは、harness の実走中に回さない**（同じ Redis を使う）
- ⚠ ステージングへブランチを渡すスクリプトで `$B:refs/...` と書くと、zsh が `:r` を修飾子として食う。`${B}:refs/...` と書く

## リリース済み: 5.40.0（2026-10-11）

**本番デプロイ: 4 台完了**（2026-10-11 09:31〜09:35、shallu → zugoga → gomander → vulcan の順。
全台 version 5.40.0 / health 200 / Ruby 4.0.7（据え置き）/ FreeBSD 3 台は monit 復帰 / vulcan は 3 ユニットとも `NRestarts=0`）。
`main` の `236193bc` / [v5.40.0](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.40.0)（PR #4798）。
[マイルストーン 5.40.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/639)。

### 本番デプロイで見たこと

- ✅ **4 台とも 1 回で通った**（1 台あたり約 1 分）。rc.d / systemd unit の変更なし・Ruby 据え置きなので、bundler の入れ直しも要らなかった
- ✅ `config:lint` は 4 台とも `config: OK`。ginseng-core 2.4.0 / fediverse 5.0.0 / piefed 0.4.0 を 4 台で確認
- ✅ 起動後のエラー行は FreeBSD 3 台とも 0。zugoga の `Bad response 403`（GAS への HEAD）1 行は 09:31:28 の旧プロセス（pid 17858）のもので、
  新しいプロセス（09:33:37〜）では出ていない（#4793）
- ✅ 外から `https://mstdn.b-shock.org/mulukhiya/app/token` を引くと `mulukhiya_oauth_browser` が `secure; httponly; samesite`・`path=/mulukhiya` で付く（#4726）
- ⚠ **日曜の 09:20 に着手した**（ニチアサ 08:30〜09:00 の窓が明けてから・ユーザー「かぶらないように待機」）
- ⚠ **リリース直前の `bundle update` は 4 本が動いたが入れなかった**（net-http 0.10.0 が公開 3 日目・実行時の全 HTTP 経路）。
  セキュリティ上の理由が無い更新を、ゲートのやり直し 40 分だけで本番に載せない。5.41.0 の周回で上げる
- ⚠ **デプロイのスクリプトで `set -- $pair` を使い、zsh が単語分割しないために接続前に止まった**（本番には何も実行されていない）。ホストごとに変数で渡す
- ✅ `gh pr merge` / `gh release create` は、確認ありで通った（5.39.0 で `.claude/settings.local.json` の ask に足した 2 つ）
- ✅ **#4801 / #4793 をクローズし、マイルストーン 5.40.0 を閉じた**（22 件）。#4793 は本番で数えた: `Bad response 403`（HEAD）のエラー行が
  デプロイ前 90 分で gomander 9 / shallu 18 / zugoga 9 → デプロイ後 17 分で 3 台とも 0（GAS への HEAD 自体は撃っている）
- ✅ **リリース後の更新 4 項目**: この文書（5.37.x をアーカイブへ）／wiki 7 ページ（`c8ef788`）／chubo2 `infra-history.md`（`bf4fdb0`）／メモリ
- ⚠ **リリースノートに「メディアカタログの既定値は `false` のまま」を後から足した**（ユーザーの指摘）。5.39.0 のノートで
  「`true` にするのは次の版の予定」と予告していたのに、5.41.0 へ送った（#4789）ことを書いていなかった。
  **前の版のノートで予告したことは、見送ったときも次のノートに書く**
  （節は「メディアカタログについて」。ユーザーの指示で「まだ `true` にしていない」「Mastodon は `true` にすればおおむね問題なく動くはず」の 2 点を書いた）
- 📌 **掃除 PR #4819 のマージは次回**（ユーザー「掃除 PR は次にしましょう」）

### 開発時の記録


- ✅ **2026-10-10 に 4 本をマージ（ユーザー承認）**: PR #4804（#4784・`793f786e`）/ #4805（#4793・`53611ac5`）/ #4806（#4748・`b2829286`）/ #4807（#4742）。
  **#4784 / #4748 / #4742 はクローズ。⚠ #4793 は open のまま**（本番の行数を出荷後に gomander で数えて閉じる。
  dev26 では error 行が消え、info 行と GET だけになったのを確認済み）。
  - ⚠⚠ **積んだ PR の base を `--delete-branch` で消すと、上の PR は付け替わらずに閉じられる。**#4804 のマージで #4805 / #4806 が
    `CLOSED` になり、`gh pr reopen` も通らなかった。**base のブランチを同じ SHA で push し直す → reopen → `gh api -X PATCH pulls/N -f base=develop` → ブランチを消す**で戻した。
    次からは、積んだ PR の base を先に develop へ付け替えてからマージする
  - ✅ **同日に PR #4808（#4790・`e396d4d6`）/ PR #4809（piefed v0.3.0・`ea3bbb77`）もマージ**。#4790 はクローズ
  - ✅ **同日に PR #4810（#4600・`032b3813`）/ PR #4811（#4794・`2a97e3a5`）もマージ**。#4600 / #4794 はクローズ
  - **PR #4804（#4784）**: ginseng-core v2.2.0。`DaemonIdentityMethods` の `run_stop` の上書きを外した（上流の `stop` が身元を見る）。
    8 台とも `tmp` / `tmp/cache` は実ディレクトリ、hook は zugoga / gomander の `discordapp.com`（リダイレクトなし）。
    dev26 / dev27 で 3 サービスの restart / stop / start・`tmp/cache/*.yaml` が 0600・無関係な `sleep` の番号を書いた
    pid ファイルへの `stop`（TERM を送らず pid ファイルだけ消す）を確認
  - **PR #4805（#4793）**: サイズ確認の HEAD に `quiet_statuses: [403, 405]`（`HTTP::HEAD_UNSUPPORTED_STATUSES`）。
    読み辞書・番組表・メディア取得の 3 か所。⚠ base は #4804 のブランチ。本番の行数は出荷後に gomander で数える
  - **PR #4806（#4748）**: ginseng-fediverse v4.0.0（コード変更なし）。⚠ base は #4804 のブランチ。
    実測: `あ#タグ` / `本文。#タグ` / `(#tag)` を抽出しなくなり、`＃全角タグ` を抽出する。
    ⚠ **本文に既にあるタグを足し直すことは無い**（付与側の重複判定 `create_pattern` は手前の境界を見ない部分一致のまま）。
    `escape_toot` の `@` 側は v2.0.5 と同じ（PR #4770 で保留した Codex P2 は挙動が変わらないので据え置き）、
    `#` 側は `曲)#precure` を区切るようになった。
    **harness（`8b2b2d92`）**: Misskey 1650 tests / 0 failures / 0 errors / 145 omissions（`controller=misskey`）、
    Mastodon 1647 tests / 0 failures / 0 errors / 159 omissions（`controller=mastodon`）。
    ✅ dev26 / dev27 はマージ後に develop（`b2829286`）へ戻した
  - **PR #4807（#4742）**: `Redis#acquire_token` / `#release_token`。`ConnectionError` なら待たずに 1 回だけ撃ち直す
    （タイムアウトは撃ち直さない・撃ち直しで NX に負けたら値が自分の token かを見る）。3 つのロックの Lua も 1 か所へ。
    harness の Redis を `docker restart` して、修正前は fail-open・修正後は取得できることを確認。
    ⚠ `reconnect_attempts: 1` は採らなかった（接続設定は gem が作り、冪等でないコマンドにも効く）。
    Codex P2 × 1 に対処: 接続できなかったとき（`CannotConnectError`・接続時のタイムアウトもこれで上がる）は撃ち直さない
  - **PR #4808（#4790）**: `RemoteHost` の判定の本体を `Ginseng::PublicHost` へ委譲（Issue の道 1）。自前の予約レンジの表は削除。
    残したのは DNS タイムアウトの設定・warn ログ・`validator` の差し替え口・`unpinned_validator`・`validate!`
  - **PR #4809**: ginseng-piefed v0.3.0（PieFed 宛がリダイレクトを追わない）。⚠ 実物の PieFed への送信は未確認
  - **PR #4810（#4600）**: `Controller#before` の `reject_invalid_encoding!`。リクエストログの前に検査して 400。
    ⚠ **Issue の前提と違った**: JSON のパーサ（Yajl）は不正な UTF-8 を弾く。500 にはならず、**本文が丸ごと捨てられて
    「内容が空」の要求として奥へ進んでいた**（こちらも 400 に寄せた）。500 / 401 に化けるのはフォームの場合。
    Codex P2 × 2: JSON はメディアタイプでも判定する／文字列はタグを信用せず UTF-8 として検査する。
    ⚠ 後者は実測すると修正前でも落とせていた（Sinatra が `params` を UTF-8 へ `force_encoding` してから `before` に渡す）。備えとして残した
  - **PR #4811（#4794）**: `Mulukhiya::CommandLine#exec` を上書き。締切でプロセスグループへ TERM → 2 秒 → KILL。
    **FreeBSD（dev26）でも再現**（`sleep 5` に 1 秒の締切で 5.0 秒後）。実物の ffmpeg に 2 秒の締切: 修正前は 300 秒待っても戻らず、修正後は 2.25 秒。
    ⚠⚠ **先頭のプロセスの終了を「止まった」と読まない**（シェル経由だと先頭はシェルで TERM で先に死に、TERM を無視する本体が残る。テストで踏んだ）。
    Codex P1 × 2・P2 × 1: 後始末を `ensure` に（外側の `Thread#kill` でも子を残さない）／出力の読み切りまで締切に含める／`timeout: 0` は締切なしのまま。
    上流へは **pooza/ginseng-core#684**（報告）と **pooza/ginseng-core#685**（たたき台）。⚠ **着地した版へ上げたら、こちらの上書きは外す**
  - **#4734**: ①② は 5.37.1 で実装済みだった（`verify_upload_type!`）。件数は vulcan で 24 日 0 件・FreeBSD 3 台は直近 3 日 0 件
    （syslog の保持が 3 日）。✅ **題を「HEIF の取り込みを戻す」に書き換えて on-hold にし、5.40.0 から外した**（ユーザー判断・周知はしない）
  - ✅ **同日に PR #4812（#4726・`a1985181`）/ PR #4814（#4699・`d139a3f8`）/ PR #4815（#4612・`831d863b`）もマージ**。3 件ともクローズ
  - ✅ **5.40.0 の実装は出し切った。**open は出荷で閉じる #4801 / #4793 だけ。**#4789 は 5.41.0 へ送った**（前提の #4353 が fork への依頼で揃わない・ユーザー判断）
  - ✅ **ステージング 4 台（dev24〜27）を develop（`831d863b`）へ揃えた**（`config: OK`・3 サービスの restart rc=0・health 200）
  - 📌 **次回の入口: リリース手順**（`/release-review` → `/release`）。✅ **#4812 のブラウザでのログインの目視は 2026-10-11 に済んだ**
    （ユーザーが dev26 `https://st3.mstdn.delmulin.com/mulukhiya/app/token` で認証し、`token_complete` に着いた）。
    ⚠ **Mastodon は、同じアカウントが同じアプリを承認済みだと認可画面を出さずに callback へ戻す**（`force_login=true` を付けたときだけ出す）。
    画面が出なくても Mastodon へ行って戻る経路は同じなので、合否は `token_complete` に着くかで見る。
    別のブラウザへ持ち込む確認は、PR #4812 の API 直叩き（Cookie なし・別の Cookie が 403）で足りるので省いた。⚠ リリースゲートの harness は `831d863b` で回し直す
    （#4806 / #4814 で回したのは途中の HEAD）。
    → **2026-10-11: #4816 で develop が進んだので、ゲートの harness は `db6d3bc1` 以降で回す**（`b6ef6a5e` の実走は PR のブランチ）
    → ✅ **2026-10-11 05:28〜05:41 JST にゲートの harness を `23dfded2` で実走（系ごとに別シェル）**:
    Mastodon 1695 tests / 3452 assertions / **0 failures / 0 errors** / 159 omissions（`TestHarness: controller=mastodon url=http://localhost:3000`）、
    Misskey 1698 tests / 3505 assertions / **0 failures / 0 errors** / 145 omissions（`TestHarness: controller=misskey url=http://localhost:3001`）。
    ⚠ このあと develop にコードの変更が入ったら回し直す（docs だけのコミットは対象外）
    → ✅ **PR #4818（レビューの指摘 1・2）を 2026-10-11 にマージ（ユーザー承認・`0a8ebb57`）し、ゲートを回し直した（06:36〜06:48 JST・`0a8ebb57`）**:
    Mastodon 1698 tests / 3465 assertions / **0 failures / 0 errors** / 159 omissions（`TestHarness: controller=mastodon url=http://localhost:3000`）、
    Misskey 1701 tests / 3518 assertions / **0 failures / 0 errors** / 145 omissions（`TestHarness: controller=misskey url=http://localhost:3001`）。
    ✅ **ステージング 4 台（dev24〜27）も `0a8ebb57`**（`config: OK`・3 サービスの restart rc=0・health 200・壊れた Cookie つきの `/mulukhiya/app/token` が 200）。
    CI はマージコミットで success。**リリース前レビューは済み＝次は `/release`**
  - **PR #4812（#4726）**: OAuth の state を発行したブラウザに縛る。`/mulukhiya/app/:page` が Cookie `mulukhiya_oauth_browser`
    （HttpOnly・SameSite=Lax・https では Secure・path `/mulukhiya`）を置き、SHA-256 を state に添えて callback で突き合わせる。
    目印の無い state は通さない。**dev26 の修正前で攻撃の形が通ることを確認**（Cookie なしの callback がトークン交換まで進む）、
    修正後は Cookie なし・別の Cookie が 403、同じ Cookie は交換へ進む。
    ⚠ **実際のブラウザでのログインは目視していない**（5.40.0 のステージング確認で行う）。
    ⚠ デプロイの瞬間にログイン画面を開いていた人は認証し直し（state の寿命 10 分）
  - **PR #4814（#4699）**: json 2.21.2 → 3.0.2。`JSON.parse` / `generate` の実体は Yajl なので、既定値の変更は経路に届かない（重複キーは後勝ちのまま）。
    **harness（`b5ebb1ee`）**: Misskey 1682 tests / 0 failures / 0 errors / 145 omissions（`controller=misskey`）、
    Mastodon 1679 tests / 0 failures / 0 errors / 159 omissions（`controller=mastodon`）。
    ステージング 4 台で health 200・エラー行なし
  - **PR #4815（#4612）**: GET に `max_bytes:` を渡して受信中に打ち切る（メディア・読み辞書・番組表）。
    ⚠⚠ **「gem 側の対応待ち」のまま載っていたが、待ち先の pooza/ginseng-core#526 は 2026-08-20 に着地済みだった**
    （[[feedback_milestone-items-may-be-already-done]] の「待ち」版。**待ち先の Issue の状態を着手前に見る**）
    Codex P1 × 1 に対処（`d7d3d177`）: 読み辞書・番組表でも `TooLargeError` を上へ渡さず、URL は `url:` フィールドで残す。
    上流のメッセージから URL を外すたたき台は **pooza/ginseng-core#686**
  - PR #4814 の Codex P1（dev26 が未確認のまま「4 台」と書いていた）は、dev26 にも載せて確かめて解消（コード変更なし）
  - ⚠⚠ **2026-10-10 10:00 JST ごろ、Codex がコードレビューの利用上限に達した。**PR #4815 の再レビュー（`d7d3d177`）は走っていない。
    上限が戻るまで `@codex review` は空振りする。**リリース前の 5 観点レビューがその代わりになる**
  - 残り: #4789（#4353 待ち）。**出荷で閉じる**: #4801 / #4793
  - ✅ **PR #4816（#4813）を 2026-10-11 にマージ（ユーザー承認・`db6d3bc1`）**: ginseng-core v2.4.0 / fediverse v5.0.0 / piefed v0.4.0。**#4813 は 5.40.0 に載せた**（ユーザー「3 本、更新してください」）。
    - `Mulukhiya::CommandLine#exec` の上書き（#4811）を外した（core 2.4.0 が締切で子を止める）。テスト `command_line_deadline` は回帰として残した
    - `StatusHostValidationMethods`（`TootURI` / `NoteURI` に混ぜる）: `host_validator` は `RemoteHost.validator`。
      **自サーバーの URL だけ外す**（設定の `/<controller>/url` と scheme・ホスト・ポートの 3 つとも同じとき）。
      ⚠⚠ **外さない形（`6bb827e8`）は harness の Misskey 系で `NoteURITest#test_to_md` が `Rejected host 'localhost'` で落ちた**
      ＝ harness は「自サーバーが内部アドレスに解決される構成」そのもの。**取得先ホストの検証を足す変更は、開発機の緑では分からない**
    - ⚠ ファイル名に `uri` を入れると Zeitwerk が `Uri` と読む（`status_uri_host_methods.rb` → `StatusUriHostMethods` を探して `NameError`）
    - **dev26（FreeBSD 15.1・`/bin/sh`）で core 2.4.0 の番人が動くことを実測**（pooza/ginseng-core#688 の依頼）: `sleep 30` に 1 秒の締切で 1.0 秒・`still running` なし・残りなし。
      TERM を無視する子は 3.0 秒、実物の ffmpeg（軽い変換）は 2 秒の締切で 2.2 秒・`received signal 15`。⚠ 重い変換（1080p・veryslow）は猶予を使い切って 4.0 秒
    - **harness（`b6ef6a5e`）**: Mastodon 1695 tests / 0 failures / 0 errors / 159 omissions（`controller=mastodon`）、
      Misskey 1698 tests / 0 failures / 0 errors / 145 omissions（`controller=misskey`）。
      ⚠ Misskey の 1 回目は `DictionaryTagHandlerTest#test_handle_pre_toot` が 1 failure（実物の GAS 辞書が空・#4659 の間欠）。同じ HEAD の回し直しで 0 / 0
    - ✅ **ステージング 4 台（dev24〜27）を develop（`db6d3bc1`）へ揃えた**（`config: OK`・3 サービスの restart rc=0・health 200）。
      Codex は 2 つ目のコミット（`b6ef6a5e`）まで指摘なし。✅ **#4813 はクローズ**。`DaemonIdentityMethods` を gem の `process_pattern` へ移す件は **#4817（5.41.0）** へ送った（ユーザー判断）
    - ⚠ **入れていない**: `DaemonIdentityMethods` を gem の `process_pattern` へ移す件（#4813 の 3）。`exec` の最中の一瞬に本物を他人と答える窓は自前の実装に残る
    - ⚠ リリースノートに書く: 例外の文言が `execution expired (Ns)` に変わる／締切のたびに error が 1 行出る／自サーバー以外の内部アドレス宛の投稿 URL は `Rejected host` になる
    - pooza/ginseng-core#688 へ FreeBSD の実測を返した（食い違いなし）
- ✅ **#4792 は PR #4802 でマージ（2026-10-06・`17a7cc22`）・クローズ。**`DaemonIdentityMethods` を 3 デーモンへ混ぜた:
  ① `alive_state_of` を上書きし、`ps` で見たコマンドが自分のものでなければ `:dead`（pid ファイルを取り直す）
  ② `run_stop` を上書きし、他人のプロセスへは TERM を送らず古い pid ファイルだけ消す。
  - **pid ファイルが残る理由が分かった**: puma / sidekiq は `start` が `exec` するので、TERM の trap が置き換わった時点で消える。
    systemd は TERM を直接送る（`ExecStop=/bin/kill -TERM $MAINPID`）ので毎回残り、rc.d は `bin/*_daemon.rb stop` を通すので消える。
    ＝ **FreeBSD 3 台で起きなかったのは構造上の違い**（ただし kill -9・電源断では同じく残る）
  - ⚠⚠ **① だけの段階で、dev26 の Mastodon の web を止めた**（`PumaDaemon.pid` に Mastodon の puma の番号を入れて
    `service mulukhiya-puma restart` → 上流の `run_stop` が身元を見ずに TERM）。すぐ起動し直した。② はこれを受けて足した。
    FreeBSD の本番 3 台は Mastodon とモロヘイヤが同じユーザーなので、同じことが起きうる
  - ⚠ **検証で `dev26` の pid ファイルへ他人の番号を入れるときは、止まって困らないプロセスを選ぶ**
  - 身元が分からない（`ps` が失敗・空）ときは「生きている」扱いのまま（誤ると sidekiq が二重起動する）
  - Codex P2 × 4: 起動スクリプトの一致を `<script> start|restart` の呼び出しに絞る／タグは proctitle の決まった位置で見る／
    `exec` 直後の姿は設定ファイルのフルパスで見る。⚠ **同じユーザーが同じホストで複数のチェックアウトを動かす構成は見分けられない**
    （注意書きに留めた・2 件）。⚠ CI の作業ツリーは親ディレクトリも同名なので、パスにディレクトリ名を探す形はテストが落ちる
  - dev27（systemd）で修正前の再現（`active (running)` のまま `NRestarts` が増える）→ 修正後の復帰、dev26（rc.d）で同じ確認。
    ✅ dev26 / dev27 はマージ後に develop（`d89c8ee4`）へ戻した。
    ⚠ dev26 / dev27 は `ecf74cfa` のままだったので、切り替えに `bundle install` が要った（fediverse v2.0.5 / web v3.0.4）
  - gem 側へ報告: **pooza/ginseng-core#673**（stop が身元を見ない／既定の `alive_state_of` は生死だけ／`exec` で pid ファイルが残る）と、
    1 点目のたたき台 **pooza/ginseng-core#674**。⚠ **着地した版へ上げたら、こちらの `run_stop` の上書きは外す**
- 🆕 **#4801**（Annict のタイムアウトで `/tagging/dic/annict/episodes` が 502・アラートが 1 日 150 件前後）— 2026-10-06 起票。
  **#4792 の次に着手**。案: 成功した結果をキャッシュして失敗時は前回の結果を返し、アラートは「古い結果も返せなくなったとき」だけ
- ~~最初に #4792~~（再起動後に puma が「already running」で上がらない）。⚠ **運用に直結する修正は優先順位を上げる。**
  2026-10-04 の朝、ダイスキー（vulcan）の再起動で実際に約 6 分止まった。`alive_state_of` を上書きして、
  pid ファイルの PID が自分のデーモンかを確かめる。⚠ 正常停止でも pid ファイルが残る理由は未解明（調査込み）。
  ⚠ FreeBSD 3 台は同じ朝の再起動で起きなかったが、**構造上か偶然かは切り分けていない**（対象から外す根拠にしない）
- **#4794**（ffmpeg / ffprobe の締切が子プロセスの終了まで発火しない）— 5.39.0 のリリース前レビューの黄。
  ⚠ 実測は開発機（Linux）だけ。着手時に FreeBSD の実機で再現を取る
- **#4793**（GAS への HEAD が 403 で落ちるたびにエラー行・1 台 1 日 144 行）— ~~pooza/ginseng-core#672 の着地待ち~~
  ✅ **core v2.2.0 で着地（2026-10-07）**。`quiet_statuses: [403, 405]` を渡す。⚠ core 2.x が要るので **#4784 の後**
- **#4789**（Mastodon の media_catalog の既定を `true` に戻す）— #4352 はニチアサ明けの見直しまで済んだ。残る前提は #4353
- ginseng-\* のメジャー: **#4784**（core ~~v2.0.0~~ → ~~v2.1.0~~ → **v2.2.0**・10-10 の同期）/ **#4748**（fediverse ~~v3.1.0~~ → **v4.0.0**・core 2.x が必須）。
  **#4790**（`RemoteHost` の予約レンジの漏れ）は #4784 の後で扱う（2026-10-05 ユーザー判断）
- ✅ **2026-10-06 にマージ（ユーザー承認）**: **PR #4799（#4743）** `f6e491d5` / **PR #4800（#4737・v4 向け）** `73c5c528`。#4743 / #4737 はクローズ。
  **v4 の CI はマージコミットで success**（2026-02 以来）。⚠⚠ **v4 のワークフローにはテストのステップがもともと無い**
  （最後は `rake lint`）＝緑は依存解決・監査・lint まで。⚠ 引数なしの `bundle update` は json 3.0.2 などを掴んで
  mime-types 2.99.3 の `SyntaxError` で止まるので、CI から `rake bundle:update` を外してある
- ✅ **PR #4803（#4801）をマージ（2026-10-06・`d89c8ee4`）。⚠ #4801 は open のまま**（本番に出てから件数で確かめて閉じる）: `AnnictEpisodeDictionary` / `AnnictDictionaryStorage`。直近の成功結果を Redis に持ち（7 日）、
  10 分より新しければ Annict を引かず、失敗したらそれを 200 で返す。アラートは返している結果が 6 時間より古くなったときだけ。
  上流の失敗（`GatewayError`）以外は凌げていても鳴らす。CI 両系 SUCCESS・Codex 指摘なし（👍）。
  ⚠ **実物の Annict を通した確認はしていない**（ステージングのお知らせボットに Annict のトークンが無く 403）。
  本番に出てから Sentry `-2X` の件数と辞書台帳の `annict/episodes` の失敗数で確かめる
- ✅ **5.39.0 の手順 12（掃除）は PR #4795 でマージ済み**（2026-10-04・`bd5031c9`・7 件）。Codex P2 × 1 に対処: 409 の案内で、
  編集時はサブタイトルと Annict エピソード ID も書き換えるよう促す。⚠ **サーバー側で古い情報を自動で消す案は採らない**
  （ユーザー「余計なことをしない今の動作がいい」）。harness とステージングは 5.40.0 の周回で見る

### リリース前レビュー（5 観点）の結果（2026-10-11）

対象は `v5.39.0..develop`（`23dfded2` 時点・アプリとテストで 49 ファイル）。**赤 0 / 黄 7 / 緑 8**（観点をまたぐ重複は 1 件に数えた）。
lint 3 本は通過、ginseng-\* との interface の食い違いは無し。行き先はユーザーが一覧で決めた（「提案のとおり」）。

**本リリースで直す（PR #4818）** — どちらも 5.40.0 の入口の検査が持ち込んだ退行

- **1（黄・赤寄り）**: UTF-8 でないファイル名のメディアアップロードが 400（#4600 の検査が、アップロードのパートの `filename` と `head` まで見ていた）。
  `tempfile` を持つ Hash には潜らないようにした。dev26 / dev27 で修正前 400 → 修正後は認証つきの実アップロードが 4 通りの文字コードとも 200
- **2（黄）**: 壊れた UTF-8 の Cookie 1 本で `/mulukhiya/app/:page` が 500 ＋アラート（#4726 の `oauth_browser_nonce` が正規表現で `ArgumentError`）。
  壊れた値は捨てて作り直す。dev26 / dev27 で修正前 500 → 修正後 200
- ⚠ **Codex P1 × 1 は再現せず**（「検査を外してもリクエストログの JSON 化で落ちる」）。`JSON.generate` の実体は Yajl で、バイト列をそのまま通す。
  ⚠⚠ **未認証の要求で確かめると、通っても落ちても 401 で区別が付かない**（`before` の rescue がトークンを外すため）。認証つきで通して確かめた

**掃除 PR（手順 12）へ**

- **3（黄）**: Annict が空の結果や「200 ＋ errors」を返すと、空の辞書が直近の良いキャッシュを上書きする（`annict_episode_dictionary.rb` の `fetch`）。
  `works` 側は同じ応答で `NoMethodError` になり、凌げていても毎回アラート。応答の形が合わなければ `GatewayError` に寄せる。⚠ Annict がこの形を返す頻度は未確認
- **4（黄）**: Annict が 6 時間を超えて落ちると、アラートが取得のたび（10 分おき・抑止は 300 秒）に鳴る。鳴らした印を持つ
- **5（黄）**: 拒否されるホストの URL を PieFed へクリップすると 4 回試行・Sentry 4 件・利用者には何も返らない（`piefed_clipping_worker.rb`・`retry: 3`）。
  ⚠ **`status_host_validation_methods.rb` のコメント「拒否の warn ログが付く」は誤り**（PR #4816）。warn が出るのは名前解決が例外で落ちたときだけ
- **6（黄）**: 不正な UTF-8 の 400 が `docs/api.md` の「エラーレスポンス」に無い
- **9（緑）**: OAuth の 3 種類の失敗（state の失効・Cookie の不一致・`code_verifier` 無し）が同じ文言「Invalid OAuth state」
- **10（緑）**: `/daemon/restart/timeout/seconds` が `config/schema/base.yaml` に未宣言
- **11（緑）**: 死んだコードと古いコメント — `RemoteHost.internal_address?`（呼び出し 0）／`NowplayingResolver#artwork_pixel` の届かない `rescue`／
  `.github/dependabot.yml:45` と `test/unit/lib/dependabot_config.rb:5` の json「据え置き中」／`command_line_deadline.rb` の `upstream` 比較と `test_without_timeout_uses_upstream`／
  `daemon_identity_methods.rb` 冒頭の「rc.d と同じ物差し」／`invalid_encoding.rb:6`（JSON 経路を逆に書いている）／`redis_token_lock.rb:8`／`remote_host.rb`（テスト）`:7-8`／
  `spotify_oauth_failure.rb:55`／`media_file_download_methods.rb:26-28` と `:61`／`sns_service_methods.rb:93` の「Web UI」／
  `annict_episode_dictionary.rb`（テスト）の `setup` が設定を戻さない／この文書の「5.32.x 以前のリリースノートは」の案内

**記録のみ**

- **7（緑）**: 外部の Mastodon の投稿 URL の取得がリダイレクトを追わなくなった（fediverse 3.x 以降、トークンが空でも `Authorization: Bearer ` が付き、`RedirectGuard` が追従を止める）。
  `http://` で書かれた投稿 URL のクリップ・引用が `Bad response 301`。https の正規 URL は影響なし。本筋は gem 側。**リリースノートに注意書き**
- **8（緑）**: 形の合う Cookie をそのまま目印に採るので、Cookie を植えられる相手（兄弟サブドメインを握る・平文 HTTP に割り込む）にはログイン CSRF が残る。
  `__Host-` 接頭辞で塞げる。本番 4 台では現実的な経路なし
- **12（緑）**: ログが出ない経路 3 つ（デーモンの身元が分からないとき／`never_silent?` の経路に発生源が載らない／ロックの撃ち直しが無言）
- **13（緑）**: ハンドラの締切を 6 秒未満にすると、内側の締切の後始末（締切 ＋ 最大 3 秒）が外側の余白を超える。既定の 90 秒では起きない
- **14（緑）**: Annict 辞書の取り直しに排他が無い。⚠ `fresh: 600` は取得の周期（10 分）と同じ値なので、Annict への要求を減らす効果は期待しない

**そのほか**

- ⚠ **#4722 は 3 件のうち 2 件（音声変換と ffprobe の締切・出力ファイル名の衝突）が実装済みに見える**という報告あり。未確認。着手前に実体を見る
- wiki に書く項目（レビューが挙げた 10 個）: Annict 辞書のキャッシュ 3 キー／`/tagging/dic/annict/episodes` が障害時も 200／不正な UTF-8 は全ルートで 400／
  ログインに Cookie `mulukhiya_oauth_browser` が必須／アップグレード手順（Ruby 版・ginseng の版）／デーモンの pid ファイルと「1 ユーザー 1 チェックアウト」／
  クリップ・引用の URL は公開ホストだけ（自サーバーは scheme・ホスト・ポート一致で外す）／ffmpeg・再起動の締切が子を実際に止める／
  `max_bytes` 3 つが受信中にも効く／番組表「話数 ＋」の 409 の文言

## リリース済み: 5.39.0（2026-10-04）

**本番デプロイ: 4 台完了**（2026-10-04 10:07〜10:16、shallu → zugoga → gomander → vulcan の順。
全台 version 5.39.0 / health 200 / `yjit_enabled: true` / **Ruby 4.0.7**（4.0.6 から変更）/ FreeBSD 3 台は monit 復帰）。
`main` の `ae98f890` / [v5.39.0](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.39.0)（PR #4788）。
マイルストーン 5.39.0 は閉じた（#4792 は 5.40.0 へ移した）。

### 本番デプロイで見たこと

- ✅ **#4792（puma が上がらない）は 4 台とも出ていない。**vulcan は 3 ユニットとも `NRestarts=0`。
  ⚠ サービスの再起動（PID が大きく変わらない）では踏みにくい。**OS の再起動のあとが本番**
- ⚠ **Ruby 4.0.7 には bundler 4.0.18 が入っていなかった**（4 台とも）。`bundle install` の前に
  `gem list bundler -i -v 4.0.18 || gem install bundler -v 4.0.18` を挟んだ。⚠ **Ruby の版を上げる回は毎回要る**
  （FreeBSD では bundler の自己インストール → 再 exec が落ちる既知の罠）
- ⚠ **gomander の `/feed/media` は再起動直後 12.4 秒**（キャッシュが空で DB を直に引く・09-30 に測った「冷えた初回」と同じ形）。
  数分後は 0.9 秒。退行と読まない
- ⚠ shallu に `Bad response 502`（`https://mstdn.delmulin.com/mulukhiya/api/program`）が 6 行。
  **zugoga の puma を再起動している数秒に、shallu の番組表の取得が当たった**だけ
- ⚠ デプロイ前、gomander の monit が `mulukhiya` を `Connection failed` と出していた。10:03:20 の 1 回だけ health が 5 秒かかった
  （同じ瞬間に Annict への接続もタイムアウト＝外向き通信の一時的な詰まり）。次の周期で OK に戻った
- ⚠ **Claude Code の自動モードは `gh pr merge` と `gh release create` を止める。**手動モードで続行した。
  `.claude/settings.local.json` の ask に 2 つを足した（ユーザー「確認ありで実行できるようにしたい」）

### リリース前レビュー（5 観点）の結果（2026-10-04）

- 🔴 **赤 1: フィードの enclosure のホスト検証に URL 全体を渡していた**（#4749 の回帰・セキュリティ観点が検出）→ `0dddc2f6`。
  `RSS20FeedRenderer#fetch_image` は **String** の URL を `MediaMetadataStorage#push` へ渡すが、`RemoteHost.validate!` は
  `host` を持たない値をホスト名として扱う。URL 全体を DNS に引いて**公開ホストまで必ず拒否**し、空を 100 日キャッシュしていた。
  ⚠⚠ **既存のテストは `Ginseng::URI` を渡して「内部アドレスを拒否する」ことだけを見ていた**＝「String × 公開ホストが通る」正テストが無かった。
  ⚠ **ステージングはカスタムフィードを持たないので踏まない**（#4728 と同じ形）。dev24 の実機で、公開 URL は取れ内部アドレスは `{}` になることを確認した
- 🟡 **本リリースで直した 1 件**: 上流の 429 で解除まで 60 秒以内のとき puma スレッドを持ったまま最大 60 秒眠る
  （ginseng-core v1.25.1 から）→ `/http/retry/max_seconds: 5`（`ecf74cfa`）
- 🟡 **Issue 1 件**: ffmpeg / ffprobe の締切が効かない → **#4794**（5.40.0）
- 📌 **掃除 PR（手順 12）→ PR #4795**: ① 「話数 ＋」の 409 が、待っても解けない場合（特番・期またぎ・作品 ID 誤り）にも
  「時間を置いて」と案内する ② 最上位 `error do` の非 Ginseng 分岐で、ログと Sentry から path が消えた
  （`error.alert(origin: ...)` を渡す）③ `docs/api.md` の `episode/increment` に、返らなくなった `not_found` の説明が 1 文残る
  ④ `NowplayingResolver#artwork_pixel` が生の `config['/handler/...']` を読む（`ItunesImageHandler.handler_config(:pixel)` へ）
  ⑤ `MediaFileDownloadMethods#valid_content_length?` の既定引数 `options = {}`（検証なしで撃てる死んだ口）
  ⑥ `public_error_message` のコメントに「当てているのは OAuth の 2 経路だけ」と足す
  ⑦ `SentryExtra` が URI オブジェクトなど String 以外の値を伏せない（今の呼び出し元は該当なし）
- **記録のみ**: `SentryExtra` は `status` / `code` / `title` / `value` のキーを診断値でも伏せる（syslog 側は出る）。
  今の呼び出し元は該当キーを渡していない
- Codex は PR #4788 に指摘なし（👍）
- **harness（`ecf74cfa`）**: Mastodon 1618 tests / 0 failures / 0 errors / 159 omissions（`controller=mastodon`）、
  Misskey 1621 tests / 0 failures / 0 errors / 145 omissions（`controller=misskey`）
- **bundle update**: facets 3.2.2 → **4.0.0**（メジャー・09-27 公開。ginseng-core が `Time.elapse` だけを使う）/ pg 1.7.0 / sentry-ruby 7.1.0 / sequel 5.109.0

### 5.39.0 の中身

version は `0a40287b` で 5.39.0 へ上げた。

- **最初に #4771**（番組表: Annict にまだ無い話数では「話数 ＋」を断る）。⚠ **運用に直結する修正は優先順位を上げる**
  （2026-09-26 ユーザー「この様な、運用に直結する修正こそ優先順位を上げたいですね」）。
  #4765 の警告をステージングで見てもらった場で、放送直後に押すと Annict が未登録で `not_found` になる、という
  心当たりが出てきた（ユーザーは半日待ってから押して回避していた）。`failed` は今の警告のまま +1 する
  - ✅ **PR #4776（2026-09-28）**: `not_found` のときは +1 も保存もせず 409（`code: annict_not_found`）で断る。
    画面は `code` を見て info の案内に切り替える。
    Codex P2 × 3 に対処（`40b9a1d7` / `764ac823`）: ① 引いている間に別の編集が入った `not_found` では断らない（`superseded`）
    ② api.md の置換が他の節にも当たっていた ③ 🔴 **`AnnictService#episodes` がサブタイトルの無い回を落とすので、登録済みでも
    `not_found` に化けていた** → `episodes(untitled: true)` で回の有無を引き、サブタイトルが無ければ +1 して新しい状態 `untitled`（画面は警告）。
    1457 tests・0 failures。
    📌 **dev25 をこのブランチにしてある**（`764ac823`）。**目視はユーザーが後で**（admin に本物の Annict トークンが要る。
    #4765 のダミーのトークンでは `failed` しか出せない）
    ✅ **2026-10-04: リリース後に本番でユーザーが動作を確認した**
- ✅ **PR #4777（#4775・2026-09-28）**: 上流のステータスを透過するとき `Retry-After` / `X-RateLimit-*` を許可リストで中継する。
  Controller が ClassLength を超えたので `upstream_error_code` と合わせて `UpstreamErrorMethods` へ切り出した。
  Codex 指摘なし。✅ **dev26 で実際の 429 を起こして確認**（#4777 + #4778 を手元で合わせたブランチ・301 本目で 429）:
  修正前は**モロヘイヤが 1 秒おきに 3 回叩き直して 2.92 秒・ヘッダなし**、修正後は**1 回で諦めて 0.63 秒・`X-RateLimit-*` が届く**。
  結果は #4775 / PR #4777 / PR #4778 にコメント済み
- ✅ **PR #4778（#4747・2026-09-28）**: ginseng-core v1.25.1。**dev26（rc.d）/ dev27（systemd）で 3 サービスの stop / start / restart を実走**して
  全部 rc=0・二重起動なし・health 200。dev26 で sidekiq を `kill -9` → start も pid ファイルが入れ替わって通った。
  ⚠ その直後 約 45 秒は health 503（`Sidekiq::ProcessSet` に旧プロセスが生存通知の期限まで残る・以前からの挙動）。
  Codex 指摘なし。📌 **dev27 はこのブランチのまま**（マージ後に develop へ戻す）
- ✅ **PR #4779（#4746・2026-09-28）**: ginseng-redis v2.0.8。`key?` が EXISTS になり、**`[]` を含む URL のキーで格納済みなのに false**
  だったのが直る（手元で v2.0.6 false → v2.0.8 true を実測）＝フィードの画像メタデータのキャッシュが効いていなかった
- ✅ **PR #4780（#4749・2026-09-28）**: ginseng-web v3.0.3。🔴 **gem が塞いだフィード画像の SSRF はモロヘイヤに届かない**
  （`fetch_image` を上書きして `MediaMetadataStorage#push` へ委譲しており、そちらは無検証で GET していた）→
  `push(uri, host_validator:)` を足し、フィードの enclosure からだけ `RemoteHost.unpinned_validator` を渡す。添付には掛けない。
  dev26 で画面 3 ページが前後一致。📌 **dev26 はこのブランチ**
- ✅ **PR #4781（#4750・2026-09-28）**: ginseng-piefed v0.1.2。⚠ **版だけでは no-op**（`Ginseng::Piefed::Service` を直に作っていた）→
  `http_class` だけ上書きする `PiefedService`。`include Package` は gem の設定が引けなくなるのでしない。
  ✅ **後半も同じ PR に載せた（2026-09-29・`44d37ec3`）**: 宛先を **piefed v0.2.0**（pooza/ginseng-piefed#18 の着地）へ。
  `PiefedClippingWorker` は `clip` の戻り値 `nil` を `not public` としてログに残して終わる（再試行・Sentry なし）。
  `raise Ginseng::ConfigError "..."` のカンマ抜けも直した。テスト `piefed_clipping_worker_result`（修正を外すと 2 件落ちる）。
  1451 tests・0 failures。PR 本文は `Closes #4750` に変えた
- ✅ **PR #4782（#4769・機能が前へ進む枠・2026-09-28）**: ナウプレ enrich に `artwork_url`（キーは常に返す）。
  一辺は `itunes_image` の `pixel`（480）。Spotify は `pixel` 以上で最小の画像。
  dev24 の実データで Apple Music 480×480・Spotify 640×640 の画像が取れることを確認。📌 **dev24 はこのブランチ**。
  マージ後に pooza/capsicum#1133 へ知らせる。
  ✅ **Codex P2 に対処（2026-09-29・`6ba7d3bc`）**: `width` が null の画像を 0 扱いで並べて、先頭の最大画像を取り逃していた →
  サイズ不明は「足りる候補」から外し、足りなければ Spotify の並びの先頭を返す
- ✅ **PR #4785（#4745・2026-09-29）**: `alert(values)` の values を Sentry の extra へ。新しい `SentryExtra` が
  `LogScrubber` → `Logger#create_message`（syslog と同じマスク）を通す（`scrub_sentry_event` は extra を伏せないため）。
  fail closed（`{scrub_failed: true}`）。`LockDegradationMethods#report` の payload も同じ扱い。1454 tests・0 failures
- ✅ **PR #4786（#4731・2026-09-29）**: 手順書 4 本を `.claude/skills/`（sync / release / release-review / harness-gate）へ。
  正本はスキル、docs の同名の節はポインタ。置き場所は repo・同期は 1 本＋同梱スクリプト（ユーザー判断）。
  release / release-review は `disable-model-invocation`。⚠ **マージまでは docs 側の手順が正本のまま**
- **PR #4768**（レビュー由来の残件約 30 項目・#4635 / #4697 / #4698 / #4721 / #4723 / #4724 / #4725 を閉じる）。
  5.38.0 の出荷後に develop を取り込んで ready にした（1501 tests・0 failures）
- **#4352**（media_catalog を shallu / gomander へ横展開）は 5.38.0 から移した。⚠ リリースと束ねない。
  shallu の本番 `EXPLAIN` → flip → 24 時間観測 → gomander（日曜午前を外す）。flip の前にユーザーの確認を取る
  - ✅ **shallu を flip した（2026-09-30 11:44 JST・ユーザー承認済み）**。EXPLAIN は `bin/diag/media_catalog_rollout.sql`
    （現行の B 案だけ・読み取り専用・`statement_timeout` 30s）。⚠ `media_catalog_subsecond.sql` は旧クエリ入りなので本番で流さない。
    **partial index 無しでも zugoga と同じ B 案のプラン**。page1 3,876ms（冷えた初回）→ flip 後 36ms、only_person 20→24ms、cursor 19→21ms。
    比較は #4323 にコメント済み。📌 **24 時間観測中（〜10-01 11:45）**、日曜を過ぎたところで再確認
  - ⚠ **shallu は `config/local.yaml`（リポジトリ内）が効いている**（`/usr/local/etc` より先に読まれる）。2 つは同一内容なので**両方を書き換えた**
    （バックアップは各 `.bak-4352`）。rollback は両方を `false` に戻して sidekiq → puma を再起動
  - ⚠ Claude Code の自動モードでは、本番の flag の書き換え後の再起動が「機能フラグの書き込み」として止められた。手動モードで続行した
  - ✅ **gomander も flip した（2026-09-30 11:52 JST・shallu の観測を待たずに進めた＝ユーザー判断）**。構成は shallu と同じ（2 ファイル・`.bak-4352`）。
    🔴 **ローカルアカウントが 384**（shallu 47 / zugoga 19）で、温まっていても page1 604ms / only_person 517ms / cursor 614ms
    （shallu の約 20 倍・1 本約 12.5 万バッファ）。冷えた初回の page1 は 12,288ms。基準（1,000ms 未満）は満たすが余裕は小さい。
    page 1〜3 は worker（60 分おき）のキャッシュから返るので、直に DB を引くのは 4 ページ目以降とルール付きだけ。#4323 にコメント済み。
    📌 **24 時間観測中（〜10-01 11:53）**。⚠ **ニチアサ（10-04 日曜 08:30-09:00）を過ぎたところで必ず見直す**
  - ✅ **24 時間観測は両台とも問題なし（10-01 14:20 JST・#4323 にコメント）**。ERROR / WARN 0、`pool.waiting` 0。
    gomander のワーカーは 4.4〜5.6s（1 回だけ 18.1s）。残りは 10-04 のニチアサ明けの見直しだけ。
    既定を `true` に戻すのは **#4789（5.40.0）**
  - ✅ **ニチアサ明けの見直しも問題なし（10-04 09:17 JST・#4323 にコメント）→ #4352 クローズ。**
    ⚠ 朝の OS 再起動でワーカーの実行時刻が毎時 :17 にずれ、実況窓（08:30-09:00）の中では走っていない（08:17 と 09:17 で挟んだ）
- ginseng-\* の版上げ（#4746 / #4747 / #4749 / #4750）。⚠ **2026-09-28 時点の宛先**: core **v1.25.1**（pooza/makoto2 の依頼）/
  redis **v2.0.8** / web **v3.0.3** / piefed ~~v0.1.2~~ **v0.2.0**（09-29 に差し替え）。core **v2.0.0**（破壊的変更）は **#4784 として 5.40.0 へ**（09-29 ユーザー判断: 緊急性が無いので準備したマイルストーンで。#4748 と対）
- 📥 **#4775（pooza/makoto2 からの依頼・2026-09-28 に 5.39.0 へ）**: 上流の 429 を透過するときに
  `X-RateLimit-Reset` 等のヘッダを中継していない。**#4747（v1.25.1）と対になる**ので、429 を実際に起こして一緒に確かめる

## リリース済み: 5.38.1（ホットフィックス・2026-09-26・#4772）

**Ruby 同梱の `resolv` 0.7.0 の脆弱性（CVE-2026-80212 / 80213）。**Gemfile で `resolv ~> 0.7.2` を宣言した。
`main` の `f26fcc9b` / [v5.38.1](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.38.1)（PR #4773）。**#4772 はクローズ済み。**
CI 緑・Codex 指摘なし・harness 両系 0 failures / 0 errors（Mastodon 1519 / Misskey 1522）・
ステージング 4 台は `hotfix/resolv-0.7.2`（`9a7cc0e3`）で version 5.38.1 / health 200 / `Resolv::VERSION` 0.7.2。

**本番デプロイ: 4 台完了**（2026-09-26、shallu → zugoga → gomander → vulcan の順。
全台 version 5.38.1 / health 200（全項目 OK）/ `Resolv::VERSION` 0.7.2 / `yjit_enabled: true` /
Ruby 4.0.6 据え置き / FreeBSD 3 台は monit 復帰）。

- ⚠⚠ **デプロイは shallu だけ済んだところでセッションが切れ、次のセッションで復旧した。**
  残り 3 台は 5.38.0（`631d5a73`）のままで、**health は 200 を返し続けていた**ので画面では気づけない。
  復旧の第一手は**各台の HEAD と `config/application.yaml` の version を直接見ること**（`git log -1` ＋ `grep version`）。
  [[feedback_deploy-procedure]] の「デプロイが途中失敗しても旧プロセスが残り health 200 を返す」がそのまま出た形
- ⚠ **vulcan は `bash -lc` で包まないと rbenv が載らず、`bundle install` が Ruby 3.3.8 で止まる**
  （`Your Ruby version is 3.3.8, but your Gemfile specified >= 4.0.2`）。FreeBSD 3 台の `sudo -iu mastodon` は
  ログインシェルなので踏まない。⚠ **`git merge --ff-only` は先に通っているので、失敗を見て巻き戻さないこと**
- ✅ **#4728 の効果を再確認**: zugoga / gomander とも `config:lint` が `config: OK`・`schema_coverage: 41/41`
- ⚠ vulcan の `schema_coverage` は 41/42（5.38.0 と同じ既知の値）。`config: OK` なので止めていない
- ⚠ gomander は `monit monitor` の直後が `Not monitored - monitor pending` だった。20 秒ほどで OK になる（異常ではない）
- ⚠ 5.37.1 で出た vulcan の health 503（`SidekiqDaemon.pid`）は**今回は出ていない**
- ✅ **ホットフィックス手順は 9 まで完了**（2026-09-26）。7 = Wiki は**更新不要**（設定・API・起動スクリプトの変更が無く、
  「更新手順」ページの `bundle install` 必須の注意で足りる）／8 = chubo2 `docs/infra-history.md` に記録（`c1f1c96`）／
  9 = `main` → `develop` は **PR #4774**（衝突は version 1 行で develop 側の 5.39.0 を採った）。マイルストーン 5.38.1 も閉じた
- ⚠ **中断検知と vulcan の `bash -lc` は chubo2 の手順書にも入れた**（`infra-mastodon.md` / `infra-misskey.md`・`c1f1c96`）。
  手順書のほうが正本なので、次のデプロイはそちらを読む
- 攻撃者が決めたホスト名が届く経路（投稿の URL の画像取得・`is_cat`）はどちらもログイン済みアカウントが要る
- **Mastodon 本体のほうが露出が大きい**（連合の名前解決・登録時の MX 検査が認証なし）→ pooza/mastodon#976 に起票済み（対応は Mastodon 側）
- 0.8.0（2026-09-17 公開）は Ruby 4.0.7 にも入っていないので 0.7.x に留めた。dependabot も minor を無視
- ⚠ **Ruby 4.0.7 は同梱 `resolv` が 0.7.2**（リリースノートには載っていない）。`.ruby-version` を上げるのは 5.39.0 で。
  ginseng-style から Ruby の版を配る案はユーザーが別件として持っている
- PR #4768（develop 向け）もマージ待ち（CI 緑・Codex 3 回目は指摘なし）

## リリース済み: 5.38.0（2026-09-26）

**本番デプロイ: 4 台完了**（2026-09-26 19:18〜19:21、shallu → zugoga → gomander → vulcan の順。
全台 version 5.38.0 / health 200（全項目 OK）/ `yjit_enabled: true` / Ruby 4.0.6 据え置き / monit 復帰）。
`main` の `631d5a73` / [v5.38.0](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.38.0)。
マイルストーン 5.38.0 は閉じた（#4352 は 5.39.0 へ移した）。

- ✅ **#4728 が効いた**: zugoga / gomander の `rake config:lint` が `config: OK`（5.37.0 では失敗していた）→ クローズ
- vulcan（Misskey）で ginseng-fediverse 2.0.4 を実測: `曲/@admin` → `曲/@ admin`・`ラブ@pooza` → `ラブ@ pooza`・`info@example.com` は無変換
- rc.d の差分はコメントだけなので配り直していない。各台とも sidekiq を `git pull` の前に止めた
- ⚠ vulcan の `config:lint` は `schema_coverage: 41/42`（FreeBSD 3 台は 41/41）。`config: OK` なので止めていない
- ⚠ **毎日 20:00〜・土曜 20:30〜にも実況がある**（ニチアサほどではない・2026-09-26 ユーザー補足）。今回は 19:18 開始で窓を外した
- ⚠ **Codex への返信で本番の gem を「v1.8.24 相当」と書いたのは誤り**（手元の `main` が 5.32.1 のまま古かった）。
  本番は v1.8.31 で、`gsub!(/[@#]/, '\0 ')` は同じなので結論は変わらず、返信は訂正済み。
  ⚠ **本番の版を言うときは `origin/main` を見る**

### 開発時の記録


⚠⚠ **5.38.0 は巻く方針（2026-09-16 ユーザー判断「止血はしたけど、5.38.0 はちょっと巻いたほうがよさそう」）。**
理由は **#4728 が 5.37.1 に入らなかった**こと。`main` は 5.37.0 から切ったので修正（PR #4729）は
`develop` にしか無く、**zugoga（`dqdai-vjump`）と gomander（`precure/petitcure`）の
`rake config:lint` は本番で落ちたまま**、**Sentry の `MULUKHIYA-TOOT-PROXY-1X` は
5.38.0 が出るまで鳴り続ける**。⚠ **起動は止まらない**（`config/validation/strict` は既定 false）ので、
障害ではなく**ノイズの停止**が動機。

🔴 **ニチアサ前の駆け込みリリースはしない（2026-09-16 ユーザー判断「巻くと言っても、ニチアサの前に
どうしてもリリースしたいほどではないですよね」）。**⚠ **次のニチアサは 2026-09-20（日）なので、
出荷は実況明け（09-20 以降）に置く。**⚠⚠ **#4728 は「起動が止まらないノイズ」でしかないので、
これを理由に金曜までの駆け込みを組まない**（[[project_nichiasa-window-is-the-product]] /
[[feedback_no-false-urgency]]）。

⚠ **「巻く」はスコープの話であって、期日を前倒す話ではない。**

⚠ **巻く＝スコープを削る、ではない。**マイルストーンから外すものが出るなら理由を残し、
受け皿を起票してから外す（[[feedback_defer-requires-followup-issue]] / [[feedback_defer-reason-is-not-priority]]）。


[マイルストーン 5.38.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/636) 作成済み（2026-09-11）・**11 件 / 重み 27**（⚠ 起票時は 10 件 / 重み 26。#4740 を 09-20 に追加した）。
**2026-09-20 時点の残りは 5 件 / 重み 15**（#4352 / #4463 / #4543 / #4570 / #4579）。
`config/application.yaml` は 5.38.0 へバンプ済み。

⚠ **5.37.0 に続いて消化を目的にした回**（2026-09-11 のユーザー指示「やはり消化を続けていきたいが、
メディアカタログもひとつだけ含めてください」）。on-hold・割り当て済みを除き、**size:L を避けて古い順**に取った。
**「機能が前へ進む」枠は #4352（media_catalog の shallu / gomander 横展開）**
（[[feedback_milestone-needs-a-forward-item]]）。

| 起票 | Issue | 重み | 主眼 |
| --- | --- | ---: | --- |
| 05-24 | 🎯 **#4352** | 3 | **media_catalog を shallu / gomander に横展開**。⚠⚠ **着手は 5.38.0 のリリース・デプロイが落ち着いてから**（2026-09-20 合意・下の節）。本文は 09-20 に書き直した |
| 07-19 | ~~#4463~~ | 3 | ✅ **PR #4757・`d5037c29`（2026-09-25）**。short? の作り直しと並列化をやめた。案 B は #4756 へ |
| 07-21 | ~~#4471~~ | 3 | ✅ **棚卸しでクローズ（2026-09-16）。2026-07 に実装済みだった**（`7a2091cd` / `4bc57258` / `41353712`） |
| 07-21 | ~~#4476~~ | 3 | ✅ **同上。**判定は参照との相対比＋`cc` 同一性検査まで入っていた |
| 08-08 | ~~#4543~~ | 3 | ✅ **クローズ（2026-09-23）。**群 1 は 09-21（27 / 2A）、**群 2 は 09-23 に 6 件を resolve**。⚠ `28` は Sentry から消滅・追跡不能。**unresolved 26 件でコメント 0 は 0 件**になった |
| 08-11 | ~~#4570~~ | 3 | ✅ **PR #4751・`42507124`（2026-09-23）**。⚠ 起票時の「上限ちょうど」は既に「超えて `rubocop:disable` 済み」に進んでいた（`e4084d9e`） |
| 08-11 | ~~#4577~~ | 3 | ✅ **PR #4744・`65fb33af`（2026-09-20）**。⚠ 5 / 6（緑・ついで）は入れず、残りは #4742 / #4743 へ切り出した |
| 08-11 | ~~#4578~~ | 1 | ✅ **PR #4738・`8225353e`（2026-09-16）**。⚠ `LineLength` は数字を下げず**切って理由を残した** |
| 08-11 | ~~#4579~~ | 3 | ✅ **PR #4758・`d0507a2d`（2026-09-25）**。409 に `code`、ロック競合に `Retry-After`、increment に `annict` 状態 |
| 09-10 | #4728 | 1 | ✅ **修正済み（PR #4729・develop）**。5.37.0 の本番デプロイで発覚した `/feed/custom/*/path` の退行。リリースで本番に届く |
| 09-20 | ~~#4740~~ | 1 | ✅ **PR #4741・`1628b267`（2026-09-20）**。`ginseng-fediverse` v2.0.1。⚠ **起票と同日に着地**（保留解除の判断がこの回で出たため） |

#### 🔴 次回の入口: リリース前レビューの結果と残作業（2026-09-25）

**リリース前に要る実装 Issue は全部消化した**（残る #4728 はリリース後にクローズ、#4352 はデプロイ後に着手）。
5 観点レビューを `v5.37.1..<develop に main を合わせたツリー>` で実施した。**各観点は赤 0 だが、合わせて赤 2 件。**
次回は「赤 2 件 → 掃除 → リリース手順（harness 両系 → ステージング 4 台 → PR #4739）」の順に進める。

**🔴 赤 1: 5.37.1 の HEIF 遮断（#4733）が develop に入っていない。**ホットフィックスを main（5.37.0）から
切ったあと develop へ戻していなかった（5.32.1 は戻っていた）。develop には `setup_vips` の許可リストも
`BLOCKED_UPLOAD_TYPES` も無い＝**このまま harness・ステージングを回すと本番と別物を検証する。**
- 対処: `git merge origin/main` を develop へ。**衝突は `config/application.yaml` の version 1 行だけ**（5.38.0 を採る）。
  2026-09-25 に scratchpad で作って HEIF 処理が残ることを確認済み（未 push・捨ててよい）
- ⚠ **PR #4739 が `CONFLICTING` なのもこの 1 行が原因**
- 根本原因: 下の「ホットフィックス手順」に **develop へ戻す段が無い**。手順に足す
- ✅ **2026-09-26 に PR #4759 で対処**（マージ・手順 9 の追記とも。詳細は同日の同期記録）

**🔴 赤 2: ginseng-fediverse v2.0.1（#4740）で Misskey 向けのメンション無毒化が後退した。**
`escape_sigils` が「`@`/`#` を無条件に区切る」から「`acct`/`hashtag` の抽出パターンに一致した所だけ」に変わり、
和文字・`_` の直後の `@`、`)`・`/` の直後の `#` を拾わない。実測（v2.0.1）で `ラブ@pooza` / `_@admin` / `曲)#precure` は無変換、
`曲 @admin` → `曲 @ admin`。**Misskey（mfm.js）は直前が `[a-z0-9]` のときしかメンションを除外しない**ので、
ナウプレの曲名・アーティスト名（YouTube のタイトル等＝第三者が付ける）でメンション通知を撃たれ、`specified` 投稿では
閲覧者が増える。Mastodon は `[[:word:]]` 判定なので影響なし。
- 直し方は 2 択（**ユーザー判断待ち**）: gem 側で無毒化用の判定を抽出用と分けて広く取る（gem のコメント自身が
  「無毒化は広く取るほうが安全」と書いている）／ひとまず v1.8.31 へ戻す
- ✅ **2026-09-26 ユーザー判断「gem 側で直す」。**たたき台 **pooza/ginseng-fediverse#290** を出した
  （`acct/sigil_pattern` ＝境界を mfm-js の `(?<![a-z0-9\/])` に揃える。main で回帰テストが落ちることを確認済み）。
  ⚠ **main（v3.1.0）でも `@` 側は未修正**だった。`#` 側は v3.x の #275 で広がっているが、`/` の直後（`曲/#precure`）は
  URL を守るための意図した限界として残っている
  - ⚠⚠ **こちらは v2.0.1 固定なので、2.0.x へのバックポートを依頼した（判断は向こう）。**出なければ
    v3.x の早期取り込み（#4748 を 5.38.0 へ前倒し）か v1.8.31 へ戻すかを改めて決める。**5.38.0 の出荷はこれ待ち**
- ✅ **2026-09-26 に #290 がマージ、2.0.x へは `v2.0.2`（`release/2.0.x`・pooza/ginseng-fediverse#292）が出た。**
  `@` 側と URL の除外だけを移した版で、**ピンを v2.0.1 → v2.0.2 へ**上げて対処した（実測: `ラブ@pooza` → `ラブ@ pooza`、
  `_@admin` → `_@ admin`、`https://example.com/_@admin` は無変換）。2.0.1 にあった URL のフラグメント破壊
  （`?a=#frag` → `?a=# frag`）もこの版で直っている
  - ⚠ **ハッシュタグ側は 2.0.1 のまま**（`曲)#precure` は無変換＝Misskey ではタグになる）。タグは通知を撃たないので
    赤 2 の範囲外とした。v3.x の #275 で広がるので、#4748（v3.x 取り込み）で片付く

**黄（Issue 候補・すべて S）**
- 次話ボタンの Annict 失敗で**同期の `e.alert`**（`program_editor.rb` の `prepare_annict_increment`・既存）。
  観測性と並行性の 2 観点が別々に指摘。通知先が遅いとクライアントが再送して**話数が 2 つ進む**おそれ。
  同じリリースの `lock_degradation_methods` が避けた形そのもの
- 番組表の取得全滅（`program_fetcher.rb` の `log_fetch_failure`）が syslog 1 行止まり。Sentry・`/health` に出ない
- `annict_idempotency_lock_storage.rb` の fail-open が `e.log` 止まり（#4577 の取りこぼし）
- 409 locked の `Retry-After` が残り時間でなく TTL 全体（30 秒）。案: `PTTL` の切り上げ
- webhook `/:digest` で上流 4xx 由来の `GatewayError`（`Bad response 422`）まで `Internal Server Error` に丸まる
- web UI（`views/program.slim`）が increment の `annict` を読まず、`failed` でも「+1 しました」だけ
- 古いコメント: `program_editor.rb` の `log_annict_stale`、`lock_degradation_methods.rb` の「`next_on` が 7 日ずれる」（#4585 以降 `next_on` は動かない）

**緑（大半は手順 12 の掃除 PR へ・極小）**: `docs/api.md` increment 節の「3 つ」→ 4 つ／ハッシュ短縮記法の混在
（`key: key` など 3 か所）／`increment_episode` のロック説明コメントを実体側へ／`annict_applicable?` の到達しないガード／
`conflict_code.rb` の `capture_info` は `remove_method` で戻す／`program_fetch_observability.rb` のコメントが実際の失敗経路と違う／
increment の `annict` キーをコントローラ層で見るテストが無い／`slim_lint_coverage.rb` の継続行 +4／公開リポジトリから辿れない
`[[project_log-credential-exposure]]` 参照／`render_error` と `/webhook/admin` が 5xx の原文を返す／`error do` を通った
`ConflictError` は `code` が落ちる／`mail_alert.yaml` の `\A`/`\z` が `/admin/handler/list` 経由でブラウザへ出る／
ロック劣化の Sentry に tag が無い／`/ffmpeg/timeout` 不正値の黙った既定化／取得失敗ログが毎分出る

lint は rubocop（537 files, no offenses）・slim-lint ともクリーン。

✅ **2026-09-26 の消化**: 緑の極小分は **PR #4767** に入れた。⚠ 黄は #4760〜#4765、緑の残りは #4766 に一度起票したが、
同日に整理した。✅ **その場で直せる 4 件は PR #4767 で直した**（#4760 同期 alert／#4762 冪等性ロックの fail-open／
#4763 `Retry-After` を残り時間に／#4765 web UI の警告。#4765 の目視は下の「ステージング」で済ませた）。
残りは**記録のみ**で閉じた: 番組表の全滅が syslog 止まり（#4761・Sentry か `/health` かの設計判断が要る）／
webhook の上流 4xx が 500 に丸まる（#4764 → #4723 へ統合）／緑の残り 5 件（#4766: 5xx 原文の返却・`mail_alert.yaml` の `\A`/`\z`・
`/ffmpeg/timeout` の黙った既定化・取得失敗ログが毎分・increment ルートのテスト）。古いコメント 2 件（`log_annict_stale` / `lock_degradation_methods.rb`）は #4767 で直した。
⚠ 見送り 2 件: `slim_lint_coverage.rb` の +4 は rubocop が `return` 付き継続行に求める形／`annict_applicable?` のガードは
`test_rejects_without_episode_data` が契約として押さえているので残した。
⚠ **赤 2 は v2.0.2 へのピン上げ（PR #4770）でも閉じきらなかった。**Codex P1: 境界 `(?<![a-z0-9\/])` の `/` が余計で、
mfm-js は `曲/@admin` もメンションにする（実測 0.26.0）。`/` は URL を守るためだったが、#290 で URL を丸ごと除外したので不要。
→ **pooza/ginseng-fediverse#295**（`/` を外す）と 2.0.x へのバックポート（v2.0.3）を依頼。**5.38.0 の出荷はこれ待ち**。
✅ **同日に v2.0.3（#295）と v2.0.4（#298 のバックポート・#300）が出たので、ピンを v2.0.4 へ上げた（PR #4770）。**
v2.0.4 は URL とみなす範囲を mfm-js に揃えたセキュリティ修正（大文字 scheme `HTTPS://x/@admin`・手前のトークンが
scheme を食う `詳細:https://…` など、区切った後もメンションに残っていた形）。実測: `曲/@admin` → `曲/@ admin`、
`HTTPS://x/@admin` → `HTTPS://x/@ admin`、`https://example.com/_@admin`・`info@example.com`・`H@ppy Together!!!` は無変換。
⚠ 副作用: `詳細:https://mstdn.example/@user` の `@` も区切られる（mfm-js が URL と読まないので、区切らないと通知が飛ぶ）。
⚠ ハッシュタグ側の `/` の直後と対の括弧を含む URL は pooza/ginseng-fediverse#297 で向こう持ち（タグは通知を撃たない）。
⚠ #4770 の Codex P2「Mastodon では `ラブ@pooza` はメンションにならないので境界を Misskey 限定に」は**採らない**（2026-09-26 ユーザー判断）。
区切るのが安全側で、5.37.x の本番（`gsub!(/[@#]/, '\0 ')`＝全部区切る）より狭くなっただけ。全角「＠」はどの版も触らない。

#### 検証（2026-09-26・develop `4e0a61e4`）

- **harness 実走（リリースゲート）**: Mastodon = 1518 tests / 0 failures / 0 errors / 159 omissions、
  Misskey = 1521 tests / 0 failures / 0 errors / 145 omissions（`controller=misskey url=http://localhost:3001` を確認）。
  ⚠ Misskey 系は **`.env.test` を source して回す**。`MULUKHIYA_HARNESS_DIR` だけだと Mastodon の `.env.test` が
  残っていれば `controller=mastodon` で走り、Misskey を検証しない（1 回目がそうなったので捨てた）
- **ステージング 4 台（dev24-27）を `4e0a61e4` へ**: 4 台とも `config:lint` OK・health 200・version 5.38.0。
  rc.d の差分はコメントだけなので配り直していない。dev27 の ginseng-fediverse は 2.0.4 で、`曲/@admin` → `曲/@ admin`
- **#4765 の目視（ユーザー）**: dev25 の番組表に作品 ID 付きのエントリを置き、admin にダミーの Annict トークンを入れて
  `failed` を起こした。黄色の警告ダイアログが出ることを確認し、番組表とトークンは元に戻した。
  ⚠ **dev24 は本番の番組表を同期している（`program.urls`）ので編集ボタンが出ない**。編集の確認は dev25（`auto_update: false`）で行う
  - ユーザーの心当たり: 放送直後に押すと、Annict に翌週の回が未登録で `not_found` になる（主に名探偵プリキュア！）。
    今は半日待ってから押している → **#4771（5.39.0）で `not_found` のときは +1 を断る**。`failed` は今の警告のまま

#### 2026-09-16 に消化した分（残り 7 件 / 重み 18）

- ✅ **#4578（PR #4738）** — `rake slim:lint` がシェルの `views/**/*.slim` に頼っており、
  **dash に globstar が無い**ので `views/*/*.slim` と等価で、**views/ 直下の 16 本が
  発足以来一度も検査されていなかった**。⚠⚠ **それでも `rake lint` は緑だった**（#4503 と同じ型）。
  - ⚠ **直す途中で `sh 'bundle exec slim-lint', path` と書いて status 127 を踏んだ。**
    `Rake::DSL#sh` は引数を分けるとシェルを経由せず exec するので、**文字列 1 本にまとめると
    全体が 1 つのプログラム名になる**（[[project_monit-exec-argv-trap]] と同じ形）
  - 🔴 **`LineLength` は閾値を上げずに切った。**全 22 本を戻すと既定 80 字で 201 行、
    Ruby と同じ 100 字でも 113 行が超過する。中身は Vue のディレクティブを並べた属性行で、
    **誰も守らない数字を置くと「守れているつもりの緑」に戻る**ので、数字でなく理由を `.slim-lint.yml` に残した
  - 回帰テストは **「検査対象が実体と一致する」と「タスクがシェルの再帰 glob へ戻っていない」の 2 本立て**。
    ⚠ 前者だけだと**タスクが戻ってもテストは緑のまま lint だけ空振りする**
- 🧹 **#4471 / #4476 は棚卸しでクローズ。**⚠⚠ **2026-07 に実装済みだったのに open のまま
  5.38.0 に載っていた**（重み 6 ＝ このマイルストーンの約 1/4 が幻だった）。
  `docs/bench/` の 2 本は **stlf_probe の参照ホストとの相対比**＋**両者の `cc` 同一性検査**まで
  入っており、Issue の「対応」項目をすべて満たしている。⚠ **`host_uuid` を「記録用に表示」
  だけは意図的に実装されていない**（反証済みの読み筋を毎回目に入れることになるため）。
  Issue にその旨を書いて reopen 可能にしてある
  - ⚠ **実機での実走はしていない**（本番 3 台への SSH と CPU を使う計測）。`sh -n` / `shellcheck` は無指摘

**取り込み済み（5.38.0 で本番に届く）**:

- ✅ **ginseng-web v2.0.0 → v3.0.0（PR #4732・`74c6252d`）** — 2026-09-16 にマージ。
  Dependabot の PR をそのまま取った。**gem 側から `puma` / `rack` / `rack-session` / `sinatra` / `tilt` の
  5 本が外れる**破壊的変更だが、**#4679 で 5 本とも `Gemfile` に宣言済み**なので実効の版は動かない
  （`puma 8.0.2` / `sinatra 4.2.1` を据え置きで確認）。⚠ **新しく `erb (>= 6.0.4)` の床が入る**（lock は 6.0.7）。
  ローカルで **`rake lint` 無指摘 / `rake test` 1383 tests・0 failures・0 errors**（[[feedback_gemfile-lock-routine]] とは
  別物の「自走更新の取り込み」なので差分を読んでから上げた）
- ✅ **`ginseng-fediverse` v1.8.31 → v2.0.1（#4740・PR #4741・`1628b267`）** — 2026-09-20 にマージ。
  **v2.0.1 が 2026-09-17 に出た**が、⚠⚠ **待っていた pooza/ginseng-fediverse#276 は塞がっていない（今も open）。**
  それでも**保留を解いた**のは、v2.0.1 に**保留の根拠より重いものが 2 つ入った**から:
  - 🔴 **#278: 投稿 API でリダイレクトを追わなくなった**（`follow_redirects: false`）。
    ⚠⚠ **モロヘイヤの投稿は `MastodonService#post`（`alias toot post`）そのもの**なので直撃する。
    追従したままだと **307 / 308 で本文ごと別ホストへ POST し直し、`Authorization` と
    `Idempotency-Key` がそのまま付いて行く**（HTTParty がホスト跨ぎで外すのは `basic_auth` だけ）
  - **#273/#274: `escape_sigils` が「実際にリンク化する `#` / `@`」だけを区切るようになった。**
    以前は無条件の `gsub!(/[@#]/, '\\0 ')` で、**リンク化しない `@` まで目に見えて壊していた**
    （`H@ppy Together!!!` → `H@ ppy Together!!!`）。⚠ **実況・ナウプレの曲名に直接効く**
  - ⚠ **#276 は「送り」**（Issue 本文に明記）。落ちるのは **v2.0.0 で新しく公開された
    `escape_sigils` を BINARY 文字列で直接呼ぶ経路だけ**で、⚠⚠ **本番の口（`escape_status` /
    `escape_toot` / `sanitize_status`）は `sanitize!` が先に UTF-8 化するので影響を受けない。**
    モロヘイヤは `escape_sigils` を直接呼んでいない（grep 0 件）
  - ⚠⚠ **`test/unit/lib/string.rb:9` が `assert_equal('IDOLM@ STER', ...)` と壊れた側を期待値に固定していた。**
    直った gem を入れるとここだけ落ちるので一緒に直した。元のケースは**リンク化する `@`**
    （`@pooza こんにちは`）を見るものに差し替え、**「リンク化しない `@` は区切らない」回帰を 1 本足した**。
    ⚠ これが無いと**gem が元の実装へ戻っても誰も気づかない**
  - **実測**: `bundle update ginseng-fediverse` で動いたのは **ginseng-fediverse のみ**（推移依存の変化なし）。
    `rake lint` 無指摘 / `rake test` **1387 tests・0 failures・0 errors**。
    ⚠ **develop のベースラインも同じ機で取った**（**1386 tests・0 failures・0 errors**）ので、
    **差は追加した回帰テストぶんちょうど＝新規の赤ゼロ**と言い切れる。**CI は両系とも pass**、Codex 指摘なし
  - ⚠ **`Closes #4740` は develop へのマージでは効かない**（GitHub の自動クローズは既定ブランチ `main` だけ）。
    手で閉じた。**次から develop 向け PR では手クローズを前提に置く**
  - ⚠ **`bundle update ginseng-fediverse` と gem 単位で上げた**（8 本まとめて動かさない）
  - ✅ **これで ginseng-\* 8 本のピンはすべて最新タグに揃った**（ずれ 0 件）

**マイルストーン外の積み残し（5.37.0 から）**:

- ✅ **#4639 は決着・クローズ（2026-09-16）**。24 時間観測は samples=2,220 / 非 200 が 0 /
  max `cl_waiting` 0 / max `pool.waiting` 0 で完走（`total_wait_time_us` 増分 3,394,711）。
  ⚠⚠ **観測窓は 09-11（金）〜09-12（土）でニチアサを含んでいなかった**ので、
  **09-13（日）の実況を挟んだ後に確認し直してから閉じた**（`/feed/media` 200 / 0.59 秒、
  `/health` 全項目 OK、`cl_waiting` 0 / `maxwait` 0）。⚠ **24 時間観測を組むときは
  日曜 08:30-09:00 を窓に入れるか、通過後に見直すこと**（[[project_nichiasa-window-is-the-product]]）。
  ⚠ 申し送り: `total_wait_time_us` が 23,038,201 → 5,001,973 と**減っていた**＝この間に
  **pgbouncer が再起動している**（[[project_pgbouncer-restart-landmine]]・media_catalog とは無関係）
- **手順 12 の掃除 → PR #4730 でマージ済み（develop）**。次のリリースで本番に届く
- **#4699**（json 3.0）— ステージングで `detected duplicate key` を観測してから
- **#4721〜#4727** — 5.37.0 のリリース前レビュー由来（引き金つき）

#### 🎯 #4352（media_catalog 横展開）はリリースと束ねない（2026-09-20 合意）

ユーザーの問い「本番の設定変更だから、リリース時にいっしょに行う段取りになりますかね」への回答。
**逆で、分けてリリースの後**に決めた。

##### ⚠ 一緒にやる必然性がほとんど無い

- **5.38.0 のコードを待っていない。**flip の前提だった **#4717（`/feed/media` の `pubDate` 消失）は
  5.37.0 で本番に入り済み**。⚠ **現行 5.37.1 のままでも技術的には flip できる**
- ⚠⚠ **そもそもリリース配布物に乗らない。**変更先は各機の
  `/usr/local/etc/mulukhiya-toot-proxy/local.yaml` の overlay で、
  🔴 **chubo2 の mulukhiya cookbook も `local.yaml` を管理していない**
  （templates は logrotate / monit / syslog だけ）。リポジトリにも配布物にも無い
- 重なるのは **sidekiq + puma の再起動窓を 1 回で済ませられる**点だけ

##### 🔴 分けたほうが重い理由

- 🔴 **切り分けができなくなる。**リリース直後に劣化したとき、新版のせいか flip のせいかが
  言えない（[[project_5300-posting-latency]] / [[project_curesta-posting-perf-2026-06]] で
  複合要因に何度も迷っている）
- **rollback の粒度が揃わない。**flip 単独なら overlay を戻すだけで即収束するが、
  束ねると「版を戻すか flip を戻すか」の判断が挟まる
- ⚠ **リリース日が 24 時間観測に縛られる。**#4639 の教訓で観測窓は**日曜を含めるか通過後に
  見直す**必要があり、しかも **gomander はキュアスタ！本番**なので日曜午前を外す制約が付く

##### 段取り

**5.38.0 リリース → 本番デプロイ → 落ち着かせる → shallu を flip → 24 時間観測 → gomander。**
⚠ **shallu を先にするのは、ニチアサが乗っていないほうだから。**

##### 🔴 #4352 の本文が古かった（09-20 に書き直した）

⚠⚠ **旧本文の手順 1「partial index を `CONCURRENTLY` 適用」は決着前の計画のまま残っていた。**
決着は **#4393 の B 案（LATERAL merge）**で 🔴 **追加 index は不要**、旧手順が指していた
**候補 A は 170s → 約 10s 止まりで不採用**。⚠ **このまま着手していたら、採用されなかった
DDL を本番 2 台へ流すところだった**（[[feedback_milestone-items-may-be-already-done]] の逆型
＝「実装済みで載っている」ではなく「**計画が陳腐化したまま載っている**」）。

⚠⚠ **zugoga の数字をそのまま期待値にしない。**🔴 **zugoga には 2026-06-06 に
`idx_mlkhy_statuses_local_catalog` が ops 直適用されている**ので、**#4639 で観測した挙動は
「index がある状態」のもの**。shallu / gomander には入っていない。B 案は index 非依存という
結論だが、**それも zugoga での計測から導いた結論**なので、⚠ **各台で本番 `EXPLAIN` を
取り直す手順は省けない**（プランナはテーブル統計で選ぶ）。

⚠ 申し送り: **#4353**（partial index を `pooza/mastodon` の migration として恒久化）は、
**B 案が index 非依存で決着したので前提が変わっている。**別途棚卸しが要る。

#### ✅ 着地: #4577 観測性の穴 4 件（PR #4744・`65fb33af`）

**同期のあと「通常の実装を続けて」で着手した回。**5.33.0 リリース前レビュー（2026-08-12）の
観測性観点が挙げた黄 4 件。⚠ **いずれも「機能が黙って死ぬ / ガードが黙って効く」型**で、
`StandardError#log` は Logger に書くだけ＝ **Sentry に届くのは `alert` の側だけ**が共通の芯。

| | 入れたもの |
| --- | --- |
| 1. 番組表全滅が無音 | `log_fetch_failure`。⚠⚠ **従来、全滅しても「全滅した」と読める行が 1 本も無かった**（ワーカーが出す `programs: 42` は last-known-good なので**成功した回と出力が同一**）。**全滅（`exhausted`）と部分失敗（`degraded`）を別の語**にした |
| 2. ロック fail-open が不可視 | `LockDegradationMethods`。`ProgramLockStorage` と `ComposeTemplateLockStorage` の**両方**へ |
| 3. Annict staleness が無音 | `log_annict_stale`。⚠ 載せなかった結果は `annict_episode_id: nil` ＝「引けなかった」ときと同じ状態なので、**期待値と実値の両方**を出す |
| 4. Spotify の誤分類 | `classify_oauth_failure` / `log_undecidable_oauth_error` |

- ⚠ **5 / 6（緑・ついで）は入れていない。**5 は `ginseng-core` の `HTTP#log` 側の話で
  **こちらから直す面ではない**。6 は Issue 本文自身が「現状は未到達」と確認済み
- **切り出し**: #4742（`acquire`/`release` をリトライへ載せる＝**観測性でなく耐性**）/
  #4743（Spotify `invalid_request` の倒す先を実データで決める）

##### 🔴 設計の芯: 「黙る」も「連打する」も避ける

⚠⚠ **周期実行の失敗をそのまま `alert` に載せない**（#4573 の判断）。`Program#save` は
ProgramUpdateWorker から **every 1m** で呼ばれるので、素直に上げると**日 1,440 件**になる。
かといって `log` だけだと syslog を見に行かないと気付けない。→ **`LocalAlertThrottle` で
窓 1 回（3600 秒）**に絞った。

⚠ **鍵はストレージ × 事象で分ける。**🔴 **`EVAL` だけ通らない構成**（ACL / scripting 制限）では
**acquire は成功して release だけが毎回失敗**し、すべての書き込みが TTL ぶんロックを持ち逃げして
エディタが延々 409 を返す。同じ鍵にすると**この別の障害が fail-open の陰で丸ごと黙る**。

##### 🔴 リリース前レビューの P2: `alert` を fail-open の経路で撃ってはいけない

当初 `StandardError#alert` を使っていたが、⚠⚠ **あれは `Event.new(:alert).dispatch` まで行き、
`slack_alert` / `line_alert` / `mail_alert` を順番に、それぞれの `timeout` ぶん同期で待つ**
（タイムアウトすると更に `HANDLER_KILL_WAIT` = 5 秒）。

- 🔴 **fail-open は「待たないための経路」なので本末転倒**
- ⚠⚠ **Redis が落ちている状況は Slack / LINE / メールも届かない状況でありうる**
  ＝ **全ハンドラが timeout まで粘る**のが、この経路が走るときに最も起こりやすい組み合わせ
- 🔴 **`release` 側はもっと悪い。書き込みはもう commit 済み**なので、待たせると
  クライアントが先にタイムアウトして再送し、**`increment_episode` が二度走る**
  （話数が飛んで `next_on` が 7 日ずれる）

→ **Sentry へ直接積む**形に変更（`87fd7111`）。sentry-ruby は背景スレッドへ積むだけ。
⚠ **「Sentry に出る」という目的はこれで果たせる**（`alert` の Sentry 部分と同じ呼び出し）。
Slack / LINE / メールには出なくなるが、**周期実行でメールを埋めない**という #4573 の向きと一致する。

##### ⚠⚠ テストの作法（#4578 の教訓の再利用）

- 🔴 **call site のテストを別に持つ。**ログを出すメソッド単体のテストだけだと、
  **呼び出しを外しても緑のまま無音に戻る**。実際に外して
  `program_fetch_observability` 1 error / `program_lock_storage` 2 failures になることを確認した
- ⚠ **`ProgramFetcherTest` / `ProgramTest` へは足さない。**あちらは `livecure?` が false の環境で
  丸ごと omit され、**番組表を持たないサーバーでは一度も検査されない**
- ⚠ `Program` は singleton なので、差し替えた `logger` は `ensure` で必ず外す
- 実測: `rake lint` 無指摘 / `rake test` **1413 tests・0 failures・0 errors**
  （develop ベースライン 1387 から **+26 ＝ 追加したぶんちょうど**）

## リリース済み: 5.37.1（ホットフィックス・2026-09-16・#4733）

**本番デプロイ: 4 台完了**（shallu → zugoga → gomander → vulcan の順。全台 version 5.37.1 /
health 200（全項目 OK）/ `yjit_enabled: true` / Ruby 4.0.6 据え置き）。
`main` の `ef33eb56` / [v5.37.1](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.37.1)。
**#4733 はクローズ済み、マイルストーン 5.37.1 も閉じた。**

### 本番デプロイで見たこと

- 🔴 **#4728 は 5.37.1 に入っていない。**`config:lint` は zugoga（`dqdai-vjump`）と
  gomander（`precure/petitcure`）で**依然として落ちる**。修正 PR #4729 は `develop` にしかなく、
  ホットフィックスは `main`（5.37.0）から切ったため。⚠ **Sentry の
  `MULUKHIYA-TOOT-PROXY-1X` は 5.38.0 まで鳴り続ける**
- ⚠ **vulcan だけ再起動後に health 503**（`sidekiq: PID '...' was dead`）。sidekiq 本体は
  正常稼働していたが `SidekiqDaemon.pid` が生成されておらず、health が古い PID を見ていた。
  **sidekiq をもう一度 restart して 200 に復帰**（[[project_sidekiq-double-start-boot-race]]・
  pooza/chubo-core#37 の起動順が未対処）。⚠ **他の 3 台では出ていない**
- ⚠ `rake config:lint` の失敗は**パイプで握り潰されて次へ進む**。出力の最終行が
  `config: OK` かを必ず目で見ること（5.37.0 と同じ）

### 検証

- **harness 実走（リリースゲート・省略不可）**: Mastodon **4.7.2** = 1454 tests / 0 failures /
  0 errors / 159 omissions、Misskey **2026.9.0** = 1457 tests / 0 failures / 0 errors / 145 omissions
- **ステージング 4 台（dev24-27）で end-to-end 確認**。PNG は `.webp` に変換されて 200
  （＝モロヘイヤを通った証拠）、HEIC は **422**、アラートは **0 件**
- ⚠ **最初の測定はモロヘイヤを迂回していた。**`X-Mulukhiya` を付けたのが誤りで、map は
  **`default` → :3008（モロヘイヤ）/ ヘッダあり → :3000（本体直行）**（ループ防止）。
  結果 URL が `.png` のままだったことで気づいた。**#4733 本文の「既定でモロヘイヤへ回す」が
  実機で裏付けられた**形でもある
- ⚠ **dev25 / dev26 は shallow clone で `origin/<branch>` を解決できない。**
  `git fetch origin <branch>:refs/remotes/origin/<branch>` の明示 refspec が要る

### 残件

- **#4734**: AVIF / TIFF など今回ブロックした他の形式は 422 の対象外（実測していないので広げなかった）。
  弾いた件数の集計もまだ無い（syslog に 1 行は残る）
- ✅ **v4 へのバックポートも出荷済み**: [v4.42.2](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v4.42.2)（PR #4736）。
  ⚠ **#4737**: v4 の CI は半年ちかく `bundle install` で死んでいてテストが 1 件も走っていない
  （`Gemfile` の `ginseng-web` が消えた `branch: 'stable'` を指している）。**マージの根拠は
  ローカル実測**（変更前 7 failures / 138 errors → 変更後も同数＝新規の赤ゼロ）。
  ⚠ **`bundle install` は lock の revision で通るので、ローカルで回ることを CI の根拠にしない**
- **解除条件**: `libheif >= 1.23.4` が pkg / ports に来たら `VIPS_ALLOWED_OPERATIONS` と
  `BLOCKED_UPLOAD_TYPES` を戻す

### 開発時のメモ

⚠ **5.38.0 を待たなかった理由は「上流が Security と言ったから」ではなく到達性。**
`verify_token_integrity!` は認証ではなく自己整合性検査なので、**無効トークンでも
`pre_upload` まで到達して libheif に届く**。2026-08-17 に同エンドポイントへ
無効トークンでの連打があった実績もある（32,247 req / pooza/chubo2#179）。
パッケージで塞ぐ道も無い（本番 1.22.2 / 修正は >= 1.23.4 / ports は 1.22.2_2 止まり）。

⚠ **5.38.0 を待たなかった理由は「上流が Security と言ったから」ではなく到達性。**
`verify_token_integrity!` は認証ではなく自己整合性検査なので、**無効トークンでも
`pre_upload` まで到達して libheif に届く**。2026-08-17 に同エンドポイントへ
無効トークンでの連打があった実績もある（32,247 req / pooza/chubo2#179）。
パッケージで塞ぐ道も無い（本番 1.22.2 / 修正は >= 1.23.4 / ports は 1.22.2_2 止まり）。

- **v4 へのバックポート**: [PR #4736](https://github.com/pooza/mulukhiya-toot-proxy/pull/4736)
  （`dev/4.42.2` → `v4`）。4.x の受け入れ基準 4 つを満たす
- **受け皿 #4734**: 弾いたことが利用者にも運用にも見えない（文面と件数の観測・周知の要否）
- ⚠⚠ **受け皿 #4737: v4 の CI は `bundle install` で死んでいて、半年ちかくテストが
  1 件も走っていない**（`Gemfile` の `ginseng-web` が消えた `branch: 'stable'` を指している）。
  ⚠ **`bundle install` は lock の revision で通るので、ローカルで回ることを CI の根拠にしない**
- ⚠ **デプロイ前に決めること**: この変更は**「今は無い壊れ」を作る**。いまは HEIC を上げても
  モロヘイヤが WebP にして通していたので利用者から見れば成功していた。塞ぐと
  **iPhone からの `.heic` 直上げが弾かれる**。⚠ 実際の HEIC トラフィック量は未計測
- ⚠ **vulcan（ダイスキー）も同じ経路。**`pipeline.base.pre_upload` を Misskey 側も継承しており、
  `MisskeyController` の `POST /api/v:version/media` も同じ `ImageFile` を通る。
  vulcan の libheif 版はユーザーが確認中（2026-09-16）
- **解除条件**: `libheif >= 1.23.4` が pkg / ports に来たら `VIPS_ALLOWED_OPERATIONS` へ戻す

### #4733 HEIF の取り込み停止 — 調査の結論（2026-09-16）

**Issue 本文の見立ては実装どおりだった。**入口は `pre_upload` と `pre_thumbnail` の 2 つで、
ハンドラは `image_format_convert` と `image_resize` の**両方**（`ImageResizeHandler#convertable?` も
`file.image?` を呼ぶ）。`MediaConvertHandler#handle_pre_upload` が `ImageFile.new(tempfile.path)` を
作り、`convertable?` → `file.image?` → `ImageFile#type` → `Vips::Image.new_from_file` で libheif に届く。
⚠ **`ImageFile` は `MediaFile#type`（Marcel のマジックバイト判定）を上書きしている**ので、
素性を見ないままいきなり vips に渡る。`Vips.block` はリポジトリに 1 行も無い。

調査で出た、実装するときに踏む穴:

- 🔴 **`Vips.block('VipsForeignLoadHeif', true)` だけでは塞がらない**（ローカル libvips 8.16.1 /
  ruby-vips 2.3.0 で実測）。libvips は heif ローダを止めると **magickload にフォールバック**し、
  ImageMagick の HEIC デリゲート＝**同じ libheif** に渡る
  （`magickload: Magick: … @ error/heic.c/ReadHEICImage/661`）。
  **許可リスト方式（`Vips.block('VipsForeign', true)` → 必要なものだけ `false`）でないと意味が無い**
- ⚠ **Mastodon 4.7.2 の `config/initializers/vips.rb` をそのまま写すと GIF が壊れる。**
  向こうの許可リストは saver に **cgif を入れていない**（`Nsgif` は loader のみ）。一方
  モロヘイヤの `ImageResizeHandler#convertable?` は `animated?` を除外しないので、
  **アニメ GIF をリサイズして `.gif` に書き戻す**。実測で `VipsForeignSave: … is not a known file format`
  になった。**要るのは Mastodon の 8 本 ＋ `VipsForeignSaveCgif`**
- 🔴 **`verify_token_integrity!` は認証ではない。**`Controller#token` は**リクエスト自身の
  `Authorization` ヘッダ**を読み、それを `sns.token` と突き合わせるだけの**自己整合性検査**
  （2025-10 のトークン汚染事故の再発検知）で、上流にトークンの有効性を問い合わせない。
  ⚠⚠ **つまり無効トークン・トークン無しでも `Event.new(:pre_upload).dispatch` まで到達し、
  libheif に届く。**実績もある — 2026-08-17 の Tencent ボット網が
  `POST /api/v1/media` へ**無効トークンでアップロードを連打**した（32,247 req・chubo2 #179）
- ⚠ **止めた後は「無音の素通し」になる。**`ImageFile#type` は `rescue return MIMEType::DEFAULT`
  なので、ブロック後は例外が握り潰されて `application/octet-stream` → `image?` が false →
  **ハンドラが黙って素通し**する。`errors.push` も `e.alert` も通らないので、ログにも Sentry にも
  1 行も出ない（#4549 と同型）。HEIC は変換されずそのまま上流へ行き、**Mastodon 4.7.2 が弾く**＝
  **利用者が見るエラー文面は Mastodon のもの**になる。モロヘイヤ側で文面を出すなら案 2 が要る
- 案 2 のマジックバイト判定は**自前で書かなくてよい**。Marcel 2.1.0 は
  `ftypheic` だけで `image/heic` を返す（実測）＝ `MediaFile#type` がすでにそれ
- **置き場所は `app/lib/mulukhiya.rb` 末尾の `Bundler.require` 後のブロック**
  （`setup_sidekiq` などが並ぶところ）。⚠ **ここは全エントリポイントとテストが通る**ので、
  #4687 の「起動時だけ走る initializer は CI 緑を根拠にできない」を回避できる。
  `app/initializer/*.rb`（config.ru / puma.rb / sidekiq.rb）に置くと踏む
- **未確認**: 本番の `local.yaml` で `image_format_convert` / `image_resize` が無効化されていないか（SSH が要る）

### ginseng-\* のピン判断（2026-09-16 の同期）

- **`ginseng-fediverse` v1.8.31 → v2.0.0 は ② 次のマイルストーンで取り込む（保留）。**
  中身は `escape_sigils` が `IDOLM@STER` → `IDOLM@ STER` のように**リンク化しない `@` / `#` まで
  壊していた**のを直したもので、モロヘイヤは `NowplayingHandler` で曲名・アルバム名・
  アーティスト名に `escape_toot` を通しているため**ナウプレの出力が直接良くなる**。
  ⚠ **保留の理由は pooza/ginseng-fediverse#276（`escape_sigils` が BINARY 文字列で落ちる・
  2.0.0 リリース前レビューの黄）が open のまま**だから。v2.0.1 を待つ。
  ⚠ 取り込むときは `test/unit/lib/string.rb` の `assert_equal('IDOLM@ STER', ...)` が
  **壊れた側を期待値に固定している**ので、必ず一緒に直す（上げるだけだと赤になる）
- **`ginseng-web` v2.0.0 → v3.0.0 は取り込める。**Dependabot PR #4732 が open で CI は両系 SUCCESS、
  移管された 5 本（`puma` / `rack` / `rack-session` / `sinatra` / `tilt`）は #4679 で
  `Gemfile` に宣言済み。⚠ 2026-09-10 時点の「意図して保留」はもう成り立たない

## リリース済み: 5.37.0（2026-09-10）

**本番デプロイ: 4 台完了**（2026-09-10 23:41〜、shallu → zugoga → gomander → vulcan の順。
全台 version 5.37.0 / health 200（全項目 OK）/ `yjit_enabled: true` / Ruby 4.0.6 据え置き / monit OK）。
`main` の `770e9853` / [v5.37.0](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.37.0)。

### 本番デプロイで見たこと

- **rc.d（#4478）を FreeBSD 3 台へ配布**。現行の 9 本は 5.36.0 の配布物と同一だったので上書き。
  **3 サービスの再起動を 1 本の SSH で流して 43〜64 秒で戻った**（従来は fd を切らないと戻らなかった）。
  `service mulukhiya-* status` が動き、**puma の起動出力が `/var/log/mulukhiya-toot-proxy.log` に届く**ようになった
- 🔴 **zugoga / gomander で `rake config:lint` が失敗** → #4728（上の 5.38.0 参照）。⚠ デプロイ手順の
  `rake config:lint | tail -1` は**失敗しても次へ進む**ので、出力の最終行が `config: OK` かを目で見ること
- ⚠ **再起動の直後はカスタムフィードが 0 件で返る**。描画キャッシュが無く、sidekiq の初回更新
  （5 分周期）を待つ必要がある。**再起動直後の 0 件を退行と読まない**（今回それで一度疑った）
- ⚠ **zugoga の `dqdai-vjump` は 0 件が正常**（スクレイパー自体が `[]` を返す＝上流側。リリースと無関係）

### 開発時のメモ

**2026-09-08 に 5.36.0 を出荷した直後の状態。**
[マイルストーン 5.37.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/635) 作成済み・**14 件 / 重み 25**（⚠ 2026-09-10 に #4699 を外して **13 件 / 重み 24**）。
`config/application.yaml` は 5.37.0 へバンプ済み。

⚠ **消化を目的にした回**（2026-09-08 のユーザーとの整理）。テーマで選ばず、**年齢と重みで選んだ**。
「リリース運用 → リリース前レビュー → 消化を目的にしたマイルストーン」を参照。

⚠⚠ **ただし「消化だけの回」にはしない**（2026-09-09 のユーザー指示）。
**「不具合修正だけだとモチベーションを持てないので、何かしらは含めてほしい」。**
消化が目的の回でも、**機能が前へ進む Issue を最低 1 件は入れる。**
この回は **#4639（メディアカタログの点灯）** がそれにあたる。

**棚の実測（2026-09-08・サイズを全件へ付与した後）**: `on-hold` 8 件を除いて
**`size:S` 12 / `size:M` 23 / `size:L` 5 ＝ 重み 121 ＝ 約 5.4 マイルストーン分**。

| 日数 | Issue | 重み | 主眼 |
| ---: | --- | ---: | --- |
| 83 | #4414 | 3 | Spotify OAuth に `state`(CSRF) を追加 |
| 77 | #4428 | 3 | harness で webhook 投稿経路をインプロセス検証 |
| 48 | #4478 | 1 | rc スクリプトが SSH 越しの restart で戻ってこない |
| 35 | #4520 | 1 | 404 が `not_found` に body を差し替えられる |
| 25 | #4586 | 1 | Listener の `root_cert_file` が `SSL_CERT_FILE` にフォールバック |
| 24 | #4593 | 1 | HTTP タイムアウト。⚠ **下記のとおり実質着地済みの可能性** |
| 22 | #4597 | 3 | schema の `format` が 1 つも検証していない |
| 22 | #4596 | 1 | config 検証の `strict` が構造的に発火しない |
| 1 | #4699 | 1 | json 3.0 の移行（`~> 2.21` の上限を外す） |
| 1 | #4696 | 1 | ffmpeg の内側 Timeout が構造的に発火しない |
| 1 | #4694 | 3 | webhook 応答の穴 4 件 |
| 1 | #4693 | 3 | `report_error` の alert 過不足 3 系統 |
| 1 | #4689 | 1 | 辞書ソースの間欠 404 を再送する |
| 18 | **#4639** | 3 | 🎯 **メディアカタログ Gate 2 の overlay flip を zugoga で実施**（2026-09-09 追加） |

#### 進捗（2026-09-10 時点）

⚠⚠ **実装はすべて着地した（PR #4703〜#4717・open PR 0 本）。**残るのは
**#4639 の手順 4・5（zugoga の flip と 24 時間観測）だけで、これは 5.37.0 の本番
デプロイ後に回す**（下の「#4639 の手順 3」参照）。#4699 は調査と前提の観測性までで、
版上げ本体は harness ＋ステージング実走待ち（Issue は open）。

| Issue | PR | 状態 |
| --- | --- | --- |
| 手順 12 の掃除 | #4703 | ✅ マージ |
| #4596 config の strict | #4704 | ✅ マージ・⚠ **ステージング再起動での確認待ち** |
| #4586 `root_cert_file` | #4705 | ✅ マージ・⚠ **根は pooza/ginseng-core#512** |
| #4696 ffmpeg の締切 | #4706 | ✅ マージ |
| #4520 404 のボディ | #4707 | ✅ マージ |
| #4699 の前提（body 解釈失敗の観測性） | #4708 | ✅ マージ・⚠ **版上げは 5.37.0 から外した**（下の「json 3.0 は生成側でも」） |
| #4478 rc.d の restart | #4709 | ✅ マージ・⚠ **実機への配布待ち** |
| #4689 辞書の 404 再送 | #4710 | ✅ マージ |
| #4597 schema の format | #4711 | ✅ マージ |
| #4693 `report_error` の過不足 | #4712 | ✅ マージ |
| #4694 webhook 応答の穴 | #4713 | ✅ マージ |
| #4414 Spotify の state | #4714 | ✅ マージ・⚠ **capsicum#737 へ申し送り済み**（`oauth_uri` に Bearer が要るようになった） |
| #4428 harness で webhook 検証 | #4715 | ✅ マージ・harness 側は pooza/chubo2#232 |
| #4639 手順 3 で見つけた `/feed/media` の不具合 | #4717 | ✅ マージ |
| #4702 dependabot の受け皿（マイルストーン外） | #4716 | ✅ マージ・⚠ **効くのは `main` に入ってから** |
| リリース前レビューの赤（alert のデッドマン） | #4719 | ✅ マージ（下の「リリース前レビュー」参照） |
| リリース前レビューの docs の齟齬 | #4720 | ✅ マージ |

##### 🔴 #4639 の手順 3（dev26 で flip）で眠っていた不具合が出た

flip すると `/feed/media` の全 item から **`<pubDate>` が消えていた**。`feed_entry` が
`created_at:` を返し、ginseng-web の RSS 生成は**キーをすべて item のセッターとして送る**ので、
`created_at=` で例外になって後ろの `date` が捨てられる。⚠ **レスポンスは 200 のまま**
（item 単位で rescue される）。media_catalog は 5.23.0 から既定で無効だったので本番で誰も
踏まなかった。⚠⚠ **このまま zugoga で flip していたら、リクエストごと × item ごとに syslog が
1 行ずつ増えた**（#4549 の「日 2 万行」と同型）。→ PR #4717。

⚠ **手順 4（zugoga の flip）は #4717 が本番に入るまで進めない。**dev26 は flip したまま
（`config/local.yaml.bak-4639` にバックアップ）。

##### ⚠ `.github/dependabot.yml` は `main` のものが読まれる

`target-branch: develop` は「PR をどこへ出すか」で、**設定の読み先ではない**。#4716 の
PR 本文で逆のことを書いてしまい、#4702 で訂正した。**リリースまで version update は出ない。**

⚠ **`Closes #NNNN` は効かない。**PR の宛先が `develop` で、**GitHub が自動クローズするのは
既定ブランチ（`main`）へマージされたときだけ**。マイルストーンの Issue はリリースまで open
のまま残るのが正常で、追いかけ直さないこと。

##### 🔴 この回で Codex が出した P1 / P2 は 7 件とも実質的だった

⚠ **とくに 3 件は、こちらのテストが false negative だった**ものを突いている:

1. **PR #4708 P1** — 例外メッセージが本文を反響しうる。⚠ こちらのテストは `,,` を
   使っていたので**反響部分が記号だけになり素通り**していた
2. **PR #4713 P1** — `drain` を `ensure` へ移しただけでは、**取り出し済みで処理中の
   添付が拾えない**（`Thread#kill` は `rescue => e` を通さない）。⚠⚠ **添付 1 枚 ＝
   ワーカー 1 本という最も普通の形で、修正が何も残さない**状態だった
3. **PR #4711 P1** — 検証を `Mulukhiya.validate_config` にだけ足すと、
   🔴 **`rake config:lint` が「起動前チェック」として設定されているのに
   `config: OK` を返して exit 0** する

⚠ ただし **PR #4710 の P1 は半分だけ正しかった**（pinning のすり抜けは実在したが、
「無限に再送しうる」は `repeat` の `cnt < retry_limit` があるので成り立たない）。
**指摘も実機・実装で裏を取る。**

##### ⚠⚠ `JSON.parse` は json gem のものではない（2026-09-09 判明）

```
JSON.parse    → yajl-ruby-1.4.3/lib/yajl/json_gem/parsing.rb
JSON.generate → yajl-ruby-1.4.3/lib/yajl/json_gem/encoding.rb
```

**`ginseng-core` が引く yajl-ruby の `yajl/json_gem` が差し替えている。**
⚠ `Gemfile` にも `Gemfile.lock` の直接依存にも `yajl-ruby` は現れない。
**json 3.0 の既定変更（重複キーの拒否など）は `JSON.parse` に届かない**ので、
#4699 の見立てはこれを前提に描き直した。⚠ `obj.to_json` は json gem のまま。

⚠ **アプリの runtime で測ること。**`bundle exec ruby -rjson -e ...`（アプリを
読み込まない素の環境）で測って一度誤った。

##### 🔴 訂正（2026-09-10・リリース前レビューで発覚）: Yajl も入力を反響する

PR #4708 / #4699 / コード内コメントで「**アプリ内の Yajl は `lexical error: invalid char in
json text.` としか言わない（入力を反響しない）**」と書いたが、**誤り。**Yajl のメッセージは
**3 行**で、**2 行目に入力がそのまま入る**:

```
0: "lexical error: invalid char in json text.\n"
1: "   {\"status\": \xE7\xA7\x98\xE5\xAF\x86\xE3\x81\xAE\xE6\x9C\xAC\xE6\x96\x87}\n"   ← 本文
2: "   (right here) ------^\n"
```

⚠⚠ **誤った原因は 2 つ重なっていた。**
1. プローブの出力を `grep` で 1 行目だけに絞っていた
2. メッセージが **ASCII-8BIT** なので、`inspect` すると日本語が `\xE7\xA7\x98…` に
   エスケープされ、**日本語の正規表現に一致しない**。`test_log_does_not_carry_the_body` は
   これで**本文が漏れていても素通りする** false negative になっている（掃除 PR で直す）

⚠ **実害は無い。**#4708 は Codex の P1 を受けて**ログに `message` をそもそも載せない**形に
してあるので、Yajl が反響しても外へは出ない。**むしろ #4708 の判断が必要だった裏付け**。
⚠ **エンコーディングが BINARY の文字列を、UTF-8 の正規表現で「含まない」と判定しないこと。**

##### 🔴 json 3.0 は生成側でも重複キーを拒否する — #4699 を 5.37.0 から外した（2026-09-10）

```
# json 3.0.2
{a: 1, "a" => 2}.to_json   #=> JSON::GeneratorError: detected duplicate key "a"
# json 2.21.2（現行）: {"a":1,"a":2}。警告は -W:deprecated のときだけ
```

⚠⚠ **`JSON.parse` 系は Yajl なので届かないが、`to_json` は json gem のまま**なので、シンボルと
文字列で同名のキーが混ざったハッシュを出した瞬間に例外になる。**現行 2.21 は deprecation 警告が
既定で無効なので、本番で起きているかのデータが無い。**上流も 3 日で 3 回リリース（3.0.1 は削除した
API を戻した）。→ **ステージングで `RUBYOPT=-W:deprecated` を回して `detected duplicate key` を
数えてから上げる**（手順は #4699 のコメント）。⚠ **急がないという意味で外したのではない。**

#### リリース前レビュー（5 観点）の結果（2026-09-10）

| 観点 | 赤 | 黄 | 緑 |
| --- | ---: | ---: | ---: |
| セキュリティ | 0 | 0 | 3（＋差分外の参考 3） |
| API 契約 | 0 | 2 | 3 |
| 並行性・ライフサイクル | 0 | 4 | 2（＋差分外の参考 3） |
| エラー処理・観測性 | 0 | 2 | 5 |
| スタイル・規約 | 0 | 1 | 13 |

⚠⚠ **各観点は赤 0 だったが、合わせると赤が 1 件あった。**`throttled_alert`（#4693 / PR #4712）が
「KEYS を撃つ」（並行性・観測性・API 契約の 3 観点が別々に指摘）と「書けない Redis では
再送の sleep ＋全ルートの alert が黙る（`/health` は OK のまま）」（観測性が実測）を
**同時に持っていた**。→ **PR #4719 でマージ済み**（`SET NX EX` 1 発・失敗時はプロセス内の
抑止へ倒す）。⚠ **観点ごとの深刻度をそのまま並べず、同じ場所への指摘は束ねて読み直す。**

**中以上は Issue にした**（マイルストーン外・引き金つき）:

| Issue | 中身 |
| --- | --- |
| #4721 | webhook のタイムアウト経路の残り（手を付けていない添付を「上限超過」と誤報告 / 動画変換の締切がネストで引き継がれない）。⚠ `event.rb` の「何段ネストしても一意」は誤り |
| #4722 | メディア変換の残り（ffmpeg の内側 Timeout で alert が動画ごと / 音声変換・ffprobe が締切を見ない / 出力先の同名競合） |
| #4723 | webhook `/admin` の alert 洪水 / `client_message` を許可リストに |
| #4724 | OAuth state の取り出し失敗が 403 に化けて無音 / error ブロックの非 Ginseng 分岐 |
| #4725 | 404 で Content-Type と本文が食い違う（既存） |
| #4726 | `/oauth/callback` のログイン CSRF（**要確認**・security） |
| #4727 | 管理画面から再起動した puma の stderr が `/dev/null` |

⚠ **yajl-ruby の件（`JSON.parse` の差し替え・入力の反響）はユーザーが起票する**（2026-09-10 明示）。
こちらから起票しない。

**極小は手順 12 の掃除 PR へ**（リリース後。⚠ 先送りではなく、ここが受け皿）→ **PR #4730 で全件**:

- `/ffmpeg/timeout` を schema に宣言し、0 以下を弾く（0 で `Timeout.timeout(0)`＝無制限になる）。コメントの「ハンドラの外だけ」も直す
- webhook `/:digest` の rescue が `{error: e.message}` を返す（DB 障害中は `PG::ConnectionBad` の接続先が認証なしで返る）
- `media_convert_handler.rb` の `errors.push` を `e.alert` の前へ（#4722 の一部）
- PKCE の callback で `code_verifier` を必須にする（#4726 の一部）
- json 3.0 のコメント（`controller.rb` / `unparsable_body.rb`）を Yajl の実態へ。`test_duplicate_key_body_reaches_the_same_path` の `<= 1` は 0 件でも通る
- `test_log_does_not_carry_the_body` の false negative（BINARY エンコーディング）を ASCII 部分で判定する形へ
- NeverSilent の配線そのものを通すテスト（`verify_token_integrity!` / `encrypt_token!`）
- `AuthError` を 401 と書いているコメント 2 か所（実際は 403）
- コメントとメソッドの割り込み（`test_case.rb` の `invalidate_shared_caches`、`spotify_user_service` テストの `account_double`）
- `SpotifyUserService#initialize` のコメント（`oauth_uri` はアカウント必須になった）、`create_state` / `account_id` / `verify_state!` を private へ
- `spotify_auth_contract.rb` の `pooza/capsicum#570` → `#737`
- 弱いアサーション: `webhook_inprocess` の 404 は `error` キーまで、`listener_root_cert` の blank は error ログが出ないことまで見る
- schema の `pattern` の `^` / `$` → `\A` / `\z`（4 か所）
- `test.yml` の「実インスタンス」→「実サーバー」
- rc.d の status コメント「`start` 自身が fork する」（fork するのは `restart` だけ）
- `.bundler-audit.yml` の Sinatra ReDoS 除外（前提の 4.1.1 固定はもう無い）
- `oauth_state_storage.rb` の「本番 3 台」→ 4 台（vulcan も Redis 8.0.5 で GETDEL が通る）
- `event.rb` の「何段ネストしても一意」を #4721 への参照に置き換える
- 抑止した log 行に `origin` を足す → ⚠ **PR #4719 で入れた**（ここでは不要）

#### 🎯 #4639 — この回の「機能が前へ進む」枠（2026-09-09 追加）

⚠ **年齢・重みでは選ばれない枠。**上記のとおりユーザーの明示指示で入れている。

**#4393 の LATERAL merge が着地済み（26,415ms → 56.7ms）**なので、残るのは
**overlay を立てて実際に点けること**だけ。rollback の信号も **#4618 の `/health` 拡張が
5.36.0 で本番に乗った**ところで揃っている（`postgres.pool.waiting` / pgbouncer ブロック）。
`total_wait_time_us` の起点は「本番 4 台へのデプロイ（2026-09-08・5.36.0）」の節にある。

- ⚠ **手順 3（dev26）は性能検証ではない。**壊れていないことだけを見る
- ⚠ **`/health` は Puma 1 プロセスの Sequel プールしか見ていない。**2026-05-19 に枯れたのは
  **pgbouncer**（[[project_incident-2026-05-19-feed-media-pool]]）。判定は pgbouncer 側の
  `cl_waiting` を主に取る
- ⚠ **後続は #4352（shallu / gomander への横展開）だが、24 時間観測が前提**なので
  同じマイルストーンには入れない（2026-09-09 の判断）

#### ⚠ #4593 は実質着地している（2026-09-08 の棚卸しで実測）

起票時の主張は「**`/http/timeout/seconds` が config に無く、`Ginseng::HTTP` も `get`/`post` に
`timeout:` を渡していない。両側とも未設定で実効は Net::ReadTimeout 既定の 60 秒**」だったが、
**どちらも解消している。**

- `config/application.yaml` に `/http/timeout/seconds: 30` が入っている
- **pooza/ginseng-core#514 は closed** で、`request` / `request_with_body` が
  `options[:timeout] ||= timeout` を渡すようになっている
- **実測**: `Mulukhiya::HTTP.new.timeout == 30`、かつ HTTParty へ**実際に `timeout=30` が渡る**
  （`HTTParty.get` を差し替えて観測）
- 切れたときの振る舞いも「黙って死ぬ」形ではない。`Net::ReadTimeout` は `repeat` が
  `log_retry_error` を出してから `GatewayError` に包んで投げる

⚠ **残っているのは「30 という値を投稿経路の実測から決めたか」だけ。**既定の 60 秒より短いので
改善ではあるが、測って決めた記録は無い。⚠⚠ **クローズしてよいかはユーザーに確認する**
（[[feedback_defer-requires-followup-issue]]「元要件を先送りする時は受け皿を起票するまでクローズ不可・クローズ前に確認」）。

#### 小粒の掃除（手順 12）— ✅ 着地（2026-09-09）

**#4698 から外した 5 件**を 1 PR で落とした。⚠ **動作を変えない・既存テストで担保される・lint 緑**のものだけ。

| | 対象 | 結果 |
| --- | --- | --- |
| 1 | `model/attachment_methods.rb` — `"\#{self}.catalog_cursor_key"` の補間がエスケープされ literal で出る | ✅ 修正（**1 文字**） |
| 2 | `dbms/postgres.rb` — `return` に多行チェイン ＋ 到達しない `\|\| pool` | ✅ 修正（一時変数に割って 1 行 return・`\|\| pool` を削除） |
| 3 | `test/unit/dbms/pgbouncer.rb` — 見栄えのための桁揃え 4 行 | ⚠ **既に無かった**（`459cfa75` で解消済み）。着手前に実測すること |
| 4 | `webhook.rb` — `extend LogScrubber` が死にコード | 🔴 **誤り。取り下げた**（下記） |
| 5 | `test/unit/daemon/sidekiq_daemon.rb` — クラス名 `SudekiqDaemonTest` の綴り | ✅ 修正 |

あわせて ① として「起票しない」と決めていた `TaggingDictionary.invalidate_cache` の `KEYS` は、
**該当箇所へコメント**を残して終わりにした。⚠ 起票時の「呼び出し元はテストと **rake**」は不正確で、
**実際の呼び出し元はテストだけ**（`TestCase.invalidate_shared_caches` と辞書キャッシュのテスト 3 本）。
`app/task/mulukhiya/tagging.rb` が叩いているのは `TaggingDictionaryUpdateWorker` で、これとは別物。

##### 🔴 4 は死にコードではなかった — テストが根拠付きで依存していた

`Webhook` の `extend LogScrubber` は、導入時の呼び出し元（`self.create`）こそ #4657 で消えているが、
**`test/unit/controller/log_scrub_path.rb` の `test_webhook_class_scrubs_digest` が
`Webhook.scrub_log_digest` を直接叩いている。**しかもそのテストには

> ⚠ **クラスメソッドからも引ける**ことを押さえる。digest をログへ出す経路がクラス側に生えたときに、素の値が漏れないため。

という**意図の明記**がある。⚠⚠ **「呼び出し元が消えた」だけで死にコードと判定してはいけない。**
`extend` / `include` は**能力を生やす**ので、消費者はクラス本体の外（テスト・将来の経路）にいる。
今回は `grep -rn "Webhook\.scrub"` を repo 全体へ打って初めて見つかった。

取り下げの代わりに、**stale だったコメントのほうを直した**（`self.create` を根拠として挙げていたので、
読んだ人が同じ誤判定を繰り返す形になっていた）。

## リリース済み: 5.36.0（2026-09-08）

**スコープ確定（2026-08-27）。**[マイルストーン 5.36.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/634)
作成済み・`config/application.yaml` は 5.36.0 へバンプ済み（`dbc4cd9d`）。
**2026-09-06 時点で 13 件（closed 6 / open 7）**。#4675 / #4663 / #4680 / #4682 が後から加わっている。
⚠⚠ **09-06 夜に 6 本をマージし、実装は全件着地した**（#4673 / #4676 / #4674 /
#4683 / #4684 / #4686）。⚠⚠ **2026-09-07 のステージング検証で #4687（sidekiq が
起動しない）が出て、PR #4688 で是正した**（下の専用節）。**ステージング 4 台は
`a74605cb`＝ 5.36.0 で緑。**
⚠⚠ **2026-09-08 に #4659 / #4675 をクローズし、マイルストーンの Issue は全件 closed**
（残るのはリリース PR #4661 だけ）。**未着手だった残件は #4689 / #4690 へ切り出した**（下の専用節）。

| Issue | 主眼 | 状態 |
| --- | --- | --- |
| #4654 (M) | 最上位 `error` ブロックと読み系 rescue が `report_error` に寄っていない（**4 系統目**・約 25 箇所） | ✅ **着地（2026-08-28）**・PR #4670・**57 箇所** |
| #4655 (S) | webhook digest がリクエストパスとして毎回 syslog に平文で残る | ✅ **着地（2026-08-28）**・PR #4664 / #4666 / #4668 |
| #4656 (S) | `api.md` の追随漏れ 4 件（`media_update` は 404 にならない / 502 の新パターン ほか） | ✅ **着地（2026-08-28）**・PR #4665 / #4667 / #4669 |
| #4657 (M) | 構造改善 6 件（`paired` の 429/401 / エラー型の複写 / `catalog_offset` の複写 ほか） | ✅ **6 件とも着地（2026-09-06）**・3/4/5 は PR #4672 / 1/2/6 は PR #4673（`0b427070`）。⚠ **Issue は open のまま**（モンキーテスト可なのでステージング検証まで持つ） |
| #4649 (M) | webhook で落ちた添付を送信側へ返す（#4633 の残り） | ✅ **着地（2026-09-06）**・PR #4684（`b70b6e5e`）。⚠ **Issue は open**（モンキーテスト可） |
| #4682 (S) | `Handler#summary` が `result` を破壊し、syslog にエラーが二重で出る | ✅ **着地（2026-09-06）**・PR #4683（`ad77ca9c`）。#4649 の前提として切り出した |
| #4658 (bug) | shallu の related 辞書 2 本が **Rhino ランタイム廃止**で死亡（V8 へ移行 + 再デプロイ） | ✅ **クローズ（2026-09-07）**。実機は 08-30 に決着（復活させず「汎用」辞書へ置き換え）。⚠ 後片付けで `/usr/local/etc` 側の残骸が出た（下の節） |
| #4659 (bug) | 辞書ソースの上流 GAS が**間欠 404** を返し、痩せた辞書でキャッシュを上書きしている | ✅ **② が着地（2026-09-06）**・PR #4686（`6a2f5e5e`）。**クローズ（2026-09-08）**・⚠ ①→#4689 / ③→#4690 へ切り出し |
| #4675 (bug/S) | monit と rc.d の boot 競合で sidekiq が二重起動する（2026-08-30 追加） | 保険 pkill は ✅ **着地（2026-09-06）**・PR #4676（`ca9311fb`）。start 同士のレースは ginseng-core 1.23.7 の `O_EXCL` で閉じた（`d417f724`）。**クローズ（2026-09-08）**・⚠ 起動順は pooza/chubo-core#37 |
| #4618 (M) | `/health` のプール指標が pgbouncer と Sidekiq 側の逼迫を取りこぼす（#4639 の rollback 信号） | ✅ **着地（2026-08-28）**・P1 は PR #4671 / P2 は PR #4660 |
| #4663 (M) | rack / sinatra の版の制約を、検証できる側（モロヘイヤ）へ移す | ✅ **着地（2026-09-06）**・PR #4679。⚠ **③（同時アクセスの回帰テスト）は #4678 へ切り出し** |
| #4680 (S) | 宣言追加で `Bundler.require` が sinatra classic まで読むようになった | ✅ **着地（2026-09-06）**・PR #4681。#4663 の退行 |
| #4687 (S) | 🔴 **sidekiq が起動しない**（`Sidekiq::Config` に `timeout=` は無い） | ✅ **着地（2026-09-07）**・PR #4688（`a74605cb`）。**#4676 の退行**・ステージング検証で発覚 |

### 本番 4 台へのデプロイ（2026-09-08・5.36.0）

**`main` の `5eb9d8a14` で 4 台とも 5.36.0 / health 200。**順序は shallu（カナリア）→ zugoga → vulcan → gomander。

| | HEAD | health | 応答 | pgbouncer | monit |
| --- | --- | --- | --- | --- | --- |
| shallu 美食丼 | `5eb9d8a14` | 200 | 0.041s | `cl_waiting: 0` / `clients_used: 11` | OK |
| zugoga デルムリン丼 | `5eb9d8a14` | 200 | 0.016s | `cl_waiting: 0` / `clients_used: 8` | OK |
| gomander キュアスタ！ | `5eb9d8a14` | 200 | 0.044s | `cl_waiting: 0` / `clients_used: 13` | OK |
| vulcan ダイスキー | `5eb9d8a14` | 200 | 0.011s | （なし・5432 直結） | （systemd） |

⚠ **#4691 の期限付き `probe` が本番で初めて経路に乗った。**ステージングは 5432 直結で `Pgbouncer.enable?` が
false のため 1 行も走っていなかった。**本番 3 台とも `pgbouncer` ブロックが出て、`/health` は 0.02〜0.04 秒で返る。**
`total_wait_time_us` の初期値は shallu 724,185,219 / zugoga 17,192,783 / gomander 1,790,024（#4639 の flip で差分を取るときの起点）。

#### 🔴 rc.d が本番で 6 ヶ月ぶん乖離していた

**配り直す前に実機と差分を取ったのが正解だった**（[[project_lbock-not-chubo2-managed]] の型）。

| | 実機の mtime | 5.35.0 サンプルとの差 |
| --- | --- | --- |
| shallu | **2026-03-03** | `REQUIRE: LOGIN redis` の `redis` が無い |
| zugoga | **2026-03-02** | 上記に加え ⚠⚠ **`export LANG=ja_JP.UTF-8` / `LC_ALL` が無い**・stop に `pkill` と `sleep` が無い |
| gomander | 2026-07-28 | 差分なし（移行時に配り直したため） |

⚠ **乖離はすべて「古いまま」で、残すべきローカル設定は 1 つも無かった**ので上書きでよかった。
⚠ **`cat sample > 対象` で書いた**（`mv` はモードと所有者を壊す・#4658 の後片付けで踏んだ教訓）。

#### ⚠ デプロイ中の一過性エラー 2 種（gomander）— どちらも残っていない

1. **`CustomFeed command failed ... Could not find marcel-2.1.0, ... (Bundler::GemNotFound)`**（14:43:09）
   — ⚠⚠ **`git pull`（新しい `Gemfile.lock`）から `bundle install` 完了までの窓**で、
   **旧 sidekiq が spawn した `bin/toei.rb` が新しい lock を読んでしまう**ため。
   ⚠ **カスタムフィードは別プロセスで走る**（[[project_mulukhiya-git-external-files]]）ので、
   常駐の再起動では防げない。**次回は `git pull` の前に sidekiq を止める**と窓が消える。
   デプロイ後に `bundle exec ruby bin/toei.rb` を実走して **rc=0・12 エントリを取得**を確認済み
2. **nginx `connect() to 127.0.0.1:3008 failed (61: Connection refused)`**（14:43:18-20）
   — puma の再起動窓。⚠ **実ユーザーの要求が数秒ぶんエラーになる**が、再起動方式である以上は避けられない

⚠ **zugoga / vulcan の `Bad response 403`（GAS の `?action=pron` への HEAD）は既知で無害。**
GAS が HEAD プリフライトに対応していないだけで、後続の GET は成功している。**障害と読まないこと。**

#### 辞書は健全

デプロイ直後の `tagging dictionary refreshed` で **gomander `entries: 3960` / `empty_sources: 0`**
（健全値 3957 前後）、zugoga / vulcan とも `1824` / `empty_sources: 0`。

⚠ **#4659 の ② の効き（`substituted_sources` が 0 より大きい回）はまだ観測できていない。**
🔴 **入れた直後は last-good が空**なので、しばらくは `tagging dictionary retained` のほうが先に出る。

### #4659 / #4675 の残件を切り出してクローズした（2026-09-08）

**5.36.0 のマイルストーンに残っていた 2 件を、未着手分に受け皿を作ったうえでクローズした。**
これでマイルストーンの Issue は全件 closed（残るのはリリース PR #4661 だけ）。

| 元 | 着地した分 | 未着手だった分 | 切り出し先 |
| --- | --- | --- | --- |
| #4659 | ②（ソース単位の last-good で埋める・PR #4686） | ① 取得のリトライ / ③ 上流の呼び出し回数を減らす | **#4689** / **#4690** |
| #4675 | 保険 pkill（PR #4676）・start 同士のレース（ginseng-core 1.23.7・`d417f724`） | monit × rc.d の起動順 | **pooza/chubo-core#37**（既存・モロヘイヤの持ち物ではない） |

⚠⚠ **#4659 が ① の前提として書いていた「`ginseng-core` の `retry.limit` が効いていない」は誤りだった。**
`Ginseng::HTTP#initialize` は `/http/retry/limit`（= 3）を読んでいて**届いている**。再送されないのは
**404 が `retryable?` を通らない**ためで、`RETRYABLE_STATUSES = [408, 425, 429]` と `status >= 500` しか
再送対象にしない。⚠ **これは上流の意図した設計**（恒久失敗を再送しない）で、404 が一時的なのは
GAS という相手の事情。**ginseng-core を変えにいくのではなく、辞書取得の経路だけ `retryable?` を
override する**（#4689）。

🔴 あわせて `app/lib/mulukhiya/remote_dictionary.rb` の private `retry_limit`
（`config['/http/retry/limit'] rescue 5`）が**どこからも呼ばれていない死にコード**だと分かった。
⚠ `rescue 5` という別の既定値を持つので「辞書だけ 5 回再送している」ように読める。#4689 で始末する。

⚠ **#4689（再送でリクエストが増える）と #4690（減らす）は逆方向に効く。**片方だけ入れて
総リクエスト数を見ないと、間欠 404 の原因と見ている GAS のレート制限をこちらから悪化させうる。

（`StartupNotificationWorker` の二重化検知は**見送り**。2 本目が `already running` で落ちるように
なった以上、起票当時より価値が下がっている）

### ⚠ 本番デプロイ時に見ること（5.36.0）

Issue を開けたままにする理由にはしないが、デプロイの場で 1 度ずつ確かめる。

- **#4675 由来** — `sidekiq_daemon.rb start` の二重実行が「1 本目だけ起動 ＋ 2 本目が `already running`」になること
- **#4659 由来** — syslog の `substituted_sources` に 0 より大きい回が出ること（＝従来なら痩せていた回）。
  🔴 **入れた直後は last-good が空**なので、しばらくは `tagging dictionary retained` のほうが先に出る

### #4658 をクローズ — 後片付けで `/usr/local/etc` の残骸が出た（2026-09-07）

**shallu の実機は 08-30 に決着していた**（Rhino で死んだ 2 本を復活させず
`mstdn.b-shock.org/api/dic/v1/common.json` へ置き換え）。本日の実測で
`sources: 2 / empty_sources: 0 / entries: 88`、Sentry 2Q も 09-06 04:09 JST 以降は静穏。

🔴 **ただし `/usr/local/etc/mulukhiya-toot-proxy/local.yaml`（mtime 2026-08-02）に
死んだ 2 本がそのまま残っていた。**

⚠⚠ **`Ginseng::Config#load` は basename ごとに最初に見つけたディレクトリが総取りする**
（`next if @raw.key?(key)`）。探索順は `<repo>/config` → `/usr/local/etc/<pkg>` → `/etc/<pkg>` なので、
**リポジトリ内に `local.yaml` があると `/usr/local/etc` 側は 1 バイトも読まれない**（マージもされない）。
つまり無害だが、⚠ **`config/local.yaml` は gitignore（`config/.gitignore` の `local.*`）なので、
クローンし直すと死んだ設定が復活する**形だった。[[project_latent-landmine-fires-on-next-restart]] と同型。

**原因は 2026-08-23 の `capabilities.media_update` 追加。**当時 `config/local.yaml` は
`/usr/local/etc/...` へのシンボリックリンクだったが、**`awk` の出力を一時ファイルへ書いて `mv`
したのでリンクが実ファイルに置き換わった**。以後の編集は repo 側にしか効かず、
**本番 3 台とも `/usr/local/etc` 側が `media_update` を欠いたまま**だった。

⚠⚠ **設定ファイルを「一時ファイル + `mv`」で書き換えないこと。**`cat tmp > 対象` のように
**対象のファイルへ直接書き込む**形にすればリンクも所有者もモードも保たれる。

**是正**: shallu / zugoga / gomander の 3 台とも `/usr/local/etc` 側を有効 config と同一に揃え、
陳腐化した `.bak` を削除（所有者・モードは保持。gomander の 640 も維持）。本番 4 台とも health 200。

⚠ **shallu の `local.yaml.bak`（2026-02-22）は Spotify / Annict の client id・secret を持っていた**が、
**現行 config の `service/` 配下に同じ値があること**をハッシュ照合で確かめてから消した。
⚠ **旧レイアウトはトップレベルの `spotify/` / `annict/`** なので、**キー名だけ比べると
「現行に無いキー」に見える**（消す前に値で確かめること）。

正本は chubo2 `docs/infra-history.md` の 2026-09-07 の節と `docs/infra-mastodon.md`
「config/local.yaml の編集について」。**どちらに 1 本化するかは pooza/chubo2#224 で決める。**

### ステージング 4 台へのデプロイ（2026-09-07・5.36.0）と #4687（2026-09-07）

**dev24-27 のすべてを develop `a74605cb`（5.36.0）へ揃えた。**

| | HEAD | health | version | `capabilities.media_update` |
| --- | --- | --- | --- | --- |
| dev24 美食丼 | `a74605cb` | 200（全項目 OK） | 5.36.0 | true |
| dev25 キュアスタ！ | `a74605cb` | 200（全項目 OK） | 5.36.0 | true |
| dev26 デルムリン丼 | `a74605cb` | 200（全項目 OK） | 5.36.0 | true |
| dev27 ダイスキー | `a74605cb` | 200（全項目 OK） | 5.36.0 | **キー自体が無い**（Misskey・仕様どおり） |

⚠ **rc.d の 3 本を配り直した**（dev24-26）。#4676 が `config/sample/freebsd/mulukhiya-*` を
書き換えているので、**このリリースは rc.d 更新が要る回**。dev27（Ubuntu・systemd）は
ユニットに変更が無いので配り直し不要。

⚠ **`bundle install` は落とせない回だった**（`Gemfile` / `Gemfile.lock` が動いている ＝
ginseng-core 1.23.7 / ginseng-style 1.1.12 / rack・sinatra の宣言）。

#### 🔴 sidekiq が起動しなかった — `Sidekiq::Config` に `timeout=` は無い（#4687 / PR #4688）

**dev24 に入れた瞬間に sidekiq が起動しなくなった。**`/mulukhiya/api/health` が
`sidekiq: NG` の 503 を返し続け、**monit が 3 サイクルで 3 サービスの再起動を撃つ
ループ**に入った（puma が繰り返し起動し直される）。

```
$ bundle exec sidekiq --require ./app/initializer/sidekiq.rb
undefined method 'timeout=' for an instance of Sidekiq::Config
app/initializer/sidekiq.rb:26:in 'block in <module:Mulukhiya>'
```

`de3f8d01`（PR #4676 ＝ **#4675 の Codex P1** への対応）で入れた
`sidekiq.timeout = SidekiqDaemon::SHUTDOWN_TIMEOUT` が誤り。
**`Sidekiq::Config` に `timeout=` は無い**（`concurrency=` はある）。`timeout` は
`DEFAULTS` の素のキーなので `sidekiq[:timeout] = ...` が正しい。

⚠⚠ **なぜ CI も harness も通ったのか。**🔴 **`Sidekiq.configure_server` のブロックは
`Sidekiq.server?` が false の環境では yield されない ＝ sidekiq の CLI でしか実行されない。**
`app/initializer/sidekiq.rb` の中身は **`rake test` でも fedi-test-harness でも puma からも
1 行も走らない**ので、**CI 緑・harness 両系緑のまま、次の起動で初めて発火する**。
[[project_latent-landmine-fires-on-next-restart]] と同型。

**1 行直して終わりにしていない。**ブロックの中身を
`SidekiqDaemon.configure_server(sidekiq, config)` へ切り出し、**実物の `Sidekiq::Config` を
渡す正テスト**を持たせた。⚠ **ダブルを渡すと「存在しない setter を呼んでいる」という
この欠陥そのものを取り逃がす。**⚠ `require 'sidekiq/capsule'` の明示も要る
（従来は sidekiq の CLI が読んでいたので CLI の外から検査できなかった）。
**修正前のコードでこのテストが `NoMethodError` で落ちることを確認済み。**

⚠⚠ **このままリリースしていたら本番 4 台の sidekiq が全滅していた。**投稿経路そのものは
puma なので生きるが、**ワーカーが 1 本も動かない**（辞書更新・番組表・ナウプレ・
media_catalog がすべて止まる）。**ステージング検証が本来の仕事をした回。**

⚠ **監視も「壊れている」とは言ってくれなかった。**monit は health の 503 を見て
3 サービスを再起動するだけで、**再起動しても直らない**（[[project_5300-release]] の
YJIT 再起動ループと同じ形）。**ループを見たらまず monit を止めて前景で起こす。**

#### #4659 の ② が着地した — ソース単位の last-good（2026-09-06）

**上流の GAS は間欠 404 を返す**（gomander で 1 日 38% の回にどれかが欠ける）。
従来の fail-open は `discardable?` ＝ **「全滅したときだけ」**前回値を残す形なので、
**1 本だけ欠けた回はその痩せた辞書がそのままキャッシュへ書かれていた**
（gomander の健全値 3957 語に対し **1814 語**まで落ちる。`dic.json` 1 本で半減）。
🔴 **辞書が半分の状態でニチアサの窓に入っていた。**

**ソース単位の last-good を Redis に持ち、空を返した回はそれで埋める。**

- ⚠ **TTL は本体（1h）より長い 24h**（`/handler/dictionary_tag/cache/source_ttl`）。
  同じにすると、続けて外したソースの last-good が先に消えて意味を成さない
- ⚠ **URL をキーに埋めない**（`?access_token=` を持つ・#4511）。同一性は
  `RemoteDictionary#cache_signature` ＝ **クラス名 ＋ `@params` 全体**のハッシュ。
  ⚠⚠ **URL と型だけで割ると `strict` の違うソース同士が踏み合う**（Codex P2）
- ⚠ **ログは「取れたか」で出す。**埋めた本数で `:info` を出すと #4573 の穴が戻る。
  台帳（chubo2 `dictionary-registry.md`）の 🟡 間欠の見え方は**変わらない**

⚠⚠ **落とし穴が 2 つあり、どちらも Codex が拾った。**

1. **全滅の alert が消える。**埋まると `entries` は present になるので
   `discardable?` を通らない ＝ 従来その枝にあった `alert_empty_result` が鳴らない。
   `refresh` の手前へ移した。⚠ **分母は「実際に試した本数」**で、
   **設定はあるのに `RemoteDictionary.create` が全部落ちた回（`attempted == 0`）も
   全滅**として扱う（ここを false に倒すと全ソース死亡が無音になる）
2. 🔴 **この版を入れた直後は last-good が空**なので、**狙った症状がそのまま出る**。
   埋められなかった失敗がある回は**本体キャッシュを据え置く**ようにした。
   ⚠ 生きたキャッシュがあるときだけ（初回起動なら痩せていても公開する）。
   ⚠ 据え置きは本体の TTL（1h）で失効するので無期限にはならない

⚠ 据え置いた回に `tagging dictionary retained` を出すようにした。
**従来この回は syslog に 1 行も残らなかった**ので、#4628 の観測の穴が 1 つ埋まった。
⚠ **`log_generation` を流用しないこと**（据え置きを更新成功として記録する形になる）。

⚠ **本番での効きは syslog の `substituted_sources` で確かめる**（0 より大きい回が
出れば、従来なら痩せていた回）。⚠ Redis の使用量は**タグ辞書まわりで約 2 倍**になる。

#### #4649 の契約を決めた（2026-09-06・body に追加キー）

**送信側への伝え方は 3 案あった**（body の追加キー / レスポンスヘッダで件数だけ / 両方）が、
**「body に追加キー・理由まで返す」でユーザーが決定**。落ちた添付があるときだけ
`mulukhiya` キーが足される。⚠ **未知のキーを無視するクライアントは壊れない**が、
**「Mastodon の Status entity」ではなくなる**ことは承知のうえ。

```json
{"id": "114514", "media_attachments": [],
 "mulukhiya": {"attachment_errors": [{"url": "...", "message": "file too large"}],
               "missing_attachments": 1}}
```

⚠⚠ **`missing_attachments` は Codex P1 への回答として後から足した。**
`Idempotency-Key` の再送では、モロヘイヤは画像を取り直してアップロードするが
**上流（Mastodon）は初回のキャッシュ済み投稿を返す**ので、**その回の `errors` は空なのに
添付は載っていない**。`mulukhiya` キーを落とすと「全部通った」と嘘をつくため、
**渡した本数と応答の本数を突き合わせる**形にした。

- ⚠ **Misskey は `createdNote.files`**（トップレベルの `files` ではない）。
  トップレベルを読むと**毎回「全部欠けている」と誤判定する**
- ⚠ **判定できないときは黙る。**「0 本欠けている」ではなく「欠けていない、または
  判定できない」に倒した。黙って「欠けている」と言うほうが害が大きい
- 🔴 **アップロード済みメディアが孤児として残る側は手つかず**（#4598 から続く既存の穴）。
  **#4685** として切り出した

⚠ **#4658 は 5.36.0 のスコープに入っているが、こちらでは動かせない。**GAS の V8 移行と再デプロイが
先で、新 URL が出たら名前付きパス経由で config へ反映する。**リリースのブロッカーにしない**。

#### 5.36.0 から外し、次のマイルストーンへ繰り越したもの（2026-08-28 ユーザー判断）

⚠⚠ **「次でいいです」。**⚠ **急ぎでないという意味ではない**（[[feedback_defer-reason-is-not-priority]]）。
どちらも待ちが解けて着手可能になったが、**5.36.0 は確定済みの 8 件で締める**という判断。

| Issue | 現在地 |
| --- | --- |
| #4663 | ⚠ **2026-09-06 に 5.36.0 へ戻した**（下の節）。⚠ **③ だけは #4678 として繰越** |
| #4612 | ⚠ **「gem 側の対応待ち」という前提が既に崩れていた**（下記）。security ラベル |

### #4663 を 5.36.0 へ戻し、③ を #4678 へ切り出した（2026-09-06）

**①（`token_mismatch` の実測）は完了済み**で、②（`Gemfile` で自分で宣言）は
**`Gemfile.lock` が 1 行も動かない**＝デプロイのリスクが無い。一方 ③（同時アクセスの
回帰テスト）は足場から作る size:M なので、**② を ③ に引きずられて止めると
`ginseng-web` 3.0.0（依存の削除）の待ちが伸びる**（向こうは「こちらが ② をマージしてから」
で止まっている）。そこで **② までを 5.36.0、③ を #4678** に割った。

⚠ **床は `>=` ではなく `~>` にした。**#4663 の指摘そのものが
「`>=` は下限しか縛らないので事故版が通る」なので、**移した先で `>=` にすると
指摘した欠陥をそのまま再現する**ことになる。

| gem | 宣言 | 由来 |
| --- | --- | --- |
| `sinatra` | `~> 4.2.1` | 🔴 **事故版は 4.2.0**。4.2.1 は本番 4 台で 2026-08-09 から無事故（#4508） |
| `rack` | `~> 3.2.5` | 2026-02 の同時アクセステスト（500 req × 2 並列・不整合 0、#4055）が通った版 |
| `rack-session` | `>= 2.1.1` | ⚠ **`ginseng-web` の床をそのまま移すだけ**。事故との関係は無い |
| `tilt` | `>= 2.1.0` | 同上 |

⚠ **`~>4.1.0` に戻す案は採らない。**本番はいま 4.2.1 なのでダウングレードになり、
ステージング検証を伴う別物の作業になる。① の実測がある以上、戻す根拠も無い。

⚠ **上限はいま何も止めていない**（rubygems の最新が `sinatra` 4.2.1 / `rack` 3.2.7 ＝
どちらも現行と同じ）。**将来 4.3 / 3.3 が出たときに効く予防**であって、
**外してよい条件は #4678 が緑になること**。

#### ⚠⚠ 宣言を足すと `Bundler.require` の対象が増える（#4680・2026-09-06）

**#4663 の ② で入れた退行。**気づいたのは **pooza/cure-api#360 に届いた Codex P1** で、
⚠ **同じ形がモロヘイヤにもあった**（`app/lib/mulukhiya.rb:111` の `Bundler.require`）。

🔴 **`Gemfile` に書いた gem は `Bundler.require` が全部 require する。**`sinatra` の
トップレベルは `sinatra/main` で、**classic の `at_exit` runner** を仕込む。モロヘイヤは
意図して `sinatra/base` だけを使っている（`controller.rb:1`）のに、宣言を足したことで
`sinatra/main` まで読まれるようになっていた。

| | #4679 の前 | #4679 の後 | `require: false` 後 |
| --- | --- | --- | --- |
| `sinatra/main` | 読まない | 🔴 **読む** | 読まない |
| `Sinatra::Application.app_file` | `nil` | gem 側のファイル | `nil` |

⚠ **`Sinatra::Application` という定数自体は `sinatra/base` が定義する。**`sinatra/main` が
足すのは **`at_exit` runner** のほう。**「定数があるから classic が入っている」ではない。**

⚠ **Codex の帰結部分（意図しない classic サーバーが起動しうる）はモロヘイヤでは再現しない**
（`run?` が真でも `run!` を呼ぶのは `sinatra/main` の `at_exit` だけで、それが読まれていない）。
🔴 **それでも直す。**`app_file` が何に解決されるかは**ロード順に依存する**ので、
依存が 1 本増減しただけで変わりうる。偶然で成り立っている状態を残す理由が無い。

✅ **`require: false` が #4679 以前と等価であることは実機で確かめた**
（`6799ffcf` の worktree と突き合わせて、上の表の 1 列目と 3 列目が完全に一致）。

⚠ **宣言の目的は「版の制約」であって「ロードの指示」ではない**、が一般則。
`Rack::Utils` / `Rack::Session::Cookie` / `Rack::URLMap` / `Rack::Auth::Basic` は
`sinatra/base` 経由で入るので `require: false` でも解決できる（実測）。

#### ⚠ 依存の削除は 3 リポジトリの連鎖になる（2026-09-06 時点の現在地）

**順序を間違えると `bundle install` が壊れる。**

| # | やること | 状態 |
| --- | --- | --- |
| 1 | モロヘイヤが 4 つを宣言する | ✅ **完了**（PR #4679・`a921605d`） |
| 2 | `cure-api` が 4 つを宣言する | ✅ **着地（2026-09-06）**・PR #360。⚠ **`develop` 止まり**（`3c392d3`・`main` は未） |
| 3 | `ginseng-web` が 5 つを削除（3.0.0） | **pooza/ginseng-web#133**（**待ちは解けた**・ready 待ち。09-06 に声かけ済み） |
| 4 | 各利用側で `bundle update ginseng-web` | 未。⚠ **`cure-api` の develop → main が先**（下記） |

⚠⚠ **`cure-api` の宣言は `develop` にしか無い。**あちらは `ginseng-web` を `branch: 'main'` で
引いているので、**#133 をマージしたあと `cure-api` の `main` で `bundle update ginseng-web` を
回すと `LoadError`** になる。`Gemfile.lock` を触らない限りは pin が効いて無事（上の「lock があるから
大丈夫と読まない」の裏返し）。⚠ **`require:` の件は cure-api 側でも対応済み**
（`gem 'sinatra', ..., require: 'sinatra/base'`・`d1f790d`）＝ #4680 と同じ穴は踏んでいない。

🔴 **`cure-api` は `sinatra` を実使用しているのに宣言していなかった**（`app/lib/cure_api.rb:2` の
`require 'sinatra/base'` と `Controller < Sinatra::Base`。`Gemfile` にあるのは `puma` だけ）。

⚠ **連鎖は実機で確かめた**（cure-api の worktree で `ginseng-web` の PR ブランチを指して `bundle install`）:

| 条件 | 結果 |
| --- | --- |
| cure-api の宣言あり ＋ `ginseng-web` 3.0.0 | ✅ `rake test` 27 tests / 0 failures / 0 errors・版も動かない |
| cure-api の宣言なし ＋ `ginseng-web` 3.0.0（lock 作り直し） | 🔴 **`sinatra` と `rack-session` が消え `require 'sinatra/base'` が LoadError** |

⚠ **`rack` と `tilt` は宣言が無くても残る**（`rack-test` と `slim` が連れてくる）＝
**実際に壊れるのは `sinatra` と `rack-session` の 2 つ**。「4 つとも消える」ではない。

⚠⚠ **既存の `Gemfile.lock` を残したままだと `bundle install` は通ってしまう**（保守的解決で
既存エントリを保つ）。負側は **lock を作り直して初めて出た**。**「lock があるから大丈夫」と読まない。**

⚠ **cure-api は床だけ（`>=`）にした**（2026-09-06 ユーザー判断）。あちらはリクエスト単位の
トークンを持たないので事故の形が成立しない（#4663 の 3. の切り分け）。**上限を持つのはモロヘイヤだけ。**

⚠ `ginseng-web` から外すのは **5 つ**（`puma` も含む）。`puma` はモロヘイヤ・`cure-api` の
両方が既に自分で宣言している。⚠ **`config/lib.yaml` の `puma.port` は残す**
（設定の既定値であって gem の依存とは別物）。

⚠ **#128 で書いた「制約の由来」は消さず、移管先へのポインタに書き換えた。**
依存が無くなっても「**advisory では判定できない事故がある**」という知識は残す必要がある。

⚠⚠ **`token_mismatch` 0 件は「08-09 以降ずっと」の実測ではない。**
`/var/log/mulukhiya-toot-proxy.log` の保持は約 8 日（zugoga で `.7.gz` が 08-30）なので、
ログで確かめられるのは直近 8 日ぶん。それ以前は「1 か月運用して事故の報告が無い」
という運用上の証拠しかない。**「1 か月の実測がある」と書かないこと。**


### media_catalog track の現在地（2026-08-27 更新）

**#4393 はクローズした。**完了条件 2 つ（cursor 経路が秒以下 / Gate 2 を go に切り替えられる状態）を
どちらも満たしている。B 案（ローカルアカウント駆動の LATERAL merge）は `08630d64` で develop に着地済みで、
zugoga 本番の実測は **page1 295ms / only_person 6.5ms / cursor 3.1ms**（いずれも 26,000ms 級から）。

⚠ **残るのは #4639（overlay flip の実施）だけ。**その rollback 信号が #4618。
⚠ **案 1（`media_attachments` に locality 列を足す非正規化）は却下済み・再提案しない**
（upstream の書き込み経路に触るのは index の比でない摩擦）。
⚠ **B 案では追加 index は不要**（本体の `index_media_attachments_on_account_id_and_status_id` で成立）
＝ #4353 の恒久化対象は増えない。

### 着地済み: #4655 / #4656（2026-08-28・5.36.0 の最初の 2 件）

**手をつけやすい size:S の 2 件から着手**して、両方ともクローズした。

#### #4655 webhook digest がログに平文で残る（PR #4664 / #4666 / #4668）

正本は「既知の注意事項 → Webhook digest は資格情報（#4655）」節。

⚠⚠ **初版には穴が 2 つ空いていて、Codex が両方拾った。**

| PR | 何が漏れていたか |
| --- | --- |
| #4666 | 🔴 **パーセントエンコード**。`%61` を 1 文字混ぜると**引き当ては成功するのにログには丸ごと残る** |
| #4668 | 🔴 **不正なバイト列**。`match?` も `split` も `ArgumentError` を上げ、**request ログが消えたうえ `before` の rescue に落ちて 500 になった** |

🎯 **どちらも「値の正規化の非対称」で、同じ形を過去にも踏んでいる。**
`request.path` は生（`PATH_INFO` そのもの）で `params[:digest]` だけがデコード済み、
というのが #4666。#4668 は [[project_log-credential-exposure]] と**同型**で、gem 側でも
`mask_urls_in` が同じ理由でマスクごと外れていた（pooza/ginseng-core#587 / #4616）。
⚠ **「壊れたバイト列 1 つでガードが素通りする」は、この製品で 3 回目。**

#### #4656 api.md の追随漏れ 5 件（PR #4665 / #4667 / #4669）

⚠ **5 件ともコードで裏を取ってから書いた。**本文の 5.（`postgres.pool` の欠落）は
**本文より広い**のが実測で、`SELECT 1` が通れば `{"status":"OK"}` でも `pool` が欠ける。

⚠⚠ **初版は 4 件間違えていて、Codex が全部拾った。**

- 🔴 **内部読みの失敗が「すべて」502 ではない** — 1 本目 `fetch_status_source` の 4xx は
  **そのまま透過**される（`internal_failure?` が 4xx を false に倒す）。書き分けないと
  **クライアントが日常的な 404 をサーバー障害として報告する**
- 🔴 **`status` が `OK` でも `pool` は欠けうる**
- 🔴 **添付の突き合わせは `attachments` の件数ではできない** — `image_url` と `thumb_url` は
  それぞれ別の添付になり、本文だけの attachment は 0 本、`blocks` の `type: image` も加算される
- 🔴 **Misskey の添付配列は `createdNote.files`** — ⚠ **api.md 自身が別の節でそう書いている**のに食い違わせた

⚠⚠ **「docs だけだから安全」ではない。**契約を誤って書くと、クライアント側が誤った分岐を実装する。
**docs の PR もコードと同じ密度でレビューを通すこと。**

### 2026-09-09 セッション同期の記録

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。**open PR は #4701 だけ**
  （`ginseng-*` 7 本の版固定）。CI は Mastodon 322 / Misskey 311 とも緑
- **Dependabot**: open アラート 0 件
- **Codex**: 直近 6 マージ PR ＋ open PR #4701 を走査。**マージ済みぶんは未消化ゼロ**だが、
  🔴 **#4701 に未処理の P2 が 1 件**（下記・**指摘が正しい**）
- **Sentry**: 新規 **1 件**（MULUKHIYA-TOOT-PROXY-2X）。**一過性・対応不要**としてトリアージ済み（下記）
- **chubo2**: `origin/main` と差分なし。open Issue **29 件**。
  **§6-2 の Issue 棚卸しは 2026-08-31 実施済み**なのでスキップ（次回は 09-30 以降）
- **§8 harness upstream チェック**: `last_checked: 2026-09-07` ＝ **2 日経過なのでスキップ**（既定 4 日）
- **ginseng-\* のピン**: `ginseng-style`（docs のみ）と `ginseng-web`（**v3.0.0 の破壊的変更**）の 2 本がずれ。
  ⚠ **どちらも今は動かさない。**`ginseng-web` は **#4701 が意図的に v2.0.0 で置いている**もので、
  版を上げるのは固定後の dependabot PR の仕事という設計（ただし下記のとおりその受け皿が無い）
- **マイルストーン**: 5.37.0 に **#4639 を追加**（下記・ユーザー指示）。`config/application.yaml` を
  **5.37.0 へバンプ**（[[feedback_bump-version-first]]）

#### 🔴 PR #4701 の Codex P2 は正しい — 固定の受け皿が存在しない

指摘は「タグ固定すると `bundle update` がタグより先へ進めず、`.github/dependabot.yml` は
**Bundler 2 エントリとも `open-pull-requests-limit: 0`** なので version-update PR が出ない。
7 本が凍結する」。**実機の `.github/dependabot.yml` を読んで裏を取った** — `v4` / `develop` の
両方が `open-pull-requests-limit: 0` だった。

⚠⚠ **PR 本体は「dependabot が `bump ginseng-web from v2.0.0 to v3.0.0` として出し、
この repo の CI がそこで受けます。それがこの固定の目的です」と書いているが、その受け皿が無い。**
固定そのものの是非ではなく、**PR が自分で述べた目的が成立していない**という指摘。
マージ前に `open-pull-requests-limit` を開けるか、別の追随経路を用意する必要がある。

#### Sentry 2X（Annict の `Net::ReadTimeout`）— 一過性

count=2（09-08 06:22Z / 18:33Z）・`server_name=zugoga` / 5.36.0 / production。
culprit は `Mulukhiya::AnnictService in query` で、スタックは `net/protocol.rb rbuf_fill` まで
降りている＝ **Annict 上流が返さなかっただけ**。⚠ **#4593 の棚卸しどおり 30 秒のタイムアウトは
実際に効いていて**、`repeat` が `log_retry_error` を出してから `GatewayError` に包む設計どおりの
経路を通っている（握り潰しではない）。⚠ Annict の staleness が無音なのは **#4577 の既知**なので、
頻度が上がったらそちらで受ける。

### 2026-09-07 セッション同期の記録

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。open PR は **1 本だけ**
  （#4661 = 5.36.0 のリリースドラフト）。⚠ **前回（09-06 2 回目）に open だった 3 本は
  その晩にマージ済み**で、さらに #4679 / #4681 / #4683 / #4684 / #4686 が起票→マージされている
- **Dependabot**: open アラート 0 件
- **Codex**: 直近 **25 マージ PR** ＋ open PR #4661 をリアクション 0 で横断走査。**未消化ゼロ。**
  09-06 夜のマージぶん（#4686 の P1 1 件 / P2 3 件、#4684 の P1 1 件）も返信・リアクションとも付いている。
  ⚠ #4679 / #4681 / #4683 / #4674 は Codex が「指摘なし」で返している
- **Sentry**: **新規 1 件**（MULUKHIYA-TOOT-PROXY-2W）。⚠ **モロヘイヤ側の欠陥ではない**（下記）。
  2Q / 1X には前回の同期以降の新イベントなし
- **chubo2**: `origin/main` と差分なし。open Issue **25 件**（09-06 と同じ）。
  **§6-2 の Issue 棚卸しは 2026-08-31 実施済み**なのでスキップ（次回は 09-30 以降）
- **辞書台帳**: 再生成してコミット（chubo2 `fbb667f`）。**🔴 の増減なし**（gomander の 🔴 直書き 1 本と
  🔴 台帳に無い 2 行・いずれもユーザー作業）。⚠⚠ **窓が 118 回 → 40 回前後に縮んでいる**
  （ツールは現行の `/var/log/mulukhiya-toot-proxy.log` を丸ごと読むので、**ローテーションで分母が変わる**）。
  **🟡 間欠の n/m を前回と直接比べないこと**
- **§8 harness upstream チェック**: ⚠ **経過日数では動かさず、ユーザーの申告で動かした。**
  「Misskey 2026.9.0 が本番適用済み」との連絡を受けて実施（下記）。**`verified` を 2026.9.0 へ昇格**
- **ginseng-\* のピン**: `ginseng-core` は**同一**。残り 7 本は **09-06 と同じ内容**
  （`ginseng-style` の参照更新 v1.1.11 → v1.1.12 ＋ docs のみ）＝ **③ 見送り継続**。
  ⚠ **同じ調査を 4 回しないために、09-06 の節の表がそのまま有効**と書いておく

#### Misskey 2026.9.0 を検証し `verified` を昇格した（2026-09-07）

⚠⚠ **これは 09-06 20:56 の Misskey 再起動（上の 2W の節）の正体でもある。**
ユーザーが**ダイスキー（vulcan）本番へ 2026.9.0 を適用**した窓だった。

**2026.9.0 は重大な脆弱性の修正を含むセキュリティリリース**（リリースノート冒頭の IMPORTANT）。
⚠ **2026.8.0 は stable が出ていない**ので、`verified`（2026.7.0）からの差分は
`2026.7.0...2026.9.0` の 1 本＝ **70 commits / 185 files** と、いつもより大きい回。

**harness 実走（`controller=misskey url=http://localhost:3001`・`/api/meta` も 2026.9.0）:**

**1347 tests / 2557 assertions / 0 failures / 0 errors / 146 omissions（100% passed）**

失敗が 1 件も無いので版間 diff は不要（従来と同じ判断）。⚠ **omission 146 件は
2026-08-22 の Misskey 実走と同数。**tests が 1187 → 1347 に増えたのは**モロヘイヤ側が
5.36.0 開発中だから**で、**Misskey 版の影響と読まないこと**。

**モロヘイヤの面に当たるものは無い**（実コード / 実データで確認）:

- ⚠⚠ **マイグレーションが 1 本も無い**（185 ファイルに `migration/` が 1 つも含まれない）＝
  **DB スキーマは 2026.7.0 から不変**。`app/query/misskey/*.sql.erb` 7 本は無風
- 🔴 **破壊的変更は `notes/reactions` の GET 廃止。**⚠ **モロヘイヤが叩くのは
  `POST /api/notes/reactions/create`** で別物（`app/lib/mulukhiya/controller/misskey_controller.rb:152`）。
  `notes/create` / `notes/show` / `notes/delete` / `drive/files/*` / `i` / `i/update` / `meta` /
  `announcements` / `antennas/list` / `app/create` / `auth/session/*` / `i/registry/set` /
  `users/notes` は**いずれも変更なし**
- カスタム絵文字の一括インポートが管理者権限必須に ＝ モロヘイヤは使わない
  （デルムリン丼の絵文字同期は Mastodon 側の `tootctl emoji sync`）
- バックエンドの変更は `FileInfoService`（`AiService` → `SensitiveMediaDetectionService` の改名追従）/
  `misc/zip.ts` 新設 / `config.ts` の型定義 / ログ基盤・WebSocket の後始末など内部実装。
  ⚠ **センシティブ判定はダイスキーで未設定**なので空振り

**本番（vulcan）の実地確認も取った**（[[feedback_verify-before-claiming-fixed]]）:

- `/mulukhiya/api/health` が **200 で全項目 OK**（redis / sidekiq / postgres / streaming /
  misskey_redis / ruby YJIT 有効）。⚠ **パスは `/mulukhiya/api/health`**（`/mulukhiya/health` は 404）
- アップグレード後（09-06 20:58 以降）の **1654 リクエストでエラーログ 0 件**、
  `POST /api/notes/reactions/create` の実通過も 1 件確認

台帳（`docs/harness-verified-versions.yaml`）と chubo2 のピン（`c85a5f9`）を 2026.9.0 へ更新した。

#### Sentry 2W は ダイスキーの Misskey 再起動の窓に当たっただけだった（2026-09-07）

**MULUKHIYA-TOOT-PROXY-2W**（`Ginseng::GatewayError: Bad response 503` /
`Sidekiq/Mulukhiya::AnnouncementWorker`）は **単発**（count=1・firstSeen == lastSeen ＝
2026-09-06T11:56:57Z ＝ JST 20:56:57）。`server_name=vulcan.b-shock.co.jp` / release 5.35.0。

⚠ **実機の journal と突き合わせた**（[[feedback_verify-before-claiming-fixed]] の作法）:

| 時刻（JST） | できごと |
| --- | --- |
| 20:56:35 | `Stopped misskey.service` |
| **20:56:57** | **2W 発火**（upstream 不在で nginx が 503） |
| 20:58:02 | `Started misskey.service`（空白 **約 87 秒**） |

同日 08:13 にも再起動があるが、そちらでは発火していない。**`AnnouncementWorker` の
スケジュールが窓に当たったかどうかの違い**でしかない。vulcan の uptime は 7 日で
ホスト自体は落ちていない。⚠ **#4677（ダイスキーの 504）とは別件**で、あちらは upstream timeout。

**Issue は起票しない。**Sentry にはトリアージのコメントを残した。⚠ **再起動のたびに出るようなら**
`AnnouncementWorker` の 5xx 耐性（一過性の 5xx を Sentry へ上げない）として起票する形になる。

#### 5.36.0 は実装が全件着地した — 残るはステージング検証（2026-09-07）

**マイルストーンは 13 件（closed 6 / open 7 ＝ Issue 6 ＋ PR #4661）。**
open な 6 件は**どれも「実装が残っている」わけではない**:

| Issue | open のままな理由 |
| --- | --- |
| #4649 / #4657 / #4682 | 実装は着地済み。**モンキーテスト可なのでステージング検証まで持つ**（[[feedback_issue-close-by-monkey-test]]） |
| #4658 | **GAS の V8 移行と再デプロイ＝ユーザー作業。**リリースのブロッカーにしない |
| #4659 | ② だけの着地。**①（リトライ）と ③（呼び出し回数を減らす）は手つかず** |
| #4675 | 保険 pkill と `O_EXCL` は着地。**monit × rc.d の起動順そのものは手つかず** |

⚠⚠ **次に進むのはステージング検証で、こちらからは動かさない**（[[feedback_staging-restart-is-users-hands]]）。

**マイルストーン未割り当ての繰越が 3 件ある**（#4612 security / #4678 test / #4685 bug）。
⚠ **5.37.0 のマイルストーンはまだ無い。**スコープを確定するならマイルストーンの作成が要る
（[[feedback_milestone-mandatory]]）が、**確定はユーザーの判断**なので先回りしない。

### 2026-09-06 セッション同期の記録

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。open PR 4 本（#4676 / #4674 / #4673 / #4661）
- **Dependabot**: open アラート 0 件
- **Codex**: 直近 12 マージ PR ＋ open PR を横断走査。**未消化ゼロ**（09-02 に消化した 3 件は
  返信・リアクションとも付いている）。新規の指摘も無し
- ⚠ **open の 3 本（#4676 / #4674 / #4673）は CI 緑・`MERGEABLE`/`CLEAN` でマージ待ち。**
  Codex の指摘は消化済みなので、止まっているのはマージだけ
- **Sentry**: **新規イシューなし。**ただし既存 2 件に新しいイベントが出ていて、両方コメントした（下記）
- **chubo2**: `origin/main` と差分なし。**09-02 以降 27 コミット**（別セッションの作業。Kuma /
  tomato-shrieker / Wiki.js / firewall まわり）で open Issue は 22 → 25 件。
  **§6-2 の Issue 棚卸しは 2026-08-31 実施済み**なのでスキップ（次回は 09-30 以降）
- **辞書台帳**: 再生成してコミット（chubo2 `2d2452e`）。**🔴 の増減なし**（下記）
- **§8 harness upstream チェック**: `last_checked` 09-02 から 4 日 → 実施。**新規なし**
  （Mastodon v4.7.1 / Misskey 2026.7.0 のまま。Misskey の 2026.9.0-alpha.0 は alpha なので動かない）

#### ginseng-core 1.23.7 を取り込んだ — #4675 の直系だった（2026-09-06）

**8 本すべてずれていたが、① は 1 本だけ。**⚠ **残り 7 本は `ginseng-style` の参照更新
（v1.1.11 → v1.1.12）のみ**＝開発時の RuboCop 設定の話なので ③ 見送り。

| gem | 判定 |
| --- | --- |
| `ginseng-core` `85d1c5b8` → `b6e736db`（6 コミット・1.23.4 → **1.23.7**） | **① すぐ取り込む。**⚠ **pid ファイルの穴が 5 件で、#4675 の直系** |
| 他 7 本 | **③ 見送る。**差分は `ginseng-style` の参照更新のみ |

⚠⚠ **`write_pid` が `O_CREAT | O_EXCL` になった**（pooza/ginseng-core#622）のが本体。
`Ginseng::Daemon` の pid 周りは `Ginseng::Daemon::PidFile` へ切り出され、
**`abort_if_running!` は早期の診断でしかなく、start 同士のレースを閉じているのは `write_pid`**
という整理になっている。ほかに #627（読めない中身を「起動していない」と答えない）/
#629（symlink を辿らない）/ #633 / #635（読めない pid ファイルで起動を拒む）/ #625（`mask_fields` 公開）。

**モロヘイヤの 3 デーモン（Puma / Sidekiq / Listener）はいずれも `Ginseng::Daemon` を継承していて
`pid` / `write_pid` / `alive_state` を上書きしていない**ので、修正はそのまま届く。

⚠ **実機で裏を取った**（[[feedback_fix-may-not-reach-through-ginseng]]）:

- `Mulukhiya::SidekiqDaemon#write_pid` の owner が `Ginseng::Daemon::PidFile` であること
- 同じ pid ファイルへ **8 プロセスから同時に `write_pid`**。勝者が生き続ける条件で
  **勝者 1 / 敗者 7**（敗者は `already running` で起動しない）。**1.23.4 の `write_pid` は
  素の `File.write` だったので 8 本とも勝っていた**
- ⚠ **勝者が即座に終了する条件では勝者 2 になる**が、これは 1 本目の死亡を確認して
  正当に奪った形（`:dead` と断定できたときだけ奪う）。**同時に 2 本立つ状態ではない**ので
  退行と読まないこと

`rake lint` 緑・`rake test` **1208 tests / 0 failures / 0 errors / 322 omissions**
（harness 無しの実行なので omission が多い側）。他のロック済み gem の版は 1 つも動いていない。
コミットは `d417f724`。

⚠⚠ **これで #4675 が閉じるわけではない。**閉じたのは「start が 2 本とも pid ファイルを取れる」
レースだけで、**monit と rc.d が両方 start を撃つ起動順そのものは変わっていない**
（2 本目が `already running` で落ちるようになっただけ）。PR #4676（rc.d の保険 pkill が
proctitle と一致しない）は別の穴として引き続き必要。

#### Sentry: 2Q が再発していた ＋ 全滅の回はログに残らない（2026-09-06）

⚠⚠ **09-02 のコメントに書いた「以後の再発なし」は誤りだった。**その直後に 3 件出ている。

- **MULUKHIYA-TOOT-PROXY-2Q**（tagging dictionary fetch returned nothing）が
  JST 09-03 の **02:19 / 04:18 / 07:39** に発火（すべて shallu / 5.35.0）。以後 09-06 04:00 まで静穏
- ⚠ **08-30 の置き換えで冗長度が落ちている。**shallu の辞書は 3 本（2 オリジン）から
  **2 本（1 オリジン）** になった。全滅 alert は「**全**ソースが空」でしか鳴らないので、
  **本数が減るほど全滅は当たりやすくなる**
- ⚠ **`mstdn.b-shock.org` は shallu 自身**（DNS が `shallu.b-shock.co.jp` に解決）。
  さらに nginx は proxy ではなく **`return 302`**（09-03 の access log は `/api/dic/v1/*` の
  **1207 件すべて 302**）なので、**404 を返しているのは GAS 側**で確定。
  ⚠ **nginx やそのタイムアウトを疑わないこと**
- **間欠の実測（#4659）**: shallu の syslog 3 日分で **312 回中 21 回（約 6.7%）**が
  空ソースを 1 本含む（`service.json` 20 / `common.json` 1）

⚠⚠ **全滅した回は syslog に 1 行も残らない。**`refresh` は `discardable?` の枝で
`alert_empty_result` → `return self` と抜けるので **`log_generation` を飛ばす**。
`tagging dictionary refreshed` は**成功した回の記録でしかない**ため、

- 上の 6.7% にも、**chubo2 の辞書台帳の 🟡 間欠 n/m にも、全滅回は 1 件も入っていない**
- 🔴 **ログだけ見ると「1 本欠けただけ」に見え、全滅したことが分からない**

観測の穴として **#4628 に 6 件目として追記**した。⚠ 直すときに `log_generation` を
そのまま呼ばないこと — `signature` / `generated_at` / `entries` は**据え置いたキャッシュ**の
値になるので、**据え置きを更新成功として記録する**という元より悪い形になる。

**MULUKHIYA-TOOT-PROXY-1X** にも新イベント（2026-09-04T19:53Z）。⚠ **`server_name=mulukhiya` の
系統で pooza の本番 4 台ではない**（08-05 以降の切り分けどおり）。
⚠ **ただし release が 5.26.0 → 5.35.0 に上がっている**ので、放置された環境ではなく
**追随しているどこか**。発生元の特定は引き続きできていない。

#### 辞書台帳（2026-09-06 生成・本番 4 台）

**🔴 の増減なし。**gomander の 🔴 直書き 1 本（`script.google.com` を直接引いている・
中身は 🟢 で生きている）と、🔴 台帳に無い 2 行（`mstdn.delmulin.com/api/dic/v1/pron.json` /
`.../character/v1/detail.json`）は据え置き。⚠ **どちらもユーザー作業。**

⚠ **🟡 間欠の n/m を前回と直接比べない。**窓が 59 回 → 22〜25 回と違う。
率で見ると shallu が 1〜2/25、vulcan が 2〜4/22、zugoga・gomander が 0〜3/25 で、
**上の syslog 実測（6.7%）と整合する**。

### 2026-09-06 セッション同期の記録（2 回目）

- **ブランチ**: `develop` は `origin/develop` と同一。open PR 4 本（#4676 / #4674 / #4673 / #4661）で午前と同じ
- **Dependabot**: open アラート 0 件
- **Codex**: 直近 12 マージ PR ＋ open PR を横断走査。**未消化ゼロ。**
  午前の同期の後、#4674 に新しいレビューが 1 本付いたが「指摘なし」
- **Sentry**: **新規イシューなし。**最新イベントは **2Q の 09-06 04:09 JST** で、
  午前の同期（04:19 コミット）で拾った分と**同一**
- ⚠ **今日は日曜＝ニチアサ当日。実況の窓（08:30-09:00）を含めて 2Q の発火は 1 件も無い**＝
  辞書の全滅は起きていない。⚠ **全滅回は syslog に残らないが Sentry には出る**ので、
  この静穏は「観測できていないだけ」ではない（午前の節の観測の穴とは別の話）
- **chubo2**: `origin/main` と差分なし。open Issue **25 件**（午前と同じ）。
  **§6-2 の Issue 棚卸しは 2026-08-31 実施済み**なのでスキップ（次回は 09-30 以降）
- **辞書台帳**: 再生成してコミット（chubo2 `9897323`）。**🔴 の増減なし**（3 件とも据え置き・
  いずれもユーザー作業）。⚠ **窓が 25 回 → 118 回に広がった**ので 🟡 間欠の分母が違う。
  率は gomander 0.8〜3.4% / shallu 1.7〜2.6% / vulcan 1.8〜4.4% / zugoga 3.4% で、
  午前の生成および syslog 実測（6.7%）と同じ水準
- **§8 harness upstream チェック**: `last_checked` が当日（`a26f322c`）なのでスキップ
- **ginseng-\* のピン**: `ginseng-core` は**同一**（午前に 1.23.7 を取り込み済み）。
  残り 7 本は**午前と同じ内容**（`ginseng-style` の参照更新と docs のみ）なので **③ 見送り継続**。
  ⚠ **同じ調査を 3 回しないために、午前の節の表がそのまま有効**と書いておく

#### 依存の連鎖が 1 段進んだ — `cure-api` #360 が着地（2026-09-06 2 回目）

**午前の同期の後（09-06T04:21Z）に pooza/cure-api#360 がマージされた。**これで
「モロヘイヤ → `cure-api` → `ginseng-web` 3.0.0」の 2 段目が埋まり、
**pooza/ginseng-web#133 の draft を保つ理由が消えた**ので、依頼側として
[声かけのコメント](https://github.com/pooza/ginseng-web/pull/133#issuecomment-5558633166)を置いた
（#133 の本文に「#360 がマージされたら ready にしてください」と書いてあった、その合図）。

⚠⚠ **ただし `cure-api` の着地先は `develop` で、`main` にはまだ宣言が無い**（`3c392d3`）。
`cure-api` は `ginseng-web` を `branch: 'main'` で引いているので、**#133 をマージしたあとに
`cure-api` の `main` で `bundle update ginseng-web` を回すと `LoadError`** になる。
順序は **`cure-api` の develop → main が先**。⚠ `Gemfile.lock` を触らない限りは
pin が効いて無事（「lock があるから大丈夫と読まない」の裏返しで、ここでは lock が守りに回る）。

⚠ **`require:` の件は `cure-api` 側でも対応済みだった**（`gem 'sinatra', '>= 4.2.1',
require: 'sinatra/base'`・`d1f790d`）。#4680 と同じ穴は踏んでいない。

⚠ **`cure-api` の Issue #359 は open のまま**（PR がマージされても閉じていない）。
**あちらのリポジトリの話なのでこちらでは閉じない。**

### 2026-09-02 セッション同期の記録

- **ブランチ**: `develop` は `origin/develop` と同一。open PR 4 本（#4676 / #4674 / #4673 / #4661）
- **Dependabot**: open アラート 0 件
- **Codex**: 直近 12 マージ PR ＋ open PR を横断走査。**未消化が 3 件あった**（下記）。
  ⚠ **いずれも open PR に付いたもの。**マージ済みだけを見ていると落ちる
- **Sentry**: 新規イシューなし。ただし **-J / -2F / -2Q の 3 件をトリアージ**した（下記）
- **chubo2**: `origin/main` と差分なし。open Issue 22 件。
  **§6-2 の Issue 棚卸しは 2026-08-31 実施済み**（infra-note 冒頭）なのでスキップ（次回は 09-30 以降）
- **§8 harness upstream チェック**: `last_checked` 08-27 から 6 日経過 → 実施。**Mastodon 4.7.1 を検証・昇格**（下記）
- **辞書台帳**: 再生成してコミット（chubo2 `a2225a4`）

#### Mastodon 4.7.1 の対応（2026-09-02）

⚠⚠ **セキュリティリリース。**v4.6.7 / v4.5.17 / v4.4.24 が同時に出ており、GHSA が 3 本
（2FA の認証バイパス / JSON-LD 処理の DoS / 停止済み staff の admin API）。

- **本番・ステージング 6 台への適用はユーザーが 2026-09-02 に完了済み**（chubo2 `d2f1d46`）。
  実機で確認: `mstdn.b-shock.org` / `mstdn.delmulin.com` / `precure.ml` の
  `/api/v1/instance` が **3 台とも `4.7.1`**、フォークの 3 ブランチも `v4.7.1` を含む
- ⚠ **こちら側に残っていた仕事は harness 検証だけだった。**実施して
  **1291 tests / 2490 assertions / 0 failures / 0 errors / 159 omissions（100% passed、391 秒）**。
  DB 直読み層を個別にも実走し account 34 / status 27 / postgres 11 は omission 0、
  attachment は 21 tests / 2 omissions（既知・chubo2#64）
- ⚠ **omission 159 件は v4.7.0 と同数。**tests が 1156 → 1291 に増えたのは 5.36.0 開発中だからで、
  **Mastodon 版の影響と読まないこと**
- **4.7.0 → 4.7.1 の差分（59 files / 10 commits）はモロヘイヤの面に当たらない。**
  admin 系 15 コントローラ＋新設 `Admin::PermissionsConcern`（⚠ **モロヘイヤは Mastodon の
  admin API を 1 本も叩かない**。`/admin/*` は自前のルート）／`json_ld_helper` と
  `ProcessActivityService` ＝ AP 受信側／認証まわり。⚠⚠ **マイグレーションの追加は無く、
  変更された 2 本は「中断後に再実行できない」の冪等化＝適用済み DB では no-op。
  スキーマもシリアライザも 4.7.0 から不変**
- 台帳（`docs/harness-verified-versions.yaml`）は `verified: v4.7.1` へ昇格、
  chubo2 の `.env.example` / `compose.yml` も v4.7.1 へ（`4e47bca`）

#### Codex の未消化 3 件を消化した（2026-09-02）

⚠ **3 件とも「#4657 / #4675 で足した仕組みが半分しか効いていない」型で、指摘はすべて妥当だった。**

| PR | 指摘 | 対処 |
| --- | --- | --- |
| #4673 | P2: 透過に戻した paired の 429 が、ルート側の `STATUS_UPDATE_SILENT_STATUSES`（`[401, 404]`）に無く `error.alert` に乗る | `ee4a2ef1`。抑止側にも 429 を追加。⚠ **「透過するものは全部抑止に入っている」を直接見るテスト**で固定 |
| #4673 | P2: `Thread#kill` は終了を「要求」するだけで、`ensure` の後始末中に呼び出し側が進む | `ee4a2ef1`。`HANDLER_KILL_WAIT`（5 秒）を上限に `join` |
| #4676 | P1: rc.d の SIGKILL（20 秒）が Sidekiq の停止の締切（25 秒）より先に撃たれる | `de3f8d01`。待ちを 30 秒へ。`SidekiqDaemon::SHUTDOWN_TIMEOUT` を置いて `sidekiq.timeout` に明示し、**テストが rc.d の値を直接読んで突き合わせる** |

⚠⚠ **`retry: false` が効いてくる。**モロヘイヤのワーカーは 15 本中 14 本が `retry: false` なので、
Sidekiq の hard shutdown（積み残しをキューへ戻す経路）へ到達できないと**その仕事は消える**。
「20 秒でも graceful stop は終わっている」ではなく、**締切より前に殺してはいけない**が正しい読み。

⚠ 3 件とも「直す前に戻すと落ちる」ことを実測で確認してから出した。

#### 本番 3 台が 2026-08-31 00:46 に一斉再起動していた

Sentry -2F の 2026-08-30T15:46Z の 17 イベント（shallu / zugoga / gomander が 11 秒以内に同時発火）を
追って判明。⚠ **障害ではない。**

- 3 台とも uptime の起点が **2026-08-31 00:47 JST** で一致。shallu の `/var/log/messages` に
  `reboot[70038] rebooted by mastodon`（00:46:14）→ `---<<BOOT>>---`（00:48:04）
- `auth.log` に 00:31 の publickey ログイン → 00:34 の `sudo su` があり、**手動の計画再起動**
- Sentry に出たのは「モロヘイヤの sidekiq が Redis の listen より先に起きる」起動順の競合。
  -J / -2G / -2M / -2N / -2P / -2V と同じ族で、**再起動のたびに数イベント出る**
- ⚠ **副産物: 同じ `auth.log` に #4675 の二重起動が写っていた。**
  `sidekiq_daemon.rb start` が **00:48:05 と 00:48:17 の 2 回**走っている。PR #4676 の裏付け
- 現況は健全（3 台とも `/mulukhiya/api/health` 全サブシステム OK・version 5.35.0）

#### 辞書台帳（2026-09-02 生成・本番 4 台）

- 🔓 **shallu の 🔴 直書き 🔴 死亡 2 本が台帳から消えた。**⚠ **新発見ではなく、
  2026-08-30 の置き換え（死んだ 2 本を復活させず、新設した「汎用」辞書
  `mstdn.b-shock.org/api/dic/v1/common.json` へ寄せる決着）が実機に出た形**。
  失効 GAS 2 本は `config/local.yaml`（mtime **2026-08-30 18:47**）から落ちており、
  旧内容は `local.yaml.bak.20260823` にのみ残る。shallu の現構成は `common.json`(9) ＋
  `service.json`(79) の 2 本。Sentry -2Q の最終発生 08-29 もこの変更より前で、以後の再発なし。
  ⚠ **#4658 自体はまだ open。**残りは台帳（スプレッドシート）の訂正で、**ユーザー作業**
- ⚠ **🟡 間欠の率が上がっている**（#4659）。母数の窓が 115 → 59 と違うので単純比較はできないが、
  `mstdn.b-shock.org/api/dic/v1/service.json` は shallu / vulcan で **11/59（約 19%）**（前回 1/116）
- ⚠⚠ **台帳そのものの整備・#4658 の進め方はユーザーが進める。**こちらは生成と差分の報告まで

#### ginseng-\* のピンのずれ（2026-09-02 判定）

**8 本すべてずれている。**⚠ **ただし規模の指標として読まない。**7 本は `ginseng-style` の
参照更新（v1.1.11 → v1.1.12）だけで、**モロヘイヤの実行時には 1 バイトも効かない**。

| gem | 判定 |
| --- | --- |
| `ginseng-core` `87cd033f` → `85d1c5b8`（11 コミット） | **① すぐ取り込む。**⚠ **ログの秘匿の穴が 4 件**（[[project_log-credential-exposure]] の直系）: URL の userinfo のパスワードが平文で残る（#589）/ IPv6 リテラルの URL がマスクを素通り（#601）/ zone id 付き IPv6 も同じ（#609）/ `mask_fields` の既定が狭い（#586）。ほかに `upload` のログの形（#578）。⚠ Windows Logger スタブの件（#602）はモロヘイヤには効かない |
| 他 7 本 | **③ 見送る。**差分は `ginseng-style` の参照更新のみ＝開発時の RuboCop 設定の話 |

⚠ `ginseng-style` 本体の v1.1.12 への追随は **PR #4674 が既に open**。
⚠⚠ ユーザーのコメントどおり **このリポジトリでは no-op ではない**（悲観固定は下限でもあるので、
`Gemfile.lock` の rubocop が引き上げられる）。

**ginseng-core は同日 `fc6f4aaf` で取り込んだ**（1.23.0 → **1.23.4**）。
`rake lint` 緑・`rake test`（harness 接続）**1280 tests / 0 failures / 0 errors / 159 omissions**、
他のロック済み gem の版は 1 つも動いていない。
⚠ **モロヘイヤ側に届くことを実機で確認**（[[feedback_fix-may-not-reach-through-ginseng]]）:
`Mulukhiya::Logger#mask_url` / `#mask` で userinfo のパスワード・IPv6 リテラル・zone id 付きの
3 パターンとも `[FILTERED]` になり、パスワードの無い URL とポート指定の URL は不変。

⚠⚠ **`bundle update` に `--conservative` を付けない（2026-09-02 に踏んだ）。**
git gem では **revision だけ進んで version が据え置かれた壊れた lock** ができる
（`85d1c5b` に進んだのに `ginseng-core (1.23.0)` と書かれ、実体は 1.23.4 なので
`bundle install` が「that version can no longer be found in that source」で止まる）。
**切り分けに要るのは `--conservative` ではなく引数で 1 本に絞ること。**


### 2026-08-28 セッション同期の記録

- **ブランチ**: `develop`。⚠⚠ **開始時点で `origin/develop` の CI が赤だった**（下記）
- **Dependabot**: open アラート 0 件
- **open PR**: 2 件。#4660（#4618 の P2）は**本日マージ**、#4661 は 5.36.0 のドラフト
- **Codex**: 直近 12 マージ PR ＋ open PR を横断走査。**未消化なし**（リアクション付与済み）
- **harness upstream チェック**: `last_checked` が 08-27 で **1 日しか経っていないのでスキップ**（既定 4 日）
- **chubo2**: `origin/main` と差分なし。open Issue は 27 件（前回 26 件から #205 が増）。
  最終 Issue 棚卸しは 2026-07-31 で **28 日経過＝ 30 日未満なのでスキップ**（次は 08-30 以降）
- **辞書台帳**: 再生成してコミット（chubo2 `84e4169`）。🔴 は前回と同じ 3 件で変化なし。
  ⚠ 🟡 間欠（#4659）は本日ぶん標本 47 回で 2 件（前回は 85 回中 14 件）。
  **日をまたぐ前の途中経過なので「直った」と読まない**
- ⚠⚠ **辞書台帳そのものの作業はユーザーが進める（2026-08-28 明示）。**
  こちらは**毎セッションの生成と差分の報告まで**。是正の段取りを先回りして提案しない
- **5.36.0 のスコープは確定済みの 8 件で締める。**#4663 / #4612 は次のマイルストーンへ繰越

#### 🔴 develop の CI が 4 日間赤のまま滞留していた（2026-08-28 是正）

**2026-08-23 13:01 の run を最後に、develop の CI は 08-27 の 5 本を含めてすべて赤だった。**

- 原因は **rubocop 1.90.0 が追加した `Style/DirectiveScope`**。単一の文を囲む
  `disable` / `enable` の対を検出するようになり、`config.rb` と `annict_service.rb` の 2 箇所が引っかかった
- ⚠⚠ **`Gemfile.lock` で rubocop を固定していても効かない。**CI の bundle install ステップは
  `bundle exec rake bundle:update` を回すので、**毎回その時点の最新へ解決し直す**
  （ログに `Fetching rubocop 1.90.0 (was 1.89.0)` が出ている）。**lock は CI の lint に対しては素通し**
- 🔴 **気づかれなかった理由**: 08-27 のコミットは**全部 docs だった**。コードを触っていないので
  「自分の変更のせい」の疑いが立たず、**誰も run を見なかった**。PR #4660 の赤も同じ原因だったが、
  PR の中身と結びつけられずマージが止まっていた
- 是正は `9cbb46d9`（`# rubocop:disable-next` へ書き換え・lock の rubocop も 1.90.0 へ）。
  ⚠ **`disable-next` は 1.90.0 で入った書式**なので、lock を上げずに書式だけ変えると逆に壊れる

⚠ **教訓: docs だけのコミットでも push 後に CI を見る。**上流の gem が勝手に上がる造りなので、
**こちらが何も変えていない日にこそ赤くなる。**

#### ginseng-\* 8 本を取り込んだ（2026-08-28・ピンのずれ 0）

**2026-08-27 の「整理が落ち着くまで待つ」判断は、待つ理由が消えたので解除した。**
`ginseng-style` セッションが **8/8 の出荷を完了**している（#4663）。

| gem | 版 | 中身 |
| --- | --- | --- |
| ginseng-core | 1.19.0 → **1.23.0** | Masking 5 件・HTTP 4 件・Logger 2 件 |
| ginseng-fediverse | 1.8.30 → **1.8.31** | `TagContainer.to_utf8` が妥当な UTF-8 の ASCII-8BIT を弾かない |
| ginseng-web | 1.3.46 → **2.0.0** | `Ginseng::Web::Sinatra` 削除の出荷 ＋ 事故構成タグ（`v1.4.0`〜`v1.4.4`）の追い越し |
| ginseng-postgres | 1.3.17 → **2.0.0** | 実行時の変更なし（タグ運びのみ） |
| ginseng-youtube | 2.0.1 → **3.0.0** | 同上 |
| ginseng-redis / piefed | 版は据え置き | 同上（revision のみ追随） |
| ginseng-style | v1.1.4 → **v1.1.10** | RuboCop 設定。⚠ **タグ → SHA 固定へ**（pooza/ginseng-style#75。タグは付け替えられる） |

- **gem 単位で `bundle update` し、そのつど `rake lint` / `rake test`**（1165 tests, 0 failures, 0 errors, 322 omissions）
- ⚠ **`ginseng-web` の major は公開クラスの削除だが、モロヘイヤは `Ginseng::Web::Sinatra` を参照していない**
  （Controller は `Sinatra::Base` 直継承）。⚠⚠ **rack / sinatra の依存の床は 1 文字も変わっていない**
- 併せて **#4617（gem が配る `cert:update` / `cert:check` の受け取り）をクローズ**。
  `Rakefile` に `Ginseng.load_tasks(environment: Mulukhiya::Environment)` を 1 行。
  ⚠ **`cert/cacert.pem` は持たない**（上流の推奨。更新の当番が増える）。`cert/` は .gitignore へ

#### rack 3.2 事故の制約をこちらへ引き取る（#4663・2026-08-28）

⚠ **`sinatra` / `rack` / `rack-session` / `tilt` の版は、いま `ginseng-web` の gemspec が決めている。**
モロヘイヤはこの 4 つを自分の `Gemfile` で宣言していない（`puma '~> 8.0'` だけ自前）。
⚠⚠ **ところが `ginseng-web` の `lib/` はこの 4 つを一行も使っていない**（`Ginseng::Web::Sinatra` を消した時点で理由が消えた）。

- **上限固定は実在した**（2026-01-24 に `sinatra ~>4.1.0` / `rack ~>3.1.14`）が、**2026-08-09 の #4508 で外れた**。
  🔴 **外れた原因は、上限の由来がどこにも書かれていなかったこと。**gemspec のコメントは
  一貫して `# CVE-2024-21510`＝**下限の理由**で、上限（2025-10 の事故）の理由は無かった。
  **記録されていた理由だけが保存され、記録されていなかった理由が落ちた**
- ⚠ **advisory はこの事故を知らない**（原因未特定で CVE になっていない）。
  `sinatra 4.2.0` は CVE-2025-61921 の修正版だが、**事故の版そのもの**

🎯 **① `token_mismatch` は本番 4 台で 0 件（2026-08-28 実測）。**
4 台とも `sinatra 4.2.1` / `rack 3.2.7`。`/var/log/mulukhiya-toot-proxy.log` のローテート済み
全世代（各 9 世代）＋ `/var/log/messages` を走査して **0**。

- ⚠ **`/var/log/messages` に 1 件ヒットするのは走査に使った `sudo` 自身の監査行**。自作自演なので 0 と読む
- **窓は 2026-08-19〜08-28 の 9 日間で、08-23（日）のニチアサ実況を含む**（＝年間で最も同時アクセスが多い時間帯）
- ⚠ sinatra 4.2.1 は 5.33.0（08-12 デプロイ）から本番に居るので、**08-12〜08-18 はログが流れて確かめられない**
- ⚠ **Sentry の 0 は根拠として弱い。**クライアント起因の 4xx は alert に上げない造り（#4603 / #4629）
- 🔴 **「再発していない」の実測にはなるが「4.2 系が安全」の証明ではない。**
  事故は 2 週間かけて顕在化した。**③ の同時アクセス回帰テストは要る**

残り: ②（`Gemfile` で 4 つを自分で宣言 → マージ → `ginseng-web` から削除の順。あちらは `3.0.0` になる）と
③（`verify_token_integrity!` は `app/` にしかなく `test/` に無い。2026-02 の 500 req × 2 並列は手動の一回きり）。

#### #4612 の「gem 側の対応待ち」は既に崩れていた（2026-08-28）

⚠⚠ **`Ginseng::HTTP#get` の `max_bytes` はもうある。**pooza/ginseng-core#526 は
`waiting:pr` を付けたままクローズされたが、**実装は #538 として別に着地していた**。
⚠ **本日の 1.23.0 で入ったのではなく、1.19.0（＝ #4616 を取り込んだ 2026-08-20）の時点で既にあった。**

- `MediaFile.download` は依然として二段構え（HEAD の `Content-Length` → 受信後の `body.bytesize`）で、
  `HTTP.new.get` に `max_bytes:` を渡していない
- ⚠ [media_file.rb:253](../app/lib/mulukhiya/media_file.rb#L253) の `max_bytes:` は**ログのフィールド名**。grep が引っかかるので紛らわしい
- ⚠ 載せ替えるときは **pinning（`request_validating_hops`）と両立することを webmock で確かめる**。
  gem 側は分岐が別経路なので、渡し忘れると黙って無効化される

#### Sentry 1X の内訳を取り直した（2026-08-28）

⚠ **直近 10 イベントは少なくとも 4 系統に分かれていて、過去コメントの系統（gem stub 欠損 / chubo2#41）は 1 件も入っていない。**

| 日時 (UTC) | server | 中身 |
| --- | --- | --- |
| 08-27 21:15 | zugoga | `bin/dqdai-official.rb` の `Net::ReadTimeout`（上流フィード無応答） |
| 08-25 22:08 / 08-18 22:09 | **`mulukhiya`** | exit 1024。シェルの `ignored null byte in input` ＋ `jq` の parse error |
| 08-03 22:29 | **`mulukhiya`** | exit 1024。`jq` の parse error のみ |
| 08-01 / 07-27 ×3 | zugoga | `bin/toei.rb` の `PG::Connection::Pollable#polling_connect_or_reset` |
| 07-22 ×3 | zugoga | `bin/tanpre_movie.rb` の `Ginseng::HTTP#get` |

- ⚠ **chubo2#41 を本イシューの代表として読まない。**あの系統は 2026-05-12 を最後に再発していない
- ⚠ **`server_name=mulukhiya` は本番 4 台のいずれでもない。**発生元の特定は次の同期へ持ち越し
- ⚠ 本文の `bin/*.rb` は **git 管理外**（[[project_mulukhiya-git-external-files]]）なので、リポジトリ側から原因を追えない

### 2026-08-28 セッション同期の記録（2 回目）

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。**CI は 5 本とも緑**
  （午前の `9cbb46d9` で `Style/DirectiveScope` を是正した効果が続いている）
- **Dependabot**: open アラート 0 件
- **open PR**: 1 件（#4661 = 5.36.0 のリリースドラフト）。#4660 は午前にマージ済み
- **Codex**: 直近 12 マージ PR ＋ open PR を横断走査。**未消化なし**（全件リアクション付与済み）
- **Sentry**: **新規なし。**最新イベントは 1X の 08-27 21:15Z で、午前の同期で内訳を取り直した分と同一
- **harness upstream チェック**: `last_checked` が 08-27 で **1 日しか経っていないのでスキップ**
- **chubo2**: `origin/main` と差分なし。open Issue 27 件（午前と同数）。Issue 棚卸しは 08-30 以降
- **辞書台帳**: 再生成してコミット（chubo2 `0915223`）。🔴 は**前回と同じ 3 件で変化なし**

#### ginseng-\* のピンのずれ（2026-08-28 2 回目の判定）

| gem | 判定 |
| --- | --- |
| `ginseng-style` `e5917622` → `6e2dcce9` | **③ 見送る。**差分は `docs/workflow.md` **1 ファイル +22/−1 のみ**（「Codex の指摘を後回しにするときの行き先」の運用文書）。⚠ **RuboCop 設定は 1 バイトも動いていない**ので、こちらの lint に影響しない |
| 他 7 本 | 同一 |

⚠ 午前に取り込んだ 8 本のうち `ginseng-style` だけが **SHA 固定**（タグは付け替えられるため。
pooza/ginseng-style#75）。**docs だけの前進で SHA を上げると、差分を読んだ痕跡だけが残って
lint の挙動は変わらない**ので、次にコード面の変更が入るまで据え置く。

#### 辞書台帳の 2 回目の生成で拾ったもの（#4659）

- 🟡 間欠の標本が **47 回 → 141〜142 回**まで伸びた。件数は 1〜2 件で横ばい
- 🔴 **`precure.ml/api/dic/v1/dic.json` は、この実行の実測で上流 GAS が `404 text/html` を返した。**
  台帳の「上流」列に 404 が出たのは初めてで、**#4659 の間欠 404 を probe が直接踏んだ形**
- ⚠⚠ **台帳そのものの整備はユーザーが進める。**こちらは生成と差分の報告まで（08-28 明示）

### 着地済み: #4654 コントローラ層の rescue を `report_error` に寄せる（2026-08-28・PR #4670）

**同じ「4xx を Sentry alert に上げない」判定の 4 系統目**（#4542 / #4594 / #4603 / #4629 の続き）。
**57 箇所**を `report_error` 1 本へ寄せた。

| 対象 | 従来 | 向き |
| --- | --- | --- |
| 最上位 `error` ブロック | 無条件 `e.alert` | 静か |
| `before` ブロックの `e.log` | Redis / Postgres 障害が**完全に無音** | うるさく |
| 読み系 bare `e.log` 41 箇所 | `/media` が全滅しても Sentry に出ない | うるさく |
| `e.status < 500 ? e.log : e.alert` 4 本 | 意味は同じ・複写だけ | 変化なし |
| `/program.ics` のクラス列挙 | `if e.is_a?(NotFoundError)` | ほぼ変化なし |
| 認証・書き込み系 bare `e.alert` 10 箇所 | 4xx でも alert | **静か** |

⚠ **「静かになる」向きの変更は 10 ルートだけ**（`/config/update` / `/mastodon/auth` /
`/misskey/auth` / `/annict/oauth_uri` / `/annict/auth` / `/spotify/oauth_uri` / `/spotify/auth`
(POST/DELETE) / `/spotify/currently_playing` / ui の `/oauth/callback`）。
いずれも冒頭が `raise NotFoundError unless <feature>?` と `raise AuthError unless sns.account` で、
**#4603 / #4629 が名指しした 2 クラスがそのまま alert に落ちていた**。Spotify は全台 OFF（#570）
なので、capsicum が `/spotify/oauth_uri` を叩けば 404 が毎回 Sentry に立つ形だった。

⚠ **代わりに失うのは「OAuth のトークン交換が全ユーザーで壊れた」の即時検知。**
それは `AuthError`（401）＝ #4629 が明示的に「alert しない」と決めたクラスなので、
**ステータスで判定する**という既定の方針に揃えた。方針を変えるなら現地に理由を書いて
allowlist へ入れる。

#### 例外は 1 つだけ

`WebhookController` の `post /admin` は `e.alert` のまま（署名不一致を黙らせない・#4603）。
**構造テストの allowlist に入れ、その `e.alert` が現存することも別テストで確かめている**
（allowlist が腐って形骸化しないため）。
型付きの `rescue Ginseng::GatewayError => e` / `rescue Ginseng::AuthError => e` 4 箇所は対象外
（上流の 4xx を 502 に潰さない等、ステータスでは決められない判断が現地にある）。

#### Codex P2: allowlist はファイル単位で切らない

⚠⚠ **構造テストの allowlist を `webhook_controller.rb` というファイル単位で持っていた。**
同じファイルに `post '/:digest'` / `get '/:digest'` が同居しているので、
**そちらが `e.alert` に戻されてもテストが通る**＝「`post '/admin'` だけが例外」という
テスト自身の主張を検査していなかった。`4fbb2464` で `{ファイル => {ルート => 本体}}` に絞った。

🎯 **allowlist を作ったら「許した対象の隣」が本当に検査されるかを別テストで押さえる。**
allowlist は書いた瞬間から検査範囲を削るので、**削りすぎに気づく仕掛けが同時に要る**。

⚠ **退行を実際に作って確認した。**`post '/:digest'` を `e.alert` に戻すと
`webhook_controller.rb:37 (post '/:digest') e.alert` で落ちる（修正前は通っていた）。
**「テストを直した」で終わらせず、直したテストが落ちることまで見る。**

#### テストで踏んだ 2 つの罠

- ⚠ **Sinatra の `raise_errors` / `show_exceptions` は環境で既定が変わる。**true だと
  **`error` ブロックへ入る前に例外を投げ直す**ので、テストでは両方を明示的に落とさないと
  「error ブロックのふるまい」を確かめたつもりで何も踏んでいない
- ⚠⚠ **Rack 3 では `rack.input` が任意**で、rack-test は省略する。省略すると `before` の
  `request.body.read` が `NoMethodError` で落ち、**before ブロックごと飛ぶ**
  （本番の Puma は必ず入れるのでテスト固有）。`e.log` に握られるので**気づきにくい**

### 2026-08-27 セッション同期の記録

- **ブランチ**: `develop`、`origin/develop` と同一・未コミット無し。5.35.0 リリース済みで 5.36.0 は未バンプ
- **Dependabot**: open アラート 0 件
- **open PR**: 0 件。**Codex は全件消化済み**（返信＋リアクション）。⚠ **直近 35 マージ PR を横断で
  リアクション 0 走査したところ、PR #4622 の P1 が 1 件だけ素通しだった。**返信（＝却下・指摘は初回
  コミットのスナップショットを見ていた）は 08-23 に置かれていたが 👎 が付いておらず、次の同期でも
  未消化と判定される状態だった。この同期で 👎 を付与して閉じた（[[feedback_codex-review-window-too-narrow]] のとおり）
- **Sentry**: 新規 5 件。**2 系統に分かれ、片方は実事象・未是正だった**
  - **MULUKHIYA-TOOT-PROXY-2V / 2T / 2S / 2R**（vulcan・2026-08-26T22:11〜22:19Z ＝ **08-27 07:11 JST**）
    — ダイスキー本番 53 分停止の巻き添え（Redis 接続拒否 ×3 ＋ Misskey ReadTimeout ×1）。
    原因は chubo の logrotate global `create 640 root adm` が非 root デーモンのログを殺す地雷で、
    **モロヘイヤ側は被害者**。是正・記録とも chubo2 側で完了済み（pooza/chubo2#202）。triage コメント済み
  - **MULUKHIYA-TOOT-PROXY-2Q**（shallu・7 件・08-24〜08-26）— `tagging dictionary fetch returned nothing`。
    ⚠ **実事象。#4573 が「運用側の是正で別途対応」としてスコープ外へ送ったまま、受け皿 Issue が
    起票されずにクローズされていた**（[[feedback_defer-requires-followup-issue]] の抜け）。**#4658 として起票**
- **⚠ shallu の related 辞書は 08-22 以降ずっと 2/3 が死んでいる**（実測）。当日の refresh 73 回すべてが
  `empty_sources: 2` で断続ではなく恒常。本番 4 台の比較で **壊れているのは shallu だけ**:

  | ホスト | sources | empty | entries |
  | --- | --- | --- | --- |
  | shallu | 3 | **2** | **83** |
  | zugoga | 5 | 0 | 1828 |
  | vulcan | 5 | 0 | 1828 |
  | gomander | 10 | 0 | 3957 |

  失効した 2 本は shallu からも手元からも **HTTP 200 + `text/html`** を返すので、経路ではなく
  GAS デプロイ側。**関連語タグ付けは美食丼で今も機能していない**（83 entries は残る 1 本ぶん）。
  ⚠ **#4573 の検知そのものは意図どおり動いている。**鳴っている中身が未是正なだけ
- **harness upstream チェック**（`last_checked` を 2026-08-27 へ更新）: Mastodon は v4.7.0 stable のままで
  `verified` と同一・新しい RC 無し。Misskey も 2026.7.0 stable のままで 2026.8.0-alpha.0 から進んでいない。**両系とも対応不要**
- **chubo2**: `origin/main` と差分なし。open Issue は 26 件（前回 24 件から #200 / #204 が増）。
  `docs/infra-note.md` の**最終 Issue 棚卸しは 2026-07-31 で 27 日経過**＝ 30 日未満なのでスキップ（次は 08-30 以降）。
  最終ドキュメント棚卸しは 08-23 で直近
- **ginseng-\* のピン**: ⚠ **8 本すべてずれている**（前回 08-23 の同期でも 8 本ずれ・7 本見送り）。判断は下の台帳

#### タグ辞書の追跡（2026-08-27・#4658 / #4659）

⚠⚠ **「他 3 台は 0 件」は誤りだった。**最初の確認で `tail -2` しか見ておらず、直近 2 回がたまたま
健全だった zugoga / vulcan / gomander を「問題なし」と報告した。**本日ぶんの全数を取り直したら
3 台とも欠けていた。**辞書の健全性は**分布で見る**（`empty_sources` を `sort | uniq -c`）。

**2 つの別事象が重なっている。混同しない。**

| | #4658 | #4659 |
| --- | --- | --- |
| 症状 | URL 自体が死んでいる | 生きている URL が時々 404 |
| 対象 | **shallu だけ** | **gomander / zugoga / vulcan** |
| 頻度 | 恒常（74/74） | 間欠（gomander 38% / vulcan 15% / zugoga 10%） |
| 直し先 | GAS の再デプロイ＝**運用側** | 取得とキャッシュ＝**製品側** |

- **#4658**: shallu の `dics` 3 本のうち 2 本が**生の `/exec`（デプロイ ID 直書き）**で失効。
  ⚠ **生の `/exec` を直書きしているのは本番 4 台でこの 2 本だけ**で、他はすべて
  `precure.ml/api/dic/...` などの**名前付きパス経由**。デプロイ ID は再デプロイのたびに変わるので直書きは無防備。
  ⚠ **置き換え先は存在しない**（`mstdn.b-shock.org` の他パス総当たり・生きている GAS への `?action=` 総当たり・
  3 リポジトリと全 git 履歴の検索、いずれも空振り）。⚠ **中身も外から復元できない**
  （syslog 9 日ぶんの全期間で `words: 0`＝成功記録が無い）。**ここから先は Google アカウントの操作**。
  **2026-08-27 ユーザー判断: GAS を作り直すので config は触らない**（2 行を落とす案は取らない）。
  新 URL が出たら**名前付きパス経由に寄せて**反映する
- 🎯 **原因は Rhino ランタイムの廃止だった（2026-08-27 特定）。**死んだ 2 本が返す HTML の中身は
  「**実行に失敗しました。Rhino ランタイムは非推奨となり、サポートが終了しました。**」で、
  ⚠ **デプロイは消えておらずアクセス権も変わっていない。スクリプトもスプレッドシートも無傷**。
  **やることは作り直しではなく V8 への移行 + 再デプロイ**。⚠ **「中身は復元できない」は
  外部から取得できないという意味に限る**（プロジェクトを開けば残っている）
  - ⚠ **shallu の `local.yaml.bak`（2026-02-22）の `dics` は現在とまったく同じ 2 本**（キー名だけ旧称
    `type: relative`）。**URL が古くなったのではなく Google 側の仕様変更に置いていかれた**形
  - **本番 4 台が引く GAS のうち Rhino のまま残っていたのはこの 2 本だけ**（他 11 本は JSON を返す）
  - 🎯 **死んだ 2 本は GAS エンドポイント台帳のどちらにも載っていない（2026-08-27）。**
    台帳は Google スプレッドシート 2 枚（キュアスタ！ / delmulin.com）で、
    「シート → 公開エンドポイント → GAS デプロイ」を対応づけたもの。⚠ **台帳に無いものは
    棚卸しの対象にならず、`local.yaml` の生の `/exec` 直書きだけではどこからも辿れない**＝
    **これが誰にも気づかれずに腐った理由**。詳細と訂正リストは #4658 のコメント、
    台帳そのものの扱いは MEMORY の `reference_gas-endpoint-registry`
  - ⚠ **台帳自体も実態からずれている**（5 行で nginx の 302 先と食い違う・`サービス` の行は
    台帳側の URL が死んでいて 2 枚に重複掲載）。⚠ **台帳の GAS URL を鵜呑みにしない。**
    実際の転送先は `curl -s -o /dev/null -w '%{redirect_url}' <エンドポイント>` で取る
  - ⚠ **Drive コネクタではセルを編集できない**（`update_file` はタイトルと配置場所のみ）。訂正は手作業
- ⚠⚠ **美食丼の辞書構成が「他 3 台より痩せている」は誤り（2026-08-27 ユーザー指摘・提案の抑制）。**
  **美食丼はテーマのない汎用サーバー**で、キュアスタ！やデルムリン丼のような作品辞書を自前で持つ
  必要がない（`RemoteTagHandler` から提供される分で足りる）。**他 3 台と揃える提案をしない**
- **#4659**: `/api/dic/*.json` は**すべて GAS への 302 リダイレクト**だった（実測）。
  ⚠ **`/api/dic/*.json` は 11 本すべてが GAS への 302 だった。**ホスト名が違っても実体は Google で、
  **空振りするのは GAS 経由の辞書だけ**（モロヘイヤ自身が出す `annict/episodes` は 3 台とも 0 回）。
  gomander の本日: `precure.json` 15/78・`dic.json` 9/78・`v2/fairy.json` 8/79 ほか。
  ⚠ **スクリプト単位でも語数でも説明しきれない**（7 語の `common.json` は 0 回、349 語の
  `precure.json` は 15 回、485 KB の `dic.json` は 9 回）。**単発では踏めない**（手元から 8 連続は全部 200）。
  ⚠ **`discardable?` は「全滅したときだけ」前回値を残す fail-open なので、1 本だけ欠けた回は
  痩せた辞書でそのまま上書きされる**（gomander の entries が 3957 → 1814）。
  ⚠ **キュアスタ！のニチアサ実況に直結する**（[[project_nichiasa-window-is-the-product]]）
- ⚠ **読み辞書の GAS が全 4 台で 403 を出しているのは無害。**`HEAD` プリフライトに GAS が
  対応していないだけで、後続の `GET` は 302 → 200 で成功している。**これを障害と読まない**

#### ginseng-\* ピンのずれの判断（2026-08-27）

> ⚠ **この判断は 2026-08-28 に解除済み**（8 本とも取り込み・ピンのずれ 0）。以下は当日の記録として残す。

⚠⚠ **8 本すべてずれているが、取り込まない。整理が落ち着くまで待つ（2026-08-27 ユーザー判断）。**
**ginseng-style を導入してから ginseng 系 gem が活発に整理されている最中で、いま取り込むと二度手間になる。**
整理は向こうの都合で動いているので、**いま `bundle update` しても次の整理でまた上げ直すことになる**。
⚠ **次の同期でも「ずれている」を取り込みの根拠にしない**（[[feedback_no-false-urgency]]）。
**内訳を読んで台帳に残すところまでやり、取り込みは提案しない。**
5.36.0 のスコープが未確定でバージョンバンプもしていないため、`bundle update` は
スコープ確定と同じサイクルに乗せる。**次の同期で同じ調査をしないために内訳を残す。**

- **ginseng-core `1.19.0` → `1.23.0`（②・優先度は高い）** — ⚠ **モロヘイヤが触る面に当たるものが多い**:
  - `Masking`: **#580 URL のパスに埋まった資格情報**・**#582 文字列の途中に埋まった URL**・
    #587 不正バイト列で `ArgumentError`・#591 ASCII 非互換エンコーディング・#592 マスクのリストが
    `Config#reload` に追随しない。⚠ **[[project_log-credential-exposure]] と同じトラックの続き**で、
    #4616 で取り込んだ 1.19.0 より後に 5 本積み上がっている
  - `HTTP`: #568 別オリジンへのリダイレクトで `basic_auth` / `digest_auth` を落とす・#576 `cookies:` も同様・
    #569 `post` / `put` / `delete` / `upload` でも `host_validator` を効かせる・#569 `Location` 付きの 304 を追わない。
    ⚠ **#4524（SSRF allowlist）と同じ面**
  - `Logger`: #499 の残り（`info` / `error` もブロック形式を受ける）・raise していない例外でバックトレース展開が落ちる
- **ginseng-fediverse `1.8.30` → `1.8.31`（②）** — `TagContainer.to_utf8` が **中身が妥当な UTF-8 の
  ASCII-8BIT を弾いていた**のを是正（pooza/makoto2#171）。⚠ **#4642 / PR #4644 で入れた
  「上書きが検査を迂回する」の直後の面**なので、取り込み時は本体側のテストと突き合わせる
- **ginseng-web / postgres / redis / youtube / piefed / style（③ 見送り）** — 中身は
  `ginseng-style` のタグ固定（`main` 参照 → `v1.1.x`）と CI matrix の Ruby 版揃え、
  タグを打つ workflow の追加のみ。**実行時の挙動は変わらない**
- ⚠ **ginseng-style 側が 2026-08-27 に「4 gem に計 8 版ぶんの出荷が滞留」を実測して
  タグ打ちを composite action 化している**（pooza/ginseng-style#65）。向こうのセッションが
  動いている最中なので、`bundle update` はそれが落ち着いてからでよい

## リリース済み: 5.35.0（2026-08-23）

**本番デプロイ: 4 台完了**（2026-08-23、shallu → zugoga → gomander → vulcan の順。
全台 version 5.35.0 / health 200（全サブシステム OK）/ `yjit_enabled: true` / Ruby 4.0.6 /
monit 復帰確認済み）。ステージング 4 台も同版。

⚠ **Mastodon 本番 3 台には `/mastodon/capabilities/media_update: true` を入れた**
（nginx の map は 2026-08-05 に是正済み）。`/about` の `features.media_update` が 3 台とも true。
vulcan は Misskey なので false（仕様どおり）。

**主軸は #4621（ALT 編集の完遂）。**[5.35.0 マイルストーン](https://github.com/pooza/mulukhiya-toot-proxy/milestone/633?closed=1)。

⚠ **経緯**: 08-22 時点でマイルストーンに入っていたのは**ユーザーが「入れてほしい」と指定した
3 件だけ**で、**全体スコープは未確定**だった（2026-08-23 ユーザー指摘）。
⚠ **マイルストーンの中身を数えて「スコープは N 件」と書かない。**指定分と、合意して積んだ分は別物。

**2026-08-23 に「5.34.0 レビュー由来の受け皿の小粒（size:S）を足す」で確定**（ユーザー判断）。

指定分（08-22）:

| Issue | 状態 | 主眼 |
| --- | --- | --- |
| #4621 (S) | ✅ **クローズ済み**（2026-08-23・実 PUT で 200 と ALT 反映を確認） | ALT 編集の PUT が Mastodon で 405（主軸） |
| #4636 | ✅ PR #4637（2026-08-23 マージ） | `features.media_update` を `/about` に足す |
| #4584 (M) | ✅ **再現しなくなった**（2026-08-23・クローズ候補） | harness で `RemoteTagHandlerTest` の キュアスタ! タグが reject される |

08-23 に合意して積んだ分（すべて size:S）:

| Issue | 状態 | 主眼 |
| --- | --- | --- |
| #4632 | ✅ PR #4641（2026-08-23 マージ） | `/media` のページ送りが境界で 1 件飛ばす |
| #4633 | ✅ PR #4650（2026-08-23 マージ） | webhook の添付が黙って落ちる 2 件 |
| #4630 | ✅ PR #4648（2026-08-23 マージ） | ログの秘匿の穴 2 件（例外メッセージ内の URL / blocks・attachments） |
| #4629 | ✅ PR #4646（2026-08-23 マージ） | 番組表編集 5 本のクライアント起因 403/404 が `e.alert` |
| #4631 | ✅ PR #4647（2026-08-23 マージ） | ALT 編集の内部 fetch 失敗が 404 に潰れ alert 抑止にも乗る |
| #4603 | ✅ PR #4646（2026-08-23 マージ） | 存在しない digest への webhook POST が alert される（#4629 と同型・**5.33.0 の受け皿**） |
| #4634 | ✅ PR #4645（2026-08-23 マージ） | `api.md` の追随漏れと廃止語の残存 5 件 |
| #4619 | ✅ PR #4640（2026-08-23 マージ） | catalog の `only_person` subset 検証が偽陽性になりうる（**media_catalog track**） |

⚠ **#4628（M・タグ辞書の観測性）と #4635（M・構造改善 8 件）は入れていない。**小粒に絞る判断。

⚠ **#4603 は 5.33.0 レビューの受け皿。**#4629 が「3 系統目」と書いているとおり同型
（クライアント起因の 404 が `e.alert` に落ちる）なので、まとめて直すほうが安い。

- **#4621 bug: ALT 編集の PUT が Mastodon で 500 → 405（主軸・size:S・2026-08-22 に 5.34.0 から繰越）** —
  capsicum#121 の前提。**同じ経路で 2 回続けて別の欠陥を踏んだ**もので、5.34.0 では**上流 PUT が
  405 のまま**着地させられなかった
  - ⚠⚠ **「急ぎではないから送った」ではない。**⚠ **急ぎ**（capsicum 側で issue が挙がってから
    **数か月未解決**）。送った理由は **5.34.0 の枠に収めるのを諦めた**ことだけで、着地に
    pooza/ginseng-fediverse#254 のマージが要り、**もう一度 ginseng 側をせっつくのは避ける**という
    判断をしたため（2026-08-22 ユーザー明示）。**優先度は下げていない**
  - **欠陥 1（着地済み・5.34.0 に載る）**: `flatten_media_attributes` が `media_attributes[0][id]=...` と
    **数字の添字**で form-urlencode していた。Rack / Rails 側で `fields_for` 形式の Hash になり配列にならず、
    Mastodon が `TypeError` ＝ **500**。pooza/ginseng-fediverse#253（1.8.29）で JSON 化して解決
  - **欠陥 2（未着地・#254 待ち）**: **`update_status` だけが `create_headers` を通していない**。
    そのため**モロヘイヤ自身の PUT が `X-Mulukhiya` を名乗らず**、nginx の map のキーが
    `PUT::media_update`（**:3008 へループ**）か `PUT::`（**reject → 405**）になる。
    ⚠ `fetch_status` / `fetch_status_source` は通しているので 200 で返り、
    **「補完は成功するのに PUT だけ落ちる」**という非対称になる
  - ⚠ **本番でも同じ 405 のはず。**本番 3 台の map も Purpose を含む 3 要素キー。
    #4474 を 2026-08-05 に直した時点では capsicum#121 が未実装で**誰も通していなかった**ため
    表に出ていなかっただけ。**ステージング固有の話ではない**
  - ⚠ **2026-08-23（2 回目の同期）で pooza/ginseng-fediverse#254 のマージを確認した。**
    `main` は **1.8.30**＝`MEDIA_UPDATE_FEDIVERSE_VERSION` と同値。**残るのはこちら側の取り込みと実機確認だけ**
  - **`bundle update ginseng-fediverse`（1.8.29 → 1.8.30）は 2026-08-23 に取り込み済み**（PR #4643）。
    `rake lint` / `rake test`（1121 tests・0 failures・0 errors）とも緑。
    ⚠ **取り込んだだけでは `/about` の `media_update` は false のまま**（capability の既定が
    fail-closed なので、サーバーごとの opt-in が要る）。**「gem を上げた＝動く」ではない**
  - ⚠ **既存のゲートのテストは 8 件とも `Gem.loaded_specs` を差し替えて見ており、
    「実際のピンが要件を満たしているか」を 1 件も見ていなかった。**差し替えないケースを 1 件足した
    （`test_pinned_fediverse_satisfies_gate`）。ゲート定数を 99.0.0 にすると落ちることを確認済み
  - **ステージング 4 台へのデプロイは 2026-08-23 に完了**（下の専用節を参照）。**dev24 / dev25 / dev26 とも
    `/about` の `features.media_update` が `true`**。⚠ **残るのは capsicum と同じ実 PUT の確認だけ**
  - **残作業**: ~~#254 マージ~~ → ~~`bundle update ginseng-fediverse`（1.8.30）~~ → ~~dev24 再デプロイ~~ →
    capsicum と同じ PUT で **200 と ALT 反映**を確認 → クローズ
  - ⚠ **検証用の投稿は dev24 に残してある**（`117137204800272266`・visibility=direct・
    CW ＋閲覧注意＋添付 1・ALT は「変更前の説明」のまま）。
    ⚠ **トークンは revoke 済み**なので再検証時は作り直す（`test` アカウントで
    `Doorkeeper::AccessToken` を発行 → 使用後 revoke）
  - **関連して起票**: pooza/chubo2#188（ステージング 3 台の nginx 断片が本番と乖離。
    ⚠ **dev26 は #4474 修正前のままで外部 PUT が常に 405**・3 台とも map が `localhost`）


### 着地済み: #4636 `features.media_update` を `/about` に足す（2026-08-23・PR #4637）

capsicum が ALT 編集の導線を出してよいかの判定フラグ。**モロヘイヤの版番号では判定できない**
（同じ `5.34.0` でも刺している ginseng-fediverse のピン次第で動いたり動かなかったりし、
capsicum 側からは観測できない）ため、**gem の版を実行時に見るゲート**にした。

- 前提は **2 つ**あり、**どちらもモロヘイヤの版番号では判定できない**:
  1. **nginx の経路**（map が Purpose を含む 3 要素キーへ是正済みか・#4474）。モロヘイヤからは
     観測できないので `/mastodon/capabilities/media_update` の **opt-in** として受ける。
     ⚠ **既定は `false`**（未是正のサーバーが実在する＝ pooza/chubo2#188。Codex P2 の指摘で
     `true` 既定から是正した。「gem を上げただけで動くと名乗る」のは fail-closed に反する）
  2. **gem の版**。`ControllerMethods::MEDIA_UPDATE_FEDIVERSE_VERSION`（`1.8.30`）と
     `Gem.loaded_specs['ginseng-fediverse'].version` を比較する
- 定数化＋「**実際にブロックする**」正テスト（1.8.29 → false / opt-in なし → false）は
  [[feedback_fail-open-guard-footgun]] の形
- ⚠ **Misskey は常に false。**ALT 編集の経路（`PUT /api/:version/statuses/:id`）は
  `MastodonController` にしか無いので capability を置いていない
- ⚠ **「分からない」は false へ倒す。**フラグ欠落・古い gem・gem 未ロードのいずれも false。
  壊れる側の代償が「投稿から添付が全部外れ CW も消える」（#4589）ため
- ⚠ **現行ピン（1.8.29）＋ opt-in なしで false のまま出る。**true にするには
  **① #254 の着地 → `bundle update ginseng-fediverse` と ② 各サーバーの `local.yaml` へ
  `/mastodon/capabilities/media_update: true`** の両方が要る。②は nginx の map を
  確認してから（本番 3 台は 2026-08-05 に是正済み・ステージング 3 台は未是正）
- ⚠ **デプロイ手順に ② が要る。**Mastodon 3 台（shallu / zugoga / gomander）が対象。
  vulcan は Misskey なので対象外。false のまま出荷すると capsicum は導線を出さない

### 着地済み: #4632 `/media` のページ送りが境界で 1 件飛ばす（2026-08-23・PR #4641）

`has_next` を見るために取得件数へ +1 して SQL へ渡していたのに、**OFFSET もその `limit`
（= ページ幅 + 1）を基準に計算していた**。既定 100 件なら page=2 が 101 件目から始まり、
**100 件目がどのページにも出ない**。WebUI の無限スクロールは page 方式なのでそのまま欠落する。
取得件数とページ幅を別のキーで渡す形（`catalog_offset`）にした。⚠ **両系とも同じ誤り**。

- ⚠⚠ **ハーネスの既定 seed では、この経路が丸ごと omission になっていた。**catalog SQL は
  **設定上の test_account を除外する**ので、`test` の media 10 件は載らず、残るのは `seed` の
  **1 件だけ**。`has_next` が false になり `test_catalog_page_offset_matches_cursor` が omit される。
  **v5.33.0 から入っていたバグが、ハーネスで一度も落ちていなかった**のはこれが理由
- media を仕込めば**修正前のコードで既存テストが落ちる**ことを確認した（cursor 経由と page=2 が食い違う）。
  seed 拡充の要件と仕込み方は pooza/chubo2#64 へコメント済み
- ⚠ **omit の理由が書いてあっても「検証できている」ことにはならない。**
  precondition omit は**カバレッジの穴として数える**（#4503 の omission 上限と同じ趣旨）

### 着地済み: #4619 `only_person` は「絞り込みが効いていること」を直接見る（2026-08-23・PR #4640）

subset 検証は「絞り込み無しの**最新 10 件**」を母集合として扱っていた。最新 10 件に bot / service が
1 件でも混ざると only_person 側はより古い Person で埋めるので、**SQL が正しくても成り立たない**。
主眼を「返ってきたアカウントが全部 Person か」の直接検証へ移した。

- ⚠ **「テストが新しい欠陥を捕まえるか」を harness で実証した。**`actor_type = 'Service'` の
  アカウント＋添付を DB に仕込み、`only_person` の条件を無効化すると新テストは
  **`botty is not a person`** で落ちる。**このとき subset 側は落ちない**＝旧テストの取りこぼしを
  再現できた。⚠ **仕込みは `jsonb_populate_record(NULL::table, to_jsonb(row) || overrides)`**
  でテンプレート行から複製すると速い（Mastodon の accounts / statuses / media_attachments は必須列が多い）
- ⚠ **`docker exec` に `-i` が要る。**付け忘れると psql に heredoc が渡らず、
  **エラーも出さずに何も実行されない**（「実行したのに状態が変わらない」で 1 往復溶かした）
- **Codex P1 / P2 が 2 件とも実バグ**: Misskey の `user` テーブルに `userHost` は無い
  （ローカル判定は `user.host IS NULL`。`userHost` を持つのは `note` / `drive_file` 側だけ）。
  下限比較は「返る `:id` が並び順のキー」に依存するので **Mastodon 限定**
- ⚠ **CI の omission 上限を実測へ更新した**（mastodon 321→322 / misskey 310→311）。
  **テストを増やしたら必ず超える**ので、増やす PR では同時に上げる

### #4584 は再現しなくなった（2026-08-23・クローズ候補）

**Mastodon / Misskey の両ハーネスで `RemoteTagHandlerTest` を 3 回連続実行し、6/6 緑。**
⚠ **キャッシュを温めた状態で見た**（本 Issue は「Mastodon はキャッシュが空の 1 回だけ通り、
温まると落ちる」型だったため）。Misskey は当時 3/3 失敗だったので明確に反転している。
harness フル実走（Mastodon）も **1192 tests / 0 failures / 0 errors**。

- 効いたのは 5.34.0 の **#4583**（辞書キャッシュに署名と TTL）か **#4573**（リモート辞書の
  200-with-HTML）と見られるが、⚠ **切り分けていない**（同じリリースで両方入った）。
  `reject` の 3 条件のうちどれが `キュアスタ!` を落としていたかも未特定
- ⚠ [[project_harness-zero-error-goal]] の「両系エラー 0」は**この時点で達成**している

### media_catalog track の現在地（2026-08-23 更新）

⚠ **Gate 2 の overlay flip の追跡先が消えていた。**#4351 は 2026-08-20 にクローズされたが、
確定した手順のうち **3（dev26 で機構確認）・4（zugoga の overlay を true）・5（24 時間観測）が未了**。
5.34.0 が本番 4 台へデプロイ済み（2026-08-22）＝ **前提は満たされている**ので、
**#4639 として起票し直した**。

- ⚠ **クローズ済み Issue に手順だけ残っている状態を作らない**（[[feedback_defer-requires-followup-issue]] の趣旨）。
  実装が着地しても**オペが残っていれば受け皿が要る**
- 残りの track: #4352（shallu / gomander 横展開・M）/ #4353（migration 恒久化・M）/
  #4375（Misskey 側・L）/ #4618（rollback 信号の穴・M）/ #4323（index 見直し）

### 2026-08-23 セッション同期の記録

- **Codex** は open PR 0 本／直近マージ 8 本を横断。**PR #4622 の P1 が未消化で残っていた**ので処理した
  （👎 ＋ 返信）。指摘は**初回コミット（`a70978df`）時点のスナップショット**を見たもので、
  同じ PR の `6c008232` で `bundle update ginseng-fediverse`（1.8.29）が入っており既に解消済み。
  ⚠ **「マージ済み PR だから消化済み」ではない。**Codex はレビュー時点のツリーしか見ないので、
  **同一 PR 内の後続コミットで解決した指摘が未返信のまま残る**
- **Dependabot** 0 件。**chubo2** は差分なし（open Issue に #192〜#194 が増えているが chubo2 セッションの持ち物）
- **ginseng-\* のピンのずれ**: **8 本すべて「同一」**。前回（08-22）に読んだうえで全部乗せた直後なので想定どおり
- **Sentry** 新規 2 件 **-2N / -2P**（`RedisClient::CannotConnectError`・`redis://localhost:6379/3`・
  2026-08-22T09:49 に **-J** と同時発火）をトリアージ。⚠ `server_name=instance-20220704-2044` /
  `release=5.34.0` ＝ **姉妹サーバー管理人（Oracle 無料枠）のモロヘイヤ**で pooza 本番 4 台ではない。
  **-2M（08-21・同一ホスト・5.31.0）と同型**の Redis 再起動パターンなので #4543 の群へ合流させた
  （コメント記録済み）。⚠ **向こうは既に 5.34.0 へ上がっている**
- **§6-2 chubo2 Issue 棚卸し**は最終 2026-07-31 で 30 日未経過のためスキップ（次回は 2026-08-30 以降）。
  **§8 harness の upstream チェック**は `last_checked` 2026-08-21 で 2 日のためスキップ（次回は 2026-08-25 以降）




### 着地済み: #4621 ALT 編集の完遂（2026-08-23・クローズ）

**dev24 に対し capsicum と同じ外部 https 経路で実 PUT を投げ、200 と ALT 反映を確認してクローズした。**

| | 結果 |
| --- | --- |
| ALT | ✅ 更新された |
| 添付 | ✅ **1 件のまま**（#4589 の「全部外れる」退行なし） |
| CW / 閲覧注意 | ✅ 保持 |

- 欠陥 1（500）＝ `media_attributes` の JSON 化・pooza/ginseng-fediverse#253（1.8.29・5.34.0 で着地）
- 欠陥 2（405）＝ `update_status` だけ `create_headers` を通していない・#254（1.8.30・PR #4643）
- ⚠ **検証用トークンは revoke ＋ Doorkeeper アプリごと destroy 済み**、一時ファイルも削除済み。
  **トークンをセッションの出力に出さない**（リモート内の 0600 ファイルに置いて使い、最後に消す）
- 🔴 **モンキーテスト用に dev24 へ別のトークンが生きている**（2026-08-23 設置）。
  `~mastodon/alt_try.sh` ＋ `~mastodon/.alt_try_token`（0600）／`~mastodon/.alt_try_ids`。
  Doorkeeper アプリ名は `alt-try`。**#4642 / #4621 のモンキーテストが済んだら revoke ＋ destroy する**
  （`app.access_tokens.each(&:revoke)` → `app.destroy!` → 3 ファイル削除）。
  ⚠ **ALT 編集は Mastodon の WebUI からは試せない**（`X-Mulukhiya-Purpose` を付けないので
  nginx が #4474 の設計どおり 405 で弾く）。capsicum かこのスクリプトを使う

### 着地済み: #4642 TagContainer の上書きが UTF-8 検査を迂回（2026-08-23・PR #4644）

⚠⚠ **gem を上げただけでは届かない形の実例。**1.8.30 が `TagContainer` の入口に検査を入れたのに、
**こちらが `self.scan` を上書きしていて基底を呼んでいなかった**ため、**タグ抽出の主経路が
丸ごとガードを迂回していた**。

```
                     修正前                        修正後
scan(不正バイト列)   ArgumentError                 Ginseng::ValidateError
new([不正バイト列])  ArgumentError                 Ginseng::ValidateError
scan(Shift_JIS)      Encoding::CompatibilityError  変換されて通る
```

- **上書きは基底から `to_utf8` を抜いただけの同一実装**だったので削除した。`new` はレシーバの
  クラスを指すため挙動は変わらない
- `initialize` も `super` の前に `sub` を掛けており、`sub` は不正バイト列で `ArgumentError` を
  上げるので基底の `add` の検査へ届く前に落ちていた。先に `to_utf8` を通す
- ⚠ **`filter_map` の `.presence` は残す。**空白だけの語を落とすのはこちら固有で、
  基底の `normalize` は空白を残す
- ⚠⚠ **テストは DB を要求しない位置に置いた。**隣の `TagContainerTest` は
  `Environment.dbms_class&.config?` で**丸ごと omit される**ので、そちらに書くと一度も走らない
  （#4632 で踏んだカバレッジの穴と同型）
- ⚠⚠ **omit されている 4 件は dev24（DB あり）で実走できる。**`ruby bin/test.rb tag_container` が
  **8 tests / 0 omissions** で緑。**上書き削除が通常のタグ抽出を壊していないことは、ここで初めて
  確認できた**。ローカルの緑だけで判断していたら分からなかった
- **クローズしていない**。通常のタグ抽出はモンキーテスト可能なので、実投稿での確認待ち
  （[[feedback_issue-close-by-monkey-test]]）


### 着地済み: 5.34.0 レビュー受け皿の小粒 6 件（2026-08-23）

⚠ **Codex が 5 本すべてに指摘を出し、うち 4 件が実バグだった。**「小粒だから軽い」ではない。

| Issue | PR | Codex |
| --- | --- | --- |
| #4634 docs | #4645 | P2（実指摘） |
| #4603 / #4629 obs | #4646 | **P1（実バグ）** |
| #4631 obs | #4647 | **P1（実バグ）** |
| #4630 security | #4648 | **P1（実バグ）** |
| #4633 bug | #4650 | **P2（実バグ）** |

#### 共通ヘルパへ寄せた: クライアント起因の 4xx を alert に上げない（#4603 / #4629）

**同じ方針が 3 系統で別々に書かれ、そのたびに取りこぼしていた。**#4603 は
`NotFoundError`、#4629 は `AuthError` と `NotFoundError` が `else` へ落ちて alert。

- ⚠⚠ **例外クラスの列挙で判定しない。**取りこぼしの原因がまさにそれ。
  `Controller#report_error` / `#client_error?` を新設し**ステータスで判定する**
- ⚠ **`status` を持たない例外は alert 側へ倒す**（モロヘイヤ自身のバグを黙らせない）
- ⚠ **`post '/admin'` は据え置き。**署名検証の失敗を黙らせたくない
- 🔴 **Codex P1（実バグ）**: `Webhook.create` は全例外を握って nil を返し、
  `verify_webhook!` がそれを 404 に変換する。**DB 障害で全 webhook が落ちている
  状態が 4xx に化けて無音**になっていた。⚠⚠ **抑止を入れた側が観測性を落とす**
  という、この PR が直そうとしていた型そのもの。`Webhook.create!` を足して分離

#### 内部 fetch の失敗をクライアントの 404 と区別する（#4631）

`InternalGatewayError` を新設（`ForeignGatewayError` と同じ形）。透過を拒んで
502 + 自前の文言に倒し、**silent 判定を無条件に外す**。

- 🔴 **Codex P1（実バグ）**: ⚠⚠ **一律に付け替えたのが誤り。**
  `fetch_status_source` / `fetch_status` はクライアントのトークンで叩くので、
  「投稿が消えている」「トークンが切れている」は**本当にクライアント起因の 4xx**。
  一律だと**古い投稿を編集しただけで 502 と Sentry**が出る
- **付け替えるのは 2 つだけ**: ① 5xx・接続失敗（クライアントの操作では作れない）
  ② **1 本目が通ったのに 2 本目だけ落ちる非対称**（投稿が無いなら両方 404 になる）。
  ⚠ **②は #4621 の症状そのもの**（「`/source` は 200 なのに `fetch_status` だけ落ちる」）

#### ログの秘匿の穴（#4630）

- **例外メッセージへ URL を埋めると `mask_url` が効かない。**`URL_PATTERN` を
  `\A` アンカーで見るので、効くのは**値そのものが URL の文字列**だけ。
  ⚠ **v5.33.0 には無く 5.34.0 の差分で新設された穴**
- **`scrub_log_params` がトップレベル走査だけ**で、Block Kit の本文は入れ子の中。
  ⚠ **同じ本文を `text` で送れば伏せられるのに `blocks` で送ると平文**
- ⚠ **深さで打ち切る。**外部 JSON なので際限なく潜るとスタックを掘り尽くせる。
  **打ち切りは落とす側へ倒す**（読めない深さを平文で通すより伏せる）
- 🔴 **Codex P1（実バグ）**: `SlackWebhookPayload#format_attachment` は
  `pretext` / `author_name` / `title` / `text` / `fields[].value` / `footer` を
  **すべて本文へ組み立てる**。`text` だけ伏せても残りが平文だった

#### webhook 添付の check-then-act（#4633）

判定がダウンロード + アップロードの**前**にあり、`Concurrent::Array` は `push` を
原子化するが判定は守らない。`AtomicFixnum` で**枠を先に確保**する形にした。

- 🔴 **Codex P2（実バグ）**: ⚠⚠ **`Parallel.each` で候補を「配る」と、枠切れで
  skip した候補は二度と戻らない。**先頭が枠を全部押さえ 1 本が失敗して枠を返しても
  拾い手がいない。**実測（候補 5・枠 4・スレッド 16・先頭が 50ms 後に失敗）で
  配る形＝3 枚 / 取りに行く形＝4 枚**。`Queue` から取りに行く形にした
- ⚠⚠ **失敗を即座に起こすテストでは旧実装でも通ってしまう。**上限超過は
  「受け取ってから」判るので、**遅延ありでないと条件を作れない**
- ⚠ **送信側へレスポンスで返す半分は #4649 へ送った。**`Handler#summary` が
  `result` と `errors` を混ぜており Reporter から取り出せず、そこは全ハンドラ共通で
  通知のレンダリングにも使われるため size:S の枠を超える

#### 手順の知見

- ⚠ **PR review コメントのリアクションは `repos/{owner}/{repo}/pulls/comments/{id}/reactions`。**
  PR 番号を挟む形（`pulls/{number}/comments/{id}/reactions`）は **404** になる
- ⚠ **テストで `@handler` に代入しない。**`TestCase#teardown` が `@handler&.clear` を
  呼ぶので、`allocate` した（ivar が nil の）インスタンスを入れると teardown が落ちる

### ステージング 4 台へのデプロイ（2026-08-23・#4621 / #4636）

**dev24-27 のすべてを develop `40081211`（5.35.0・ginseng-fediverse 1.8.30）へ揃えた。**

| | HEAD | fediverse | health | `features.media_update` |
| --- | --- | --- | --- | --- |
| dev24 美食丼 | `40081211` | 1.8.30 | 200 | **true** |
| dev25 キュアスタ！ | `40081211` | 1.8.30 | 200 | **true** |
| dev26 デルムリン丼 | `40081211` | 1.8.30 | 200 | **true**（nginx 是正後） |
| dev27 ダイスキー | `40081211` | 1.8.30 | 200 | false（Misskey・仕様どおり） |

⚠⚠ **ステージングのデプロイは 2026-08-23 からこちらが代行する**（ユーザー明示）。
⚠ **ただし「マージしてください」は依然マージだけ。**言葉どおりに切り分ける。

- ⚠ **許可ルールは `Bash(timeout 590 ssh devNN.b-shock.local 'set -e *)` が 4 台ぶん要る。**
  **読み取りだけの ssh は auto モードで通るので、「SSH が通る＝デプロイできる」と早合点しない**
- ⚠ **#4478（FreeBSD の rc スクリプトが SSH 越しの restart で戻ってこない）は未修正。**
  `sudo service <name> restart < /dev/null > /dev/null 2>&1` と**呼び出し側で fd を切れば回避できる**。
  3 台とも 3 サービスを 1 周で再起動できた
- ⚠ **`config/local.yaml` の `mastodon:` は既存ブロックなので、`capabilities:` を追記する形にする**
  （別ブロックで足すと YAML のキー重複になる）。`awk` で `^mastodon:$` の直後へ差し込み、
  **`YAML.load_file` で構文を確かめてから**再起動した
- ⚠ **health は起動直後に一度 `sidekiq: NG` の 503 を返す。**`curl --retry` で吸収する。
  一発目だけ見て「壊れた」と判断しない


#### ⚠⚠ デプロイから `bundle install` を落とすと listener だけが死ぬ（2026-08-23）

2 回目のステージング反映で `git pull` → 再起動だけを回し、**`bundle install` を落とした**。
直前に `ginseng-style` が v1.1.4 へ上がっていたため、

```
Bundler::GitError: https://github.com/pooza/ginseng-style.git (at v1.1.4@0c9ddb1)
is not yet checked out. Run `bundle install` first.
```

で **listener だけが起動に失敗**し、`/health` が `streaming: {"error":"PID '...' was dead"}` の 503 になった。

- ⚠⚠ **`|| true` が失敗を握り潰した。**`sudo service <name> restart ... || true` は #4478 の
  「戻ってこない」対策として付けていたが、**起動失敗も同時に飲む**。`|| echo "(NG)"` にして
  少なくとも痕跡を残すこと
- ⚠ **puma と sidekiq は生き残るので気づきにくい。**両者は既存プロセスが動き続け、
  listener だけが落ちる。**`/health` の `streaming` を見るまで分からない**
- ⚠ **`ginseng-style` は development group だが、`Bundler.setup` は group を問わず
  materialize する**ので、実行時に効かない gem でも未取得なら起動が止まる
- **恒久策**: デプロイ手順から `bundle install` を省略しない。`Gemfile.lock` が動いていない
  確信があっても、**他セッションが上げていることがある**（今回がまさにそれ）

#### dev26 の nginx を dev24/25 と同一にした（chubo2#188 の一部）

**dev26 だけ `$status_put_backend` が 2 要素キーのままで、さらに `if ($http_x_mulukhiya_purpose != '')`
の段が location に残っていた**＝ #4474 未是正。map ファイルを dev24 と**同一内容（md5 一致）**に置き換え、
location の `if` 3 行を落とした。

- **是正後は dev24 と同一挙動**: `Host` 付き `PUT /api/v1/statuses/1` が
  **Purpose あり → 422**（モロヘイヤに到達）／**Purpose なし → 405**（reject）
- ⚠ **dev24 / dev25 は最初から是正済みだった。**chubo2#188 の「3 台とも `localhost` のまま」は
  **少なくとも dev24/25 には当てはまらない**（両台とも `127.0.0.1`・3 要素キー）。
  **Issue の記述を実機の正典にしない**（[[project_lbock-not-chubo2-managed]] と同じ轍）
- ⚠ **「是正前は 405 だった」を実測していない。**map の形から構造的に 3008 へ到達し得なかった、
  までが言えること。**測っていないものを測ったように書かない**
- 両ファイルとも `.bak.20260823` を残してある

### 2026-08-23 セッション同期の記録（2 回目）

- 🔓 **最大の変化: pooza/ginseng-fediverse#254 が着地した。**`main` は **1.8.30**。
  **#4621（5.35.0 の主軸）の「gem 待ち」が外れた**ので、残りは `bundle update ginseng-fediverse` →
  dev24 再デプロイ → capsicum と同じ PUT で 200 と ALT 反映の確認だけ
- ⚠ **ginseng-\* のピンが 8 本すべてずれていた**（前回の同期では 8 本とも「同一」だった）。
  **うち 7 本は `chore: ginseng-style の参照を v1.1.0 に固定する` の 1 コミットだけ**で、
  開発時の RuboCop 設定の話＝**モロヘイヤの実行時には 1 バイトも効かない**。
  ⚠ **「8 本ずれている」を規模の指標として読まない。**実体は ginseng-fediverse の 1 本だけ
- **ginseng-fediverse の中身は 4 件**で、いずれもモロヘイヤが触る面:
  - `update_status` も `create_headers` を通す（#254）＝ **#4621 の欠陥 2**
  - `create_headers` が渡された hash を複製し、設定のトークンを呼び側に残さない（#256 / #258）
    ＝ **ログ・秘匿まわり**。#4630 と隣接する
  - `TagContainer` の入口で UTF-8 を保証（#248 / #261）＝ **#4642 の前提が揃った**
    （⚠ ただしモロヘイヤが `self.scan` を上書きしているので**取り込むだけでは届かない**）
  - 数字だけの username を numeric AP ID と取り違えない（#251）
- ⚠ **#4642 はマイルストーン未割り当てのまま。**gem 側（1.8.30）が揃ったので、
  `bundle update` と同じ回で扱うか、5.35.0 へ入れるかの判断が要る
- **Codex** は open PR 1 本（#4638・レビュー未依頼）／直近マージ 10 本を横断。**未消化ゼロ**
  （#4640 の P1・P2、#4637 の P2 はいずれも返信＋リアクション済み）
- **Dependabot** 0 件。**Sentry** 新規なし（最新イベントは 08-22T09:49 の -2P / -2N / -J で、
  1 回目の同期でトリアージ済み）。**chubo2** は `origin/main` と差分なし
  （open Issue に #188 が増えているが、これは #4621 の調査から**こちらが起票したもの**）
- **PR #4638（ginseng-style を `tag: v1.1.0` に固定）は緑のまま open。**
  ginseng-\* 8 本が同じ固定を済ませたので、こちらも入れて揃う状態
- **§6-2 chubo2 Issue 棚卸し**（最終 2026-07-31・次回 08-30 以降）、
  **§8 harness の upstream チェック**（`last_checked` 2026-08-21・次回 08-25 以降）はいずれもスキップ

## リリース済み: 5.34.0（2026-08-22）

**本番デプロイ: 4 台完了**（2026-08-22、shallu → zugoga → gomander → **vulcan** の順。
全台 version 5.34.0 / health 200（全サブシステム OK）/ `yjit_enabled: true` / Ruby 4.0.6 据え置き /
WebUI 200 / 再起動後の生存 pid が吐いたログに新規エラー署名なし）。

⚠⚠ **ダイスキーの本番が sweep から vulcan へ変わった**（2026-08-22 14:06 カットオーバー・
pooza/chubo2#35）。**本番 4 台は shallu / zugoga / gomander / vulcan。**
vulcan は **dev27 と同じ形**（Ubuntu 26.04 / `misskey` ユーザー / `/home/misskey/repos` /
systemd / monit なし）で、**FreeBSD 3 台とは手順が違う**。⚠ **`sweep` はまだ生きていて
mulukhiya も残っている**（8 月末まで残置・pooza/chubo2#192）ので、**うっかり sweep へ
デプロイしないこと。**

デプロイで踏んだこと:

- ⚠ **`git fetch --tags` が既存タグ衝突で非ゼロを返し、`set -e` のスクリプトが黙って止まる。**
  本番には `v5.3.0` のようなローカルタグが残っていて `would clobber existing tag` になる。
  **デプロイに `--tags` は要らない**ので付けない（付けるなら `|| true`）
- monit は **2 つ**登録されている（`mulukhiya` = Remote Host と `mulukhiya-sidekiq` = Process）。
  **両方 unmonitor / monitor する**
- 再起動順は **sidekiq → puma → listener**。⚠ ssh 越しの `service ... restart` は
  `</dev/null >/dev/null 2>&1` を付けないとセッションが返ってこない

**テーマは「黙って壊れるのをやめる」。**#4573 / #4558 とも、**上流の正規化・検証がキャッシュ層や rescue で静かに外れ、機能が死んでも誰も気付かない**という同じ型（#4549 / #4560 と同族）。
GitHub マイルストーン作成済み（#632）。バージョンバンプは 2026-08-12（5.33.0 リリース直後）に実施済み（[[feedback_bump-version-first]]）。

- **#4573 obs/bug: リモート辞書が 200-with-HTML を掴むと黙って空になる（主軸・size:S）** — 2026-08-12 の 5.33.0 ステージング検証中に、ステージングのログから気付いて本番で確認したもの。GAS の `/exec` が失効すると **HTTP 200 のまま `text/html`** を返し、`RemoteDictionary#fetch` は `present?` しか見ていないので String が通る。`RelatedRemoteDictionary#parse` の `fetch.to_h` が `String#to_h` で倒れ、外側の rescue が `{}` を返して**辞書が空になる**
  - ⚠ **美食丼（shallu）は `related` 辞書 3 本とも死んでおり、関連語タグ付けが機能していない**（GAS 2 本が 200+HTML、`service.json` が 302→404。10 分周期で毎回全滅）。zugoga / gomander / sweep は 0 件
  - ⚠ **`e.log` 止まりなので Sentry に出ない**（`Sentry.capture_exception` を呼ぶのは `alert` の側）。#4549 / #4560 と同じ「機能が黙って死ぬ」系
  - 直し方の前例は同リポ内の `PronunciationDictionary#valid_schema?`（`parsed.is_a?(Array)` を確かめ、外れたら型名つきで `logger.error`）。**読み辞書だけ検証していてタグ辞書が素通し**という非対称になっている
  - ⚠ **fail-open 自体は残す**。GAS の一過性障害で辞書が消し飛ぶのを防ぐ意図は正しい。問題は倒れたことが**見えない**ほう
  - 付随して 3 サブクラスで異常時の挙動が割れている（`Related` / `Mecab` は fail-open で `{}`、`MultiField` だけ外側 rescue が無く例外が抜ける）
  - **5.33.0 には積まなかった**。ユーザー可視の機能不全＝リリース前レビューの基準では「赤」だが、**5.33.0 の退行ではない既存事象**で、積むとステージング検証をやり直すことになるため（2026-08-12 ユーザー判断）。⚠ **GAS デプロイ URL の失効そのものは運用側の是正**で Issue のスコープ外

- **#4558 番組表の `next_on` に `Time` を手書きすると Redis キャッシュ往復で無効値になる（size:S）** — 5.33.0 で保留にしていたものを 2026-08-12 に繰り入れ。`load_from_yaml` が **coerce 前の生ハッシュ**を `update_cache` に渡すため、Redis には `"2026-08-08 18:00:00 +0900"` が入り、**1 回目（キャッシュミス）だけ正しく 2 回目以降は無効値**になって VEVENT が黙って消える
  - **発火経路を潰して確認した（2026-08-12）。トリガーは `var/program.yaml` の手書きだけ。**エディタの `next_on` は `input type='date'` なので常に `YYYY-MM-DD` の String（項目 3 の不正日付も作れない）、リモート取得は JSON 経由なので時刻型が存在しない
  - ⚠ **それでも積む理由は「#4537 を半分着地のまま残さない」。**`Time` を許可クラスへ入れたのは #4537（5.32.0）が「手書きでも読める」ようにするためで、**こちらが明示的にサポートすると決めた書き方**が 2 回目の読み出しから壊れている
  - ⚠ **一度入ると save をまたいで残る。**`write_yaml` は `to_yaml` をそのまま書き、`Time` は**クォートされず Time のまま書き戻る**。`save` はハッシュ全体を書くので、**エディタで別の行を編集しても Time の行は Time のまま**再永続化される
  - ⚠ **`PERMITTED_YAML_CLASSES` から `Time` を外す方向は採らない。**外すと #4537 が潰した「クォート忘れで番組表全体が読めなくなる」footgun が戻る
  - ⚠ **ゾーンレスの手書きは Psych が UTC で読む**（`18:00:00` と書くと `+0900` では翌日 03:00）。`format_date` の `getutc` はこれを戻すための処理なので、**項目 2「明示オフセットには効かせない」是正はこの UTC 前提を壊さない形で入れる**
  - 直し方は `load_from_yaml` で coerce 済みを `update_cache` に渡す側を推す（**項目 2 も同時に閉じる**）

- **#4576 security: SSRF 掃討の取り残し 2 件（size:M）** — `is_cat` の webfinger が無検証（リダイレクト未検証 + pinning 無し）と、webhook の `image_url` が **full-read SSRF**。5.33.0 のリリース前レビューで赤に分類したが、**修正が全画像ハンドラと webfinger 経路に及ぶ**ため独立サイクルに分けた（2026-08-12 ユーザー判断）
  - ⚠ **CDN への pinning は「複数 A レコードのフォールバックが効かない」既知のトレードオフ**（#4524）を、いまより広い面へ適用することになる。harness 実走込みで見る

- **#4585 番組表: 「次回」ボタンを「話数 +1」と「日付 +1」に分離する（size:M・2026-08-15 着地）** — 2026-08-13 ユーザー要望。現行の ＋ は `episode` の +1 と `next_on` の +7 日を同時に行うため、①2 週以上放置したエントリは 1 回押しても過去日のまま ②話数だけ直したいときに日付が巻き込まれる ③**Annict が載らずに 200 が返ったとき、押し直すと話数が飛んだうえ日付が 7 日ずれる**（[[project_5330-release]] の footgun）
  - ⚠ **日付側は +7 日ではなく +1 日**（2026-08-13 ユーザー判断）。**翌日放送であることがある**のと、**+1 日なら 7 回押して翌週も兼ねられる**ため。`NEXT_ON_INTERVAL_DAYS = 7` は用済みになるので消す。⚠ **7 のまま別名で残さない**（週次前提が別の場所へ生き延びる）
  - ⚠ **連打が常用操作になる。**一覧のボタンは `:disabled='isBusy(key)'` なので素朴に作ると 7 往復待たされ、**ロック取得も 7 回**になる（#4534 の 409 が増える）。楽観更新か日数パラメータで往復を減らす方向で決める
  - ⚠ **曜日ルールや RRULE は #4373 で却下済みなので持ち出さない**（[[project_program-ics-shelved]]）
  - 契約変更だが **`.../episode/increment` を叩いているのは番組表エディタだけ**（capsicum は参照していない）。影響は WebUI と `docs/api.md` に閉じる

- **#4351 perf: media_catalog を zugoga で段階的に再有効化（size:M）** — 2026-08-13 にユーザー要望で繰り入れ。**「メディアカタログの作業を何かしら含めたい」**が起点で、partial index 適用 → 効果計測 → overlay の順に進める一歩目。後続は #4352（shallu / gomander へ横展開）・#4393（sub-second 化）

- **#4583 test/ci: harness ゲートの結果が「前に一度回したか」で変わる（size:M・2026-08-15 着地）** — `tagging_dictionary` が TTL 無しで Redis に居座る。**受け皿 5 件のうちこれだけ繰り入れた**のは、放置するとゲートの緑そのものが信用できなくなり、**次の回の判断材料が腐る**ため（2026-08-13 ユーザー確定）。詳細は下の「着地済み」節

- **#4589 bug: ALT 編集の PUT が `media_ids` / `spoiler_text` / `sensitive` を送らない（size:M・2026-08-15 着地・PR #4590）** — capsicum#121 の着手前に経路を通しで読んで見つけたもの。⚠ **Mastodon の `UpdateStatusService` は「送らなかったパラメータ」を現状維持ではなく「空で更新」として扱う**（コントローラの `update_options` がハッシュリテラルなので `options.key?` が常に true）。そのため ALT を 1 つ直すだけで**投稿から添付が全部外れ、CW と閲覧注意フラグが消える**
  - ⚠ **モロヘイヤ側だけ直しても届かない。**`ginseng-fediverse` の `flatten_media_attributes` が `status` と `media_attributes` しか通さないので、復元した 3 フィールドはリクエスト直前に捨てられる。pooza/ginseng-fediverse#245（1.8.27）と対で入れる（PR #4590 の Codex P1。**指摘が無ければ「直したのに直っていない」まま出ていた**）
  - ⚠ **必須パラメータは purpose ごとに違う。**`tag` は本文だけを送り直す経路で添付を持たない投稿にも来るので、`media_attributes` を一律必須にすると本文だけのタグ書き換えが 422 になる（同 Codex P2）
  - ⚠ **実害はまだ出ていない。**この経路を叩くクライアントが無く、capsicum#121 が着手前だったため。**先に塞ぐのが本件の趣旨**

- **#4594 bug: 画像アップロードの 401 がアラート抑止をすり抜ける（size:S・2026-08-20 着地・PR #4595）** — 2026-08-17 に
  キュアスタ！本番（gomander）で `POST /api/v1/media` の 401 が 25 分に 13 回、**すべて管理者へのアラートメール
  （＋ Discord ＋ Sentry）として飛んだ**。発生源は Tencent Cloud の分散 IP からのボットで、無効トークンのまま連打していた
  - ⚠ **モロヘイヤ側だけ読んでも辿り着けない**（#4589 と同型）。`ginseng-fediverse` の `MastodonService#upload` が上流の
    `GatewayError` を `ValidateError` に詰め替えていたため、`rescue Ginseng::GatewayError` に引っかからず
    `silent_statuses: [401]` に**一度も到達していなかった**。pooza/ginseng-fediverse#246 → #247（1.8.28）と対で入れる
  - ⚠ **同じ理由で 413 の分岐も死んでいた。**「アップロードしたファイルがサーバーの上限サイズを超過しています。」は
    **導入以来一度も出ていない**。クライアントに返るのも上流の 401 / 413 ではなく `ValidateError#status` の 422 だった
  - ⚠ **Issue は open のまま残している。**効いていることの確認は**本番へ出た後**にしか取れない
    （同じボットの 401 連打でアラートメールが飛ばず、syslog には残っていること）。5.34.0 デプロイ後に確認してクローズする
  - 回帰テストは 2 段。`gateway_error_transparency.rb` に 4 本（401 抑止 / 413 文言 / **5xx は鳴らす** /
    上流ステータス透過）と、**gem 境界の契約テスト** `test/unit/service/mastodon_upload_error_boundary.rb`。
    ⚠ **後者が無いと `bundle update` で黙って戻る**（前者は gem を通らない）
  - ボット自体の遮断はインフラ層（pooza/chubo2#118）。モロヘイヤ側は alert 条件だけを扱う

- **#4598 bug: `Idempotency-Key` が上流へ転送されず、再送が二重投稿になる（size:M）** — 2026-08-19 に
  `pooza/makoto2` の通しリハーサル（dev25）の相談から発見。`POST /api/:version/statuses`（プロキシ経路）と
  `POST /mulukhiya/webhook/:digest`（Slack 互換）の両方でヘッダが落ちる。⚠ **クライアントが正しくキーを付けていても
  モロヘイヤ経由では無効化される**ので、応答だけ失われたときの再送が投稿をもう 1 つ作る
  - ⚠ **転送は `Idempotency-Key` だけの許可リストで行う。**`@headers` の丸投げは `Host` / `Content-Length` /
    `Cookie` / `X-Mulukhiya` まで混ざる

- **#4599 feat: Slack 互換 webhook でリクエストごとの公開範囲を受け付ける（size:S）** — `Webhook#post` は既に
  「来れば尊重する」形なのに、`SlackWebhookPayload#values` が `visibility` を落としている。
  ⚠ **`Webhook#command` が出す curl サンプルには `visibility` が入っている**＝**効くように見えて効かない**状態

- **#4601 chore: RuboCop 設定と規約の正本を ginseng-style へ寄せる（size:S・2026-08-20 着地・PR #4602・Issue クローズ済み）** —
  新設した [pooza/ginseng-style](https://github.com/pooza/ginseng-style) を `inherit_gem` し、`.rubocop.yml` に残るのは
  `bin/diag` の除外・`TargetRubyVersion`・Sequel 系（正本が持たないプラグイン）だけになった。
  docs 側もコーディング規約・表記規約・重み定義を ginseng-style の `docs/` へ委譲
  - ⚠ **`Minitest/RefutePathExists` の固有緩和も落とした**（`b77dd308`）。これは**モロヘイヤ固有ではなく
    test-unit を使う全プロジェクト共通**の問題で（minitest は `assert_path_exists`、test-unit は `assert_path_exist` の単数形）、
    `rubocop-minitest` が**存在しないメソッドへ自動修正する 4 cop**（`AssertPathExists` / `RefutePathExists` /
    `AssertOutput` / `AssertSilent`）を正本側でまとめて無効化した（pooza/ginseng-style#11 / #12）
  - ⚠ **この申し送りは PR 本体のコメントに置かれていた**（投稿者は Codex ではなく `pooza`＝別セッション）。
    同期の初回で落としたので §4 に手順として足してある

- **#4616 chore/security: ginseng-core を更新し、ログのマスクが外れる穴を塞ぐ（size:S・2026-08-21 繰り入れ）** —
  ⚠⚠ **🔴 依頼（ginseng-core#518）より重かった。**「不正なバイト列でログ 1 行が消える」ではなく、
  `Logger#mask_url` の `ArgumentError` が `create_message` の rescue まで飛んで**素の src が返る＝
  `mask_fields` も `mask_query_params` も効かない**状態だった。⚠ **`Controller#before` は受信 params を
  そのまま `logger.info` に載せる**ので、**外から壊れたバイト列を 1 つ混ぜるだけでその行のマスクを外せる**
  ＝ #4511（[[project_log-credential-exposure]]）で塞いだものがこの経路で戻っていた
  - ⚠ **本番で開いている実害なので繰り入れた**（2026-08-21 ユーザー判断）。⚠ **cert タスク（#4617）と
    `max_bytes`（#4612）は同じ `bundle update` に乗るが、5.34.0 には含めない**
  - `bundle update ginseng-core` ＋ `Gemfile.lock` のコミット。⚠ **取り込み後に `Controller#before` 側の
    回避策を畳めるか見る**（gem 側で塞いだため）

⚠ **#4621 は 5.34.0 から外し、5.35.0 へ送った**（2026-08-22 ユーザー判断）。下の「5.35.0」節を参照。
5.34.0 に載るのは `bundle update ginseng-fediverse` 1.8.29 と Purpose ヘッダの件までで、
**ALT 編集は通らないまま**。⚠ **リリースノートで「ALT 編集が直った」と書かないこと。**

**確定スコープの重み合計は 24**（M 3 × 6 + S 1 × 6）。目安の 20〜25 の上寄りで、**これ以上の追加は次リリースへ送る**。
⚠ **メンテナンスリリースを連続させない**というユーザーの意向（2026-08-13）を受けて、**主軸をメディアカタログと番組表に置き、
検査由来の受け皿は #4583 の 1 本に絞った**。残り 4 件は次リリース以降へ送る。
なお #4589 / #4594 は**バグとして後から繰り入れた**（受け皿の枠ではない）。#4598 / #4599 / #4601 は 2026-08-18〜19 の追加。

### Codex レビューの棚卸し（2026-08-16）

**PR #4587 / #4588 の P2 を PR #4591 で消化した。**どちらも「直した機能が黙って効かなくなる」型で、5.34.0 のテーマそのもの。

- **#4583 (PR #4587) 署名が「畳む前」と「畳んだ後」で割れていた** — `RemoteDictionary.create` が `type` の既定値
  (`multi_field`) と旧称 (`relative` → `related`) を**プロセス共有の設定ハッシュへ直接埋めて**いた。
  `handler_config(:dics)` が返すのは設定の実体そのものなので、`refresh` する側（`fetch` 後＝畳んだ後）と
  起動直後の `load_cache`（畳む前）で指紋が食い違う。⚠ **`type` を省略した dic が 1 本でもあると、
  新しい Puma プロセスが毎回キャッシュを捨てて全辞書を同期取得する**＝ #4583 で TTL と署名を入れた意味が
  その分だけ失われていた。`type` の解決を非破壊の `RemoteDictionary.type` へ出し、署名は `canonical_sources`
  から取る。⚠ **dics の並び順は保つ**（取り込み順でもあるため、並べ替えは別物として扱う）
- **#4585 (PR #4588) 600ms の debounce 窓が書き込みの穴だった** — 窓の間は `busy[key]` がまだ立たないので、
  その隙に**編集フォームが開けて古い `next_on` を写し取り、保存で押したはずの ＋ を黙って書き戻す**。
  `isLocked`（実リクエスト中）と `isBusy`（＋ 保留分も含む書き込みバリア）に分け、日付 ＋ だけ `isLocked` を見る
  （ここまでバリアに含めると 1 クリック 1 往復へ戻る）。`openEdit` は保留分を先に送り切って再読込みを待つ

⚠ **`views/program.slim` は #4578 のため `rake lint` の対象外。**develop 版と slim-lint の結果を突き合わせて
新規指摘ゼロを確認した（既存の LineLength のみ）。

### 着地済み: #4583 タグ辞書キャッシュに署名と TTL を入れる（2026-08-15・PR #4587）

芯は 2 つあり、**実害が大きいのは 2 のほう**だった。

1. `tagging_dictionary` が **TTL 無しの素の SET** で、実行と実行のあいだで消えない
2. キャッシュが **「どの `dics` 設定から作られたか」を持たない**ので、別の設定で温めたキャッシュを次のプロセスがそのまま読む

`DictionaryTagHandlerTest#setup` は `dics` を 5 件（うち 1 件は `strict: true`）へ差し替えて `refresh` する。
その回のキャッシュが `RemoteTagHandler#search_remote_tags` の reject 3 条件
（`short?` / `local_tags.member?` / `strict_key?`）に効く。**3 条件とも同じ辞書を読んでいる。**

入れたもの:

- キャッシュ本体を `version` / `signature` / `generated_at` / `entries` の envelope に包む。署名は `dics` 設定の指紋で、署名違い・バージョン違い・旧形式は「無いもの」として作り直す
- `setex` で TTL（既定 3600 秒・`/handler/dictionary_tag/cache/ttl`）
- **全ソースが空を返した回は、生きているキャッシュを空へ潰さない。**⚠ `RemoteDictionary` のサブクラスは失敗を握って `{}` を返すので、**例外の有無では検出できない**（結果が空かどうかで判定する）。⚠ fail-open 自体は残す（#4573 と同じ理由）
- キャッシュ未充填で `alert` しない。TTL を入れた以上、失効は日常的に起きる
- `refresh` のたびに世代（`signature` / `generated_at` / `entries` / `ttl`）をログへ出す
- **スイートのロード時にキャッシュを捨てる**（`TestCase.invalidate_shared_caches`）。⚠ **「実走の前に手で `UNLINK` する」を手順書に書くだけでは弱い**（#4503 の教訓）

⚠ **回帰テストは `TaggingDictionaryCacheTest` として別クラスに置いた。**`Handler.create(:dictionary_tag)` が
Sequel のモデルを触るため、既存の `TaggingDictionaryTest` は **DB の無い環境でクラスごと omission** になり、
ゲートを守れない。キャッシュの世代・署名・TTL は辞書ソースの設定だけで決まるので、辞書ソースを返すだけの
ダブルを差し込んで常に実走させている。

⚠ **`RemoteTagHandlerTest` の `キュアスタ!` が 3 条件のどれで落ちているかは未特定のまま**（#4584 の担当）。
本件の着地で A/B の再現性が担保されたので、着手できる状態になった。

検証: `rake test` 978 → **988 tests / 0 failures / 0 errors / 313 omissions**（omissions は前後で不変・新規 10 件はすべて実走）。
`rake lint` 通過。CI は mastodon / misskey とも緑。

### 着地済み: #4585 「次回」を「話数 +1」と「日付 +1」に分離（2026-08-15・PR #4588）

| ボタン | 動き | エンドポイント |
| --- | --- | --- |
| 話数 ＋ | `episode` のみ +1（Annict のサブタイトル解決は従来どおり） | `POST .../episode/increment`（**日付を触らなくなった**） |
| 日付 ＋ | `next_on` のみ **+1 日** | `POST .../next_on/advance`（新設） |

`NEXT_ON_INTERVAL_DAYS = 7` は削除した（⚠ **7 を別名で残していない**）。
`increment_episode` から日付の前進が外れたので、**Annict が載らずに 200 が返ったときの巻き戻し量が半分**になる。

⚠ **`days` は 1〜366 の整数のみ・範囲外と非整数は 422。**素の `to_i` に倒すと `'abc'` が 0 日になり、
「押したのに進まない」理由が分からなくなる。**クライアント起因なので alert しない**（#4542 と同型）。

⚠ **WebUI は連打を 600ms で畳んで 1 リクエストにする**（`days` に日数を載せる）。1 クリック 1 リクエストだと
7 往復待たされたうえ #4534 のロックも 7 回取る。⚠ **`entry.next_on` の実体は触らない** ——
一覧の並びが `next_on` 昇順（#4540）なので、実体を進めると**連打の途中で行が動き、2 回目のクリックが別の行に当たる**。

⚠ **CI の omission baseline を 313→318 / 302→307 へ上げた。**ゲートを緩めたのではなく、
**CI で実行しようがないテストが 5 件増えた分**（`ProgramTest` は `livecure?` が false だとクラスごと omission になり、
CI には `var/program.yaml` も `/program/urls` も無いので常に false）。

⚠ **ローカルで `ProgramTest` を実走させるには `var/program.yaml` を一時的に置く**（無いと 40 件超がまるごと omission）。
これで見つかった**既存の赤 2 件**（本 PR 由来ではない）:

- `test_data_coerces_unquoted_yaml_timestamp` — `Time` が Redis キャッシュ往復で `"2026-08-08T23:30:00.000Z"` になる。**#4558 そのもの**（5.34.0 スコープ内・未着手）
- `test_auto_update_default_true` — `/program/auto_update` 未設定だと `auto_update?` が `ConfigError` を上げる（「既定 true」が実装されていない）。⚠ **既定値は `config/application.yaml` にあるので通常は踏まない**

`test_increment_episode_does_not_create_next_on` も develop で落ちていた（`coerce_scalars` が `next_on` を必ず
materialize するのでキーは常に存在する）。**値を見るアサーションへ直した**。

⚠ **`views/program.slim` は #4578 のため `rake lint` の対象外。**個別に `slim-lint` を掛けて確認すること。

### 着地済み（マイルストーン外）: デーモンの `/health` が「触れなかった」を「死んでいる」と断定しない（2026-08-15・PR #4592）

ginseng-core 1.17.0（pooza/ginseng-core#509 / #510 / #511）への追随。**3 件とも「例外を安全側でない値・順序に
読み替える」同型**で、Issue は立てずに gem 追随として直接入れた。

- `Process.alive?` は `Errno::EPERM`（プロセスは存在するが**シグナルを送る権限が無い**）でも false を返す。
  `listener_daemon.rb` / `sidekiq_daemon.rb` の `/health` はこれを `PID '...' was dead` と報告していた
  ＝ **原因を誤って伝えていた**。1.17.0 の `Process.alive_state`（`:alive` / `:dead` / `:unknown`）で分岐する
- ⚠ **`:unknown` も NG のままにする。**デーモンは `/health` を返すプロセスと同じユーザーで動くので、
  触れない＝ pid が再利用されて他人のプロセスになっている＝うちのデーモンは動いていない。
  **変えるのは「なぜ NG なのか」の説明だけ**（[[project_5310-release]] の `pgrep -f mulukhiya` の取りこぼしと同じ筋）
- gem を上げるだけで効く分に `Daemon#run_stop` の順序バグ（`remove_pid` → `Process.kill` だったため、`EPERM` で
  **プロセスは生きたまま pid ファイルだけ消え**、次の start が 2 本目を立てていた）が含まれる

### 5.34.0 の実装状況（2026-08-21 時点）

**スコープの実装は #4351（Gate 2 の flip）を除いて全て develop へマージ済み。**
**次にやるのはリリース前レビュー → ステージング検証。**

| PR | Issue | 主眼 |
| --- | --- | --- |
| #4620 | #4616 (S) | ginseng-core 1.19.0。壊れたバイト列でログのマスクが外れる穴を塞ぐ |
| #4605 | #4599 (S) | Slack 互換 webhook の公開範囲をリクエストごとに受ける |
| #4607 | #4558 (S) | `next_on` を「書いたとおりの日付」で読む |
| #4609 | #4573 (S) | リモート辞書の 200-with-HTML を黙って飲まない |
| #4610 | #4598 (M) | `Idempotency-Key` を上流へ中継する |
| #4611 | #4576 (M) | SSRF 掃討の取り残し 2 件 |
| #4613 | #4393 | media_catalog を LATERAL merge へ（#4351 Gate 2 の前提） |
| #4614 | #4351 | `/health` に接続プールの使用状況を出す |
| #4608 | #4606 | `inherit_mode` を足して継承した `Exclude` を取り戻す |

⚠ **Issue はどれも open のまま。**`Fixes #NNNN` を書いても **base が `develop` なので GitHub は閉じない**
（デフォルトブランチへのマージでしか閉じない）。リリース後に、モンキーテスト可否で分類して畳む。

判断が要った点（詳細は各 PR 本文）:

- **#4558 は Issue の推奨案では直らない。**⚠ **`Time` に materialize した後ではゾーンレスと明示
  オフセットを区別できない**（実測でどちらも `utc? == false` / `utc_offset == 32400` の同じ
  オブジェクト）。**AST 上で `next_on` を `YYYY-MM-DD` の String へ差し替える**方式にしたところ、
  項目 1（Redis 往復で無効値）も同時に消えた。⚠ 直すのは `format_date` ではなく `parse_yaml`
- **#4573 は Sentry へ escalation しない。**10 分周期なので `alert` に載せると 1 ソースあたり
  日 144 件のメール・Discord になる（#4594 と同型）。`logger.error` ＋ 世代ログの `empty_sources`
  で「何本中何本が死んでいるか」を 1 行で読めるようにし、判断は #4577 へコメントで残した
- **#4576 は pinning の段階適用を採らなかった。**Issue は「ナウプレのサムネイル取得にも効くので
  CDN が壊れうる」としていたが、⚠ **`Handler#upload` の呼び出し元は `WebhookImageHandler`
  1 本だけ**で、ナウプレ系は `upload_remote_resource` を通らないことを全呼び出し元の確認で裏取り
  した。**fedi-test-harness（Mastodon）実走で 1104 tests / 0 failures / 0 errors / 157 omissions**
- テストはすべて**両マトリクスで実走する場所**に置いた。⚠ `SlackWebhookPayloadTest`（Slack 未設定で
  omission）・`ProgramTest`（`livecure?` が false で omission）に相乗りしない
- **#4616 は gem 更新なので、判断が要ったのは「何を持ち込まないか」。**`bundle update` には
  timeout（#4593）・`max_bytes`（#4612）・cert タスク（#4617）・`format: uri` 厳格化も乗ってくるが、
  **こちら側の載せ替え作業は 5.34.0 でやらない**（2026-08-21 ユーザー判断）。⚠ **gem の挙動が変わることと、
  こちらが載せ替えることは別**として扱う
  - ⚠ **`ListenerTest#test_root_cert_file` の是正は退行対応ではなく、地雷が外れた分。**
    `Faye::WebSocket::SslVerifier` は値があると `cert_store.add_file` を呼ぶので**存在しないパスで落ちる**。
    旧 gem が `ENV['SSL_CERT_FILE']` に無い `cert/cacert.pem` を立てており、**Listener がそれを掴む
    唯一の経路**だった（#4586）。1.19.0 は立てないので nil ＝ システムの CA ストアに倒れる
- ⚠ **CI の omission baseline は 318 / 307 → 321 / 310 になった**（#4613）。ゲートを緩めたのではなく、
  **DB を持たない CI では `AttachmentTest` がクラスごと omission になる**ため、そこへ足した 3 件が
  そのまま乗る分。**それ以外の PR では baseline を動かしていない**

### #4351 / #4393 の決着（2026-08-20・zugoga 本番実測）

**sub-second 化は B 案（ローカルアカウント駆動の LATERAL merge）で決着し、PR #4613 で着地した。**
計測の全文は [#4323 のコメント](https://github.com/pooza/mulukhiya-toot-proxy/issues/4323#issuecomment-5349297730)。

| パターン | 現行 | 本実装 |
| --- | --- | --- |
| page1 | 26,415ms | **56.7ms** |
| only_person | 25,998ms | **6.5ms** |
| cursor | 23,234ms | **5.7ms** |
| rule つき | 8,900ms | **837ms** |
| rule ヒット無し | 2,244ms | **14.0ms** |

- ⚠ **現行のベースラインは劣化していた**（Gate 1 当時の「約 10s」→ 23〜26s）。「10s だから Gate 2 保留」の
  前提はさらに厳しい側に振れていた
- ⚠ **A 案は棄却。**速さ（1,593ms）ではなく、照合で **44 行の取りこぼし**が出たのが決め手
- ⚠ **フィルタは LATERAL の内側・内側 LIMIT は `limit + offset`。**本番でわざと誤り版を作って照合したところ
  **page2 で 14 行取りこぼした**。正しい版は page1 / only_person / rule / page2 とも差分 0 行
- **追加 index は不要**（Mastodon 本体の `index_media_attachments_on_account_id_and_status_id` で成立）。
  ローカルアカウントは **19 件**
- worker の DB 占有が **30 分ごと 150 秒 → 0.2 秒**。⚠ ここが 2026-05-19 の枯渇の温床だった

**Gate 2 の進め方（2026-08-20 ユーザー確定）**:

1. **順序は「5.34.0 リリース → zugoga デプロイ → flip」。**⚠ 新クエリはコードなので先行 flip はできない
2. **ステージング（dev26）を挟む。**⚠ ただし**性能検証ではなく機構の確認**
   （flip が効く・`/feed/media` が 200・worker がキャッシュを載せる・新規エラーが出ない）。
   ⚠ **dev26 で有意な性能計測はできない**（本番と桁違いでプランが変わる。[[feedback_staging-data-scarcity]]）
3. **rollback は `/health` の `postgres.pool.waiting` が 0 を超えた状態が数分続いたら**（overlay を false へ戻すだけ）。
   ⚠ `allocated` が `max` に張り付くのは正常なので、それを理由に戻さない
   - ⚠ **この指標は「Puma 1 プロセスの Sequel プール」しか見ていない**（2026-08-21 の Codex 指摘 ＝ #4618）。
     2026-05-19 に枯れたのは **pgbouncer（全プロセス・Mastodon 本体と共有）**で、重い SQL を流すのは
     別プロセスの Sidekiq。**flip 中は pgbouncer の `SHOW POOLS`（`cl_waiting`）も人が直接見る**
   - ⚠ **`/health` は `SELECT 1` の後にプールを読むので、有限のスパイクは取りこぼす。**
     「waiting が 0 だった」を「詰まらなかった」の証拠にしない

### 2026-08-20 セッション同期の記録

- **Sentry**: 未コメントの新規 3 件を精査した。
  - **MULUKHIYA-TOOT-PROXY-2K（UploadError 401・28 件）** — #4594 そのもの。PR #4595 が CI 緑で着地待ち
  - **MULUKHIYA-TOOT-PROXY-2J（Webhook not found・3 件・shallu）** — **#4603 として起票**。
    存在しない digest への `POST /webhook/:digest` が `e.alert` 固定で Sentry に上がる。
    ⚠ **同じ例外が `get '/:digest'` では `e.log` で静か**という非対称。#4542 / #4594 と同型
  - **MULUKHIYA-TOOT-PROXY-1X（CustomFeed command failed）** — 最新イベント（2026-08-18）も
    `server_name=mulukhiya` / `release=5.26.0` ＝ **姉妹サーバー管理人のモロヘイヤ**の系統で pooza 側の作業は無い。
    chubo2#41 系統（zugoga のデプロイで bundle install 未走）は 2026-07-17 を最後に静穏
- **Dependabot** 0 件。**Codex** は open / 直近マージ 25 本を横断してリアクション 0 の指摘ゼロ（[[feedback_codex-review-window-too-narrow]] の広めの窓で確認）
- ⚠ **同期の初回で PR #4602 の申し送りコメントを落とした。**`pulls/{number}/comments` は行コメントしか返さず、
  PR 本体のコメント（`issues/{number}/comments`）を見ていなかったため。**投稿者は Codex ではなく `pooza`**
  （ginseng-style 側を触っていた別セッションの申し送り）。§4 に手順として追記した。
  内容は「正本側 pooza/ginseng-style#11 / #12 で **test-unit に無いアサーションへ自動修正する 4 cop**
  （`AssertPathExists` / `RefutePathExists` / `AssertOutput` / `AssertSilent`）をまとめて無効化したので、
  モロヘイヤ側の `Minitest/RefutePathExists` の固有緩和は落とせる」。b77dd308 で消化（rubocop 471 files / no offenses）
- **chubo2** は差分なし。**Issue 棚卸し（§6-2）は最終 2026-07-31 で 30 日未経過**なのでスキップ（次回は 2026-08-30 以降）
- **harness の upstream チェック（§8）** — 下の「fedi-test-harness の検証状況」に反映

### 2026-08-21 セッション同期の記録

- **Mastodon 4.7.0 が stable リリース（2026-08-20）＝ 本番 3 台・ステージング 3 台へ適用済み（2026-08-21）。**
  インフラ側の記録は pooza/chubo2 の `docs/infra-history.md` / `docs/infra-note.md` が正本（[[project_mastodon-upgrade-runbook]]）。
  **モロヘイヤ側は同日に harness を stable で実走し、`verified` を v4.7.0 へ昇格した**（全緑）。
  下の「fedi-test-harness の検証状況」参照
- **Codex**: 前回同期の後に付いた **3 件**を消化（PR #4614 の P1 / P2、PR #4613 の P2）。いずれも妥当と判断し、
  返信 ＋ 👍 のうえ **#4618 / #4619 で受けた**。⚠ **どちらも「ゲートや rollback 信号が、見たいはずのものを
  取りこぼす」型**で 5.34.0 のテーマ（黙って壊れるのをやめる）そのもの
- **Sentry** 新規なし（最終確認 2026-08-18 の 3 件はいずれも 08-20 にトリアージ済み）。**Dependabot** 0 件
- **ginseng-core が動いた。**依頼していた 4 件（#518 / #514 / #526 / #528）と #512 が `main` へ着地し、
  **向こうから取り込み依頼が 2 本来ている（#4616 / #4617）**。⚠ `Gemfile.lock` の revision は
  `ab02f5e`（旧）のままで **`bundle update ginseng-core` は未実施**
- **chubo2** は差分なし（`git fetch` 済み・infra 側の 4.7.0 記録は取り込み済み）。
  **Issue 棚卸し（§6-2）は最終 2026-07-31 で 30 日未経過**なのでスキップ（次回は 2026-08-30 以降）
- **#4616 を 5.34.0 へ繰り入れた**（本番で開いている実害のため。#4617 / #4612 は次リリース以降）。
  重み合計 23 → 24
- **harness を v4.7.0 stable で実走し `verified` を昇格**（下の節）。⚠ **踏んだ罠は無し**
  （`update-version.sh` → `reset.sh` がそのまま通った。08-16 に踏んだポート 3000 衝突は
  pooza/chubo2#178 の修正が効いていて再発しなかった）

### 2026-08-22 セッション同期の記録

- **#4621（ALT 編集の PUT が 500）の原因を特定した。**⚠ **ステージング実機は要らない**（Rack の
  パース挙動で手元で再現できる）。`ginseng-fediverse` の `flatten_media_attributes` が
  `media_attributes[0][id]=...` と**数字の添字**で form-urlencode していたのが原因で、
  この形は Rack / Rails 側で **`fields_for` 形式の Hash `{"0" => {...}}`** に解釈され**配列にならない**。
  Mastodon の `UpdateStatusService` は `(@options[:media_attributes] || []).each` と回すので、
  Hash を each した `["0", {...}]`（Array）が渡り `attributes[:id]` で
  `TypeError: no implicit conversion of Symbol into Integer` ＝ 500
  - ⚠ **#245 は入っているのに崩れていた**＝ **#245 の平坦化そのものが誤り**。
    「gem 側の修正が着地した」は「正しく直っている」ではない
  - **pooza/ginseng-fediverse#253** を出した（form-urlencoded をやめて **JSON で送る**）。
    ⚠ **空添字 `media_attributes[][id]` でも配列にはなるが採らなかった**。「同じキーが再出現したら
    次の要素」という Rack の暗黙のグルーピングに依存し、要素ごとのキーの並びで壊れうるため
  - ⚠ **Content-Type の明示が要る。**ginseng-core の `create_body` は Content-Type が
    `application/json` のときだけ `to_json` する。無指定だと HTTParty が Hash を form-urlencode し、
    そこでも数字の添字（`HashConversions#to_params`）になって**同じ 500 に戻る**
  - **#253 は同日 03:26Z に着地し v1.8.29 としてリリース済み。PR #4622 で完結した**
    （`bundle update ginseng-fediverse` ＋ 内部 fetch と上流への PUT に `X-Mulukhiya-Purpose` を
    出さない ＋ **gem 境界の契約テスト**）
  - ⚠ **境界テストを別に置いた**（`test/unit/service/mastodon_status_update_boundary.rb`）。
    `alt_edit_body` は**モロヘイヤが組んだ Hash** しか見ないので gem 側が形を崩しても捕まえられない。
    #4589 / #4594 と同じ「`bundle update` で黙って戻る」類。**旧 revision へ戻すと 4 件とも落ちる**
    ことを確認済み
  - ⚠ **ステージング（dev24）での実地確認が未了。**capsicum と同じ PUT を投げて 200 と ALT 反映を
    見るところまでがクローズ条件
- **Codex** は open #4604 ＋直近マージ 8 本を横断して未消化ゼロ。**PR 本体コメントの申し送りも無し**。
  **Dependabot** 0 件
- **Sentry** 新規 1 件 **MULUKHIYA-TOOT-PROXY-2M**（`AnnictPollingWorker` の
  `RedisClient::CannotConnectError`・単発）をトリアージ。⚠ `server_name=instance-20220704-2044` /
  `release=5.31.0` ＝ **姉妹サーバー管理人（Oracle 無料枠）のモロヘイヤ**で pooza 本番 4 台ではない。
  Redis 再起動時の既知パターンで、#4543 の Redis 接続系の群に合流させた（コメント記録済み）
- **chubo2** は差分なし。**Issue 棚卸し（§6-2）は最終 2026-07-31 で 30 日未経過**なのでスキップ
  （次回は 2026-08-30 以降）。**harness の upstream チェック（§8）は `last_checked` 2026-08-21 で
  1 日**なのでスキップ（次回は 2026-08-25 以降）

#### ginseng-\* のピンのずれ（2026-08-22 判定）

⚠ **8 本すべてずれていたが、7 本は取り込まない（③ 見送り）。**次の同期で同じ調査をしないために残す。

- **ginseng-fediverse / piefed / postgres / redis / web / youtube** — 差分は **CI・RuboCop 設定・
  テスト土台のみ**で、モロヘイヤが触る面（`HTTP` / `Logger` / `Controller` / `TagContainer` /
  `Environment`）に当たらない → **③ 見送り**と判定した
- **ginseng-style** — docs 中心（`inherit_gem` の Include / Exclude が置換になる件・Codex 走査の
  ワンライナー是正・ブランチ規約）。lint の挙動しか変わらない → **② 次のマイルストーンで**
- ⚠ **③ / ② と判定した 6 本は、同日の「通常リリース手順」3.（`Gemfile.lock` のルーチン最新化・
  `57631310`）で結局すべて乗った。**差分は上のとおり読んだうえで無害と確認済みなので問題は無いが、
  **「見送り」判定はリリース前のルーチン更新までしか保たない**。判定するときはそのつもりで
  （`bundle update` 引数なしを避ける必要があるのは、**赤が出たときの切り分け**が要る取り込みだけ）
- **ginseng-fediverse は #253 の着地で 1.8.29（`0129fa5e`）へ、ginseng-core は v1.19.0（`4a029e9c`）へ**
  個別に取り込み済み
- **ginseng-core** — 当初は「`cert:*` の CA ストア検証・`run_stop` の pid・`cacert.pem` の週次 PR 化＝
  **#4617 の範囲**なので ② 次リリース以降」と判定した。⚠ **その後 v1.19.0（同日 03:49Z）が出て
  🔴 #527 が乗ったので ① へ切り替えた**（2026-08-22 ユーザー判断・PR #4622 に `57b73dc8` で取り込み済み）
  - 🔴 **#527 リダイレクト追従で別オリジンへ資格情報を渡していた** — `Authorization` / `Cookie` が
    リダイレクト先へそのまま送られ、初段の query / body も撃ち直されていた。
    ⚠ **`host_validator` では塞げない**（「公開ホストか」しか見ないので、**リダイレクト先が公開ホスト
    でありさえすれば通る**）。#4576 / #4524 で固めた SSRF 面と同じ層
  - ⚠ **モロヘイヤでの実害は小さい**（資格情報を付けて叩く先は自前の Mastodon / Misskey で、
    辞書・番組表・メディアの外部取得は `Authorization` を持たない）。**急ぐ理由としては使わない**
    （[[feedback_no-false-urgency]]）。取り込んだのは「`bundle update` 一発で、同じブランチで
    テストを回している最中だった」から
  - ⚠ **cert タスクの受け取り（#4617）は含めていない。**`Ginseng.load_tasks` と
    `cert/cacert.pem` をコミットするかの判断が要るため、次リリース以降のまま
  - ⚠ **v1.15.26 以降タグが打たれていなかった**ので v1.19.0 は 20 件まとめての回。
    **「リリースが出た」＝「差分が小さい」ではない**


### ステージング検証（2026-08-22・**4 台とも緑**）

`develop` の HEAD（`03efc95d`）を dev24 美食丼 / dev25 キュアスタ！ / dev26 デルムリン丼（Mastodon）/
dev27 ダイスキー（Misskey）へ適用。**4 台とも version 5.34.0・`/mulukhiya/api/health` 200
（redis / sidekiq / postgres / streaming / ruby すべて OK）・`yjit_enabled: true`・
WebUI 200（`/mulukhiya/` / `app/media` / `app/config` / `app/program`）**。

**再起動後の生存 pid が吐いたログに新規のエラー署名は無い**（dev24 / dev25 は 0 件）。
⚠ **dev26 / dev27 の 1 件は `/program.ics` を叩いた私の足跡**で、非 livecure サーバーの
期待動作（`raise NotFoundError unless livecure?` の log のみ）。**退行ではない。**

- **#4351 Gate 2 の前提が 4 台で見えた** — `/health` の `postgres.pool`
  （dev24 / 25 / 27 は `max: 10`、dev26 は `max: 16`）
- ⚠ **dev27 の `yjit_enabled` は `true`**（pooza/chubo2#123 の欠落は解消済み）

#### 実機で中身を 1 つ確認した（手順を通っただけで満足しない）

**#4616 の本丸＝「壊れたバイト列でマスクが外れない」を dev25 で確認し、Issue をクローズした。**

```json
{"request":{"method":"POST","path":"/mulukhiya/webhook/0000...","params":{
  "access_token":"[FILTERED]","i":"[FILTERED]","text":"[FILTERED]",
  "url":"https://example.com/?access_token=[FILTERED]&s=%3Fho"},
  "remote":"127.0.0.1"},"_encoding_error":true}
```

⚠ **`access_token` / `i` / クエリ内の token とも `[FILTERED]`**、壊れたバイト列だけが `%3Fho` へ、
`_encoding_error: true` つき、行全体が妥当な UTF-8。

- ⚠ **JSON ボディでは検証できない。**不正なバイト列を含むと `JSON.parse` が倒れ、
  `Controller#before` は Sinatra の `params`（JSON では空）へ倒れるので**ログに何も出ない**。
  **form-urlencoded で送ること**
- ⚠ **marker 文字列を grep で探す設計にしない。**`text` は `SCRUBBED_LOG_PARAMS` に入っており
  `[FILTERED]` になるので、**marker が出てこないのが正しい**（最初これで「ログが出ていない」と誤読した）

#### 検証できなかったもの

- ⚠ **#4623 / #4625（ALT 編集・`tag` purpose）は実地で確認できない。**上流 PUT が #4621 の 405 で
  届かないため。**5.35.0 で #4621 が直ってから、この 2 件も併せて実機確認する**
- ⚠ **dev26 は nginx が #4474 修正前のまま**（pooza/chubo2#188）。外部からの PUT が常に 405 で、
  vhost に `if ($http_x_mulukhiya_purpose != '')` も残っている。**dev26 で ALT 編集経路の
  実機確認を取らないこと**

### harness 実走ゲート（2026-08-22・**「新規の失敗ゼロ」で通過**）

両系を**別シェル**で実走（#4559 の取り違え対策。`controller=` と `url=` の両方で確認）。

| 系 | harness | 結果 |
| --- | --- | --- |
| Mastodon（v4.7.0） | `controller=mastodon url=http://localhost:3000` | **1184 tests / 2299 assertions / 1 failures / 0 errors / 159 omissions** |
| Misskey（2026.7.0） | `controller=misskey url=http://localhost:3001` | **1187 tests / 2289 assertions / 1 failures / 0 errors / 146 omissions** |

**失敗は両系とも `RemoteTagHandlerTest#test_handle_pre_toot` の 1 件だけ**＝ **#4584**。
⚠ **新規の失敗はゼロ**で、リリース前レビューの赤 4 件の是正による退行も無い。
**「新規の失敗ゼロ」で非ブロック化して通した**（2026-08-22 ユーザー判断。5.33.0 と同じ扱い）。

⚠ **ただし今回は放置で終わらせず、#4584 を 5.35.0 へ割り当てた**（同ユーザー判断）。
[[project_harness-zero-error-goal]] の「両系エラー 0」へ戻すため。

- omissions は参考値（2026-08-09 の 152 / 141）から 159 / 146 へ微増。**テスト総数が
  1001 → 1184 に増えている**ぶんの範囲で、前提が壊れて実行されなくなった類ではない
- ⚠ **実走中に出る `DB 接続に失敗したためスキップ: ... user "u"` は意図したテストの出力。**
  `test_apply_wires_info_token_and_postgres_dsn` が `postgres://u:p@...` という偽 DSN で
  失敗経路を検証している。ENV は `setup` / `teardown` で退避・復元されるので後続へ漏れない。
  **退行と読み違えないこと**
- ⚠ **判定基準の「既知例外は無い」は、この時点で実態と食い違っている**（docs/test-harness.md）。
  #4584 が着地したら記述を戻す

### リリース前 5 観点レビュー（2026-08-22 実施・赤 4 件を是正）

対象は `v5.33.0..develop`（64 コミット / 60 ファイル / +3648 -558）。**赤 4 件・黄 11 件・緑 6 件。**

⚠ **赤のうち 2 件は本リリースで入った退行だった。**レビューを回さなければ、
**#4589 と #4599 という「今回直したもの」自身が新しい穴を開けたまま出ていた**。

**赤 4 件は PR #4627 で是正**（Issue は #4623 / #4624 / #4625 / #4626）:

- **#4623 ALT 編集が「本文なし + CW あり」の投稿の本文を CW 文言で上書きする（🔴 退行）** —
  Mastodon の `update_immediate_attributes!` は本文が blank のとき
  `@options.delete(:spoiler_text)` を**本文へ昇格**させる。⚠ **そのとき `delete` されるので
  次の行の `key?(:spoiler_text)` が false になり CW も残る**（本文と CW に同じ文言が並ぶ）。
  本文が空なら `spoiler_text` を**キーごと送らない**ことで両立させた
- **#4624 webhook の未知 `visibility` が既定でなく `public` へ倒れる（🔴 退行）** —
  gem の `visibility_name` は未知の名前を **`public` へ丸める**ので、#4599 で足した素通しにより
  ⚠ **`private` 設定の webhook が綴り誤りや Misskey 語彙（`home`）ひとつで公開投稿**になった。
  ⚠ **判断を `visibility_for` へ寄せた**（`post` に式を残すと、配線を戻されても
  `requested_visibility` 単体のテストが緑のまま＝ #4583 / #4619 と同型）
- **#4625 `tag` purpose の PUT が添付・CW・閲覧注意・アンケートを消す** — **既存**。
  #4589 は ALT 編集側しか直していなかった。復元を `restored_body` へ括り出して両経路で共有。
  ⚠ **`status` だけは呼び出し側のものを使い、省略時は復元した本文へ倒す**（素朴に `.compact` すると
  本文まで空になる）。⚠ **`poll` も復元する**（`expires_in` は**残り秒数**。期限切れには触らない）
- **#4626 `MediaFile.download` が固定パスへ非アトミックに書く** — **既存**。URL の sha256 由来の
  固定名 ＋ `File.write` の O_TRUNC で、同一 URL の同時取得が**読み出し中のファイルを切り詰める**。
  一時ファイル ＋ `rename` へ（形は `ProgramFetcher#write_yaml` と同じ）

⚠ **既存の赤 2 件（#4625 / #4626）も 5.34.0 で直した**（2026-08-22 ユーザー判断）。
5.33.0 で #4576 を次リリースへ送ったのとは逆の判断で、**どちらも小さく、ステージング検証は
どうせ 1 回回すから**というのが理由。

**黄・緑は受け皿 8 件へ**（下の「マイルストーン未割当」）。

#### レビューの効き方について

⚠ **5 観点のうち赤を出したのは 3 観点で、観点ごとに別のものを捕まえた。**
セキュリティが #4624 / #4625、API 契約が #4623、並行性が #4626。
**スタイルと観測性は赤 0 件**（ただし黄・緑は両方から出た）。単一のレビューでは
**4 件のうち 1 件しか出なかった**ことになる。

⚠ **サブエージェントが作業ツリーの HEAD を detach させた。**観測性の担当が
`git checkout origin/develop` で過去版を読みに行き、その窓でこちらが積んだ 2 コミットが
detached HEAD 上に乗った。⚠ **`git push` は成功扱いになる**（動いていないブランチ ref を
押すだけ）ので「push 済み」と誤報告した。**レビュー指示には「git の状態も変えるな」を明記し、
過去版は `git show <rev>:<path>` で読ませること。**

### マイルストーン未割当

**5.33.0 のリリース前レビュー・harness ゲート由来の受け皿**（2026-08-12 起票）。
**#4583 だけ 5.34.0 へ繰り入れ、残り 4 件は次リリース以降へ送ることで確定**（2026-08-13 ユーザー判断）:

- **#4577 obs: 5.33.0 レビュー由来の観測性の穴 4 件（size:M）** — 番組表全滅が無音・ロック fail-open が不可視・Annict staleness が無音・Spotify の誤分類
- **#4578 test/ci: `rake lint` の slim-lint が `views/` 直下 16 本を一度も検査していない（size:S）** — dash に globstar が無いため。#4503 と同型の「守れているつもりの緑」
- **#4579 API 契約: 409 の「恒久／一過性」がクライアントから判別できない（size:M）** — 機械可読コード・`Retry-After`・increment の 3 通り
- **#4584 test: harness で `RemoteTagHandlerTest` の `キュアスタ!` タグが reject される（size:M）** — 両系で発生。**5.33.0 の退行ではない**（同一コミット連続実行で A/B 済み）。⚠ **3 つある reject 条件のどれが効いているかは未特定**。⚠ **#4583 を先に片付けないと A/B の再現性が担保できない**ので、5.34.0 で #4583 が着地してから着手する → **2026-08-15 に #4583 が着地したので着手可能**

その他:

- **#4543 obs: Sentry の未トリアージ unresolved 16 件を棚卸しする（size:M）** — `is:unresolved` 27 件のうち **16 件がコメント 0 のまま滞留**していた。§5 の手順は**新規イシューだけを見る**構造なので、手順が入る前の分がそのまま残っている。Redis 接続系 174 件 / 上流 4xx・5xx 100 件 / 単発 2 件の 3 群に分けて群ごとに判断する。上流 4xx 群には #4542 と同型（クライアント起因なのに alert）が混ざっている可能性が高い
- **#4603 obs: 存在しない digest への webhook POST が 404 なのに Sentry へ alert される（size:S）** — 2026-08-20 の
  セッション同期で Sentry から拾ったもの（MULUKHIYA-TOOT-PROXY-2J）。`post '/:digest'` の rescue が `e.alert` 固定。
  ⚠ **同じ `verify_webhook!` を通す `get '/:digest'` は `e.log`** で、GET と POST で扱いが割れている。
  #4543 の「上流 4xx 群に #4542 と同型が混ざっている」という見立てが、**上流由来ではなく自前の 404 で**当たった形
- **syslog 側のノイズ棚卸し（未起票）** — zugoga の `base_uri undefined` のように `e.log` 止まりで Sentry に出ない大量ログがある。#4543 の対象外なので別建てが要る
**5.34.0 のリリース前 5 観点レビュー由来の受け皿（2026-08-22 起票・黄 11 / 緑 6 を 8 本に集約）**:

- **#4628 obs: タグ辞書の観測性とキャッシュ運用の穴 5 件（size:M）** — ⚠ **全滅 alert が TTL 失効後は
  永久に沈黙する**（`discardable?` が `cache.present?` を見るため）／⚠ **Sidekiq が 1 時間落ちると
  失効し、投稿経路のサンダリングハードに化ける**（単一フライト無し）／`setex` 直後の読み戻し／
  世代ログの分母と分子が別勘定／`Marshal.load` が署名検証より先
- **#4629 obs: 番組表編集 4 本のクライアント起因 403/404 が `e.alert` に落ちる（size:S）** —
  ⚠ **#4594 / #4603 と同型が 3 系統目**。同じファイルの `handle_annict_write_error` が逆の方針を
  明記しているのに漏れている。共通ヘルパへ寄せるほうが再発しない
- **#4630 security: ログの秘匿の穴 2 件（size:S）** — ⚠ **`mask_url` は `\A` アンカー**なので
  **例外メッセージに埋めた URL は素通し**（5.34.0 で新設した 3 箇所）／`scrub_log_params` が
  **`blocks` / `attachments` の入れ子を素通し**＝ ⚠ **送り方で秘匿の効き方が変わる**
- **#4631 obs: ALT 編集の内部 fetch 失敗がクライアントの 404 に潰れる（size:S）** —
  ⚠ **ALT 編集が全ユーザーで壊れていても syslog 1 行しか出ない**。#4621 で切り分けを遅らせた構造
- **#4632 bug: `/media` のページ送りが境界で 1 件飛ばす（size:S）** — `limit + 1` を offset の
  基準にも使っている。⚠ **WebUI の無限スクロールでそのまま欠落する**
- **#4633 bug: webhook の添付が黙って落ちる 2 件（size:S）** — 上限超過が **200 のまま画像だけ無い
  投稿**になる／添付上限の check-then-act で **6 枚積んで 422**
- **#4634 docs: api.md の追随漏れと廃止語の残存 5 件（size:S）** — `/health` の `pool`／
  `Idempotency-Key` 節が PUT 経路と食い違う／`direct` の宛先／⚠ 廃止語「インスタンス」が
  ユーザー可視の 2 箇所
- **#4635 refactor/test: 構造改善 8 件（size:M）** — ⚠ **`forwarded_headers` のテストが自己充足**
  （ゲートを書き換えても緑）／`handler_config` を通さない唯一の箇所／`mastodon_type?` でなく
  文字列比較（#4566 で効く）／⚠ **`/health` が pid ファイル破損を OK と報告する**
  （`to_i` が 0 → `kill(0, 0)` が成功）ほか

**5.34.0 の Codex レビュー由来の受け皿（2026-08-21 起票）**:

- **#4618 obs: `/health` のプール指標が Puma プロセスローカルで、pgbouncer と Sidekiq 側の逼迫を取りこぼす（size:M）** —
  PR #4614 の Codex P1 / P2。⚠ **2026-05-19 に実際に枯れたのは pgbouncer（全プロセス・Mastodon 本体と共有）**で、
  重い SQL を流すのは別プロセスの `MediaCatalogUpdateWorker`。`/health` が読むのは**そのリクエストを処理した
  Puma プロセスの Sequel プール 1 つ**なので、どちらも直接は見えない
  - ⚠ **完全に盲目ではない**（pgbouncer が詰まれば滞留が延びて同プロセスの他スレッドが待つので `waiting` は
    遅れて上がる）。**症状の代理としては効くが、flip の影響を最初に検知するには遅い・粗い**
  - ⚠ **P2（`SELECT 1` の前にスナップショットを取る）は P1 と独立に入れられる。**現行は health 自身が
    待ち行列に並び、**前の待ちが捌けてから `num_waiting` を読む**ので有限のスパイクを取りこぼす
  - **Gate 2 は「`/health` の `waiting` ＋ flip 中は pgbouncer の `SHOW POOLS` を人が直接見る」で回す**
- **#4619 test: catalog の `only_person` subset 検証が truncate したベースラインと比較していて偽陽性になりうる（size:S）** —
  PR #4613 の Codex P2。`all_ids` は「絞り込み無しの最新 10 件」で母集合ではないため、⚠ **最新 10 件に Person 以外が
  1 件でも混ざると `only_person` 側はより古い Person で 10 件を埋め、SQL が正しいのに落ちる**。
  いま緑なのはデータの並びがたまたま Person で埋まっているからにすぎない（#4583 と同型）。
  ⚠ **DB を持たない CI ではクラスごと omission** なので、赤は harness 実走でしか出ない

**ginseng-core からの取り込み依頼（2026-08-20〜21・向こうが着地させた分）**。⚠ **`Gemfile.lock` は
まだ旧 revision（`ab02f5e`）で、`bundle update ginseng-core` は未実施**:

- **#4616 は 5.34.0 へ繰り入れた**（2026-08-21 ユーザー判断・上のスコープ節）。**本番で開いている実害**のため。
  ⚠ 併せて #514（`/http/timeout/seconds` が効いていなかった＝ #4593）・#526 / #534（`max_bytes` ＝ #4612）・
  #528 / #533（`host_validator` の使い回し）も `main` に入っており、**同じ `bundle update` に乗ってくる**。
  ⚠ **乗ってくることと、こちら側の載せ替え作業を 5.34.0 でやることは別**
- **#4617 chore: ginseng-core の cert タスクを受け取る（size:S）** — `cert:update` / `cert:check` を gem が配るようになった
  （`Ginseng.load_tasks` の 1 行）。#4586 の受け皿。⚠ **急がない**（上流側で「存在しないパスは `SSL_CERT_FILE` に
  立てない」が入ったので**現状は無害**）。⚠ **`cert/cacert.pem` をコミットするかは判断が要る**
  （向こうの推奨は「コミットせずデプロイ時に `rake cert:update`」＝更新の当番を増やさない）
- **#4612 security: `MediaFile.download` の受信バイト上限が「読み切ってから」しか効かない（size:S）** —
  #4576（PR #4611）の Codex P1 の受け皿。⚠ **gem 側の `max_bytes` が着地したので着手可能になった**
  （起票時は「gem 側の対応待ち」だった）。`bundle update` と同じサイクルで載せ替える

**設定検証・入口の堅牢化まわり（2026-08-15〜19 起票・いずれも未スコープ）**。⚠ **`ginseng-*` 側と対になっているものが多い**
（[[feedback_fix-may-not-reach-through-ginseng]]）。まとめて 1 サイクルにするか個別に散らすかは次期マイルストーン確定時に決める:

- **#4596 bug: config 検証の strict が構造的に発火しない（size:S）** — `Mulukhiya.validate_config` の `raise` を
  **同じメソッドの `rescue => e` が必ず受ける**（`ConfigError < Ginseng::Error < StandardError`）。
  ⚠ **`strict` を有効にしても起動は止まらない**＝守っているつもりの検証。[[feedback_fail-open-guard-footgun]] の実例
- **#4597 bug: schema の `format` が 1 つも検証していない（size:M）** — `uri` 以外（regex 6 / hostname 2 / email 1）は
  **json-schema 6 に検証実装が無く素通し**。⚠ **`validate_formats: true` を渡しても変わらない**（フラグの問題ではない）。
  ⚠ `config/schema/base.yaml` の `format: ^/` は **format 名ですらない**
- **#4600 bug: 不正な UTF-8 バイト列を含むリクエストが 500 + Sentry になる（size:M）** — 入口で 400 に落とす。
  ⚠ **`JSON.parse` は不正 UTF-8 を弾かない。**リクエストログが通り抜けているのは `SCRUBBED_LOG_PARAMS` で
  `[FILTERED]` に置換されるからで、**偶然の防波堤**。対は pooza/ginseng-core#518 / pooza/ginseng-fediverse#248
- **#4593 perf/bug: HTTP タイムアウトが未設定（size:S）** — `/http/timeout/seconds` が無く、`Ginseng::HTTP` 側も
  `get` / `post` / `put` / `delete` に `timeout:` を渡していない（pooza/ginseng-core#514）＝**両側とも未設定で実効 60 秒**。
  `retry.limit: 3` と合わせて最悪 180 秒級が**同期の投稿経路にぶら下がる**。⚠ **実測はまだ無い**（設定が効いていない事実の記録）。
  #4573 が「黙って空になる」なら、こちらは「黙って遅くなる」
- **#4586 bug: Listener の `root_cert_file` が `SSL_CERT_FILE` にフォールバックし、存在しないパスを渡しうる（security）** —
  対は pooza/ginseng-core#512（利用アプリに cert タスクが無い）・#515（cacert.pem に更新の当番が無い）

**ginseng-style（2026-08-19 新設）**。Ruby の書き方・テスト方針・表記規約・RuboCop 設定の正本を切り出した gem リポジトリ。
モロヘイヤ側の取り込みが #4601 / PR #4602。⚠ **今後「書き方」の指示が出たら正本は ginseng-style の `docs/`**。
⚠ **ginseng-\* 自体の残件はこのリポジトリの管轄外**（§6 のとおり専任セッションがある）。こちらは
`inherit_gem` の追随と、送った Issue / PR の結果待ちだけを持つ。

- **pooza/chubo2#166 ops: sweep の unattended-upgrades が itamae 管理外** — 2026-08-12 06:40 に systemd 更新の巻き添えで `redis-server` が再起動し、Sidekiq が Sentry へ 8 イベント（一過性・復旧済み・triage コメント済み）。⚠ **sweep は「再起動で PG が上がらない地雷」を抱えているのに `postgresql-16` が自動更新の射程内**なのが本題。モロヘイヤ側の作業は無い

### fedi-test-harness の検証状況

**Mastodon v4.7.1 stable を 2026-09-02 に実走・`verified` 昇格**（⚠⚠ **GHSA 3 件のセキュリティリリース**。
本番・ステージング 6 台への適用はユーザーが同日に完了済みで、harness 検証は 07-28 の 4.6.4 と同じく後追い）。
**1291 tests / 2490 assertions / 0 failures / 0 errors / 159 omissions（100% passed、391 秒）**。

- **DB 直読み層は個別にも実走**: account 34 / status 27 / postgres 11 は **omission 0 で全緑**、
  attachment は 21 tests / **2 omissions**（既知・pooza/chubo2#64）
- ⚠ **omission 159 件は v4.7.0 と同数。**tests が 1156 → 1291 に増えたのは 5.36.0 開発中だからで、
  **Mastodon 版の影響と読まない**
- **4.7.0 → 4.7.1 はモロヘイヤの面に当たらない**（59 files / 10 commits）。admin 系 15 コントローラ＋
  新設 `Admin::PermissionsConcern`（⚠ **モロヘイヤは Mastodon の admin API を 1 本も叩かない**）／
  `json_ld_helper` と `ProcessActivityService` ＝ AP 受信側／認証まわり。
  ⚠⚠ **マイグレーションの追加は無く、変更された 2 本は冪等化＝適用済み DB では no-op。
  スキーマもシリアライザも 4.7.0 から不変**

以下は 1 つ前の昇格（v4.7.0）の記録。
**Mastodon v4.7.0 stable を 2026-08-21 に実走・`verified` 昇格**（本番 3 台・ステージング 3 台への適用と同日。
**本番と検証済み版が揃った**）。**1156 tests / 2250 assertions / 0 failures / 0 errors / 159 omissions
（100% passed、332 秒）**。

- **DB 直読み層は個別にも実走**: account 34 / status 27 / postgres 10 は **omission 0 で全緑**、
  attachment は 20 tests / 0 failures / **2 omissions**
- ⚠ **attachment の omission 2 件を 4.7 の影響と読まない。**#4613 で足したページ送りのテストが
  **ページ 2 を作れるだけの media を harness が seed していない**ため（pooza/chubo2#64）。
  08-16 の「attachment 17 tests / omission 0」との差は**モロヘイヤ側でテストが増えた分**
- ⚠ **rc.1 → stable の差分は harness の観点では空だった**（49 files / 24 commits・**マイグレーションなし・
  DB スキーマ変更なし・シリアライザ変更なし**。Ruby 側は `ActivityPub::ProcessAccountService` +3-1 と
  admin 系の文言のみ）。**見込みで昇格させず回し直した結果、08-16 の rc.1 全緑がそのまま再現した**
- Misskey は stable 2026.7.0 据え置き。2026.8.0-alpha.0 は prerelease なので**方針どおり動かない**。
  ⚠ **今回は Mastodon 側だけの実走**なので、[[project_harness-zero-error-goal]]（両系エラー 0）の
  未達（#4584）は解消していない

**Mastodon v4.7.0-rc.1 を 2026-08-16 に実走済み**（RC なので `verified` は昇格させない）。
**1086 tests / 2157 assertions / 0 failures / 0 errors / 157 omissions（100% passed）**、
DB 直読み層（account / status / attachment / postgres）も **omission 0 で全緑**。
4.6.6 → 4.7.0-rc.1 でモロヘイヤに当たりうる 3 点（`accounts.uri` の nullable 化 + UNIQUE 張り替え、
`account_summaries` の実テーブル化、`AccountSerializer` の `pretty_username`）は**実コードでもすべて空振り**。
⚠ **`statuses` テーブルは 4.6.6 から無変更**（nullable になるのは `keypairs.uri`）。
⚠ **tests / omissions の増減を Mastodon 版の影響と読まない**（母数はモロヘイヤ側の開発で動く）。詳細は台帳の 2026-08-16 節。
⚠ **ポート 3000 の衝突と、失敗した proxy コンテナが `exited` で残って `up -d` を繰り返しても復旧しない罠**を踏んだ
（`docker compose rm -sf proxy` で解決）。pooza/chubo2#178 で修正済み＝**両ハーネスの同時起動が可能になった**（[test-harness.md](test-harness.md)）。

以下は現 `verified` の記録。**Mastodon v4.6.6 を 2026-08-14 に検証・verified 昇格**（pooza/chubo2#169 でピンも bump）。
**本番 3 台・ステージング 3 台へは 2026-08-14 にユーザーが適用済み**で、harness 検証は後追い。
実走は **1050 tests / 2101 assertions / 0 failures / 0 errors / 152 omissions（100% passed）**＝退行ゼロ
（omission は v4.6.5 と同数）。⚠ **実走前に `redis-cli -n 1 UNLINK tagging_dictionary` を踏んでいる**（#4583。**2026-08-15 着地済みなので次回以降は不要**）。
4.6.5 → 4.6.6 は **マイグレーション無し・依存無変更・シリアライザ無変更**で、モロヘイヤが叩く REST にも
直読みするスキーマにも掛からない。⚠ **harness の `update-version.sh` がシークレット無しの `.env` を作る不具合**
（後続の `setup.sh` が `db:prepare` で落ちる）を踏んだ。pooza/chubo2#168 として修正済み。

以下は 1 つ前の昇格（v4.6.5）の記録。**Mastodon v4.6.5 を 2026-08-09 に検証・verified 昇格**（pooza/chubo2#153 クローズ）。同一の mulukhiya HEAD を v4.6.5 / v4.6.4 でクリーン再構築して実走・比較し、**失敗集合の一致＝退行ゼロ**を確認した（1001 tests / 0 errors、両版で omission 完全一致）。詳細は [harness-verified-versions.yaml](harness-verified-versions.yaml) の 2026-08-09 節。

⚠ **07-30 の 879 tests / 0 failures とは比較にならない。** #4503 の可視化と harness のトークン供給で実行本数が増え、これまで走っていなかったテストが初めてアサートしている。**「前回 0 failures だったのに増えた」を退行と読まないこと。**上記 5 件の解消で Mastodon 側は再び 0 failures / 0 errors になり、**#4492 の解消で Misskey 側も 0 failures / 0 errors**（1004 tests / 141 omissions）。両系エラー 0 の目標を一度達成した。

⚠ **2026-08-12 の再実走で Misskey 側が 1 failures に戻っている**（`RemoteTagHandlerTest`・#4584）。**5.33.0 の退行ではない**ことは同一コミットの連続実行で確かめてあり、「新規の失敗ゼロ」でリリースを通した。`project_harness-zero-error-goal` は**未達に戻った状態**なので、#4584 / #4583 を消化するまで「両系エラー 0」と書かないこと。

### マイルストーン外の繰越（着手条件待ち）

- **#4414 security: Spotify OAuth ハードニング（size:M）** — capsicum#570 復活と歩調を合わせる（全台 OFF のため単独では着手しない）
- **#4428 test: fedi-test-harness で webhook 投稿経路をインプロセス検証する（size:M）** — chubo2#63 と対。chubo2 側の着地待ち

## リリース済み: 5.33.0（2026-08-12）

**土台テーマは「テストが実際に走っていない」の解消**で、#4503 → #4508 → #4492 の順に消化して完了した（5.32.0 から丸ごと繰り越し）。
そこへ #4524（SSRF の DNS リバインディング）・#4534（番組表の書き込みロック）・#4549 / #4559 / #4560 / #4567 が乗った回。
依存する ginseng-core は 1.15.34 → **1.16.2**（pooza/ginseng-core#499 / #503）。GitHub マイルストーンは #631。

**本番デプロイ: 4 台完了**（2026-08-12、shallu → zugoga → gomander → sweep の順。
全台 version 5.33.0 / health 200（全サブシステム OK）/ `yjit_enabled: true` / Ruby 4.0.6 据え置き）。
**5.32.1 が zugoga 限定だったことによるバージョンの不揃いは、これで解消した。**
⚠ **ただしこの不揃いを「だからリリースを急ぐべき」の根拠に使わないこと**（2026-08-12 ユーザー明示: 「不揃いは特に気にしていません」）。
揃っていない状態そのものに実害は無い。**急ぐ理由が要るときは実害のあるものを挙げる。**

デプロイで踏んだこと 3 件:

- ⚠ **`BUNDLED WITH` が 4.0.17 → 4.0.18 に上がっていた。**4 台とも `bundle install` の前に `gem install bundler -v 4.0.18` を明示した。
  ステージングで踏んだ罠（[[project_staging-app-deploy-runbook]]）が本番でもそのまま出る。**`bundle update` を含む回は毎回この確認が要る**
- ⚠ **`pgrep -f mulukhiya` では listener が漏れる。**プロセス名は `ruby: bin/listener_daemon.rb start` で `mulukhiya` を含まない。
  「生存 pid が吐いたログだけを見る」検証をこれでやると、**listener を素通ししたまま「エラー 0」と言える**。`pgrep -f "mulukhiya|listener_daemon"` で取ること
- sweep で `rbenv: cannot rehash: ~/.rbenv/shims/.rbenv-shim exists` が出た。**2026-07-09 に中断した rehash の置き土産**で他 3 台には無い。
  退避して `rbenv rehash` で解消（shim 46 本のまま）。⚠ **その直後の `bundle --version` が 2.6.9 に見えるのは正常**
  （sweep は `rbenv global = system`。リポジトリ内では `.ruby-version` により 4.0.6 + bundler 4.0.18 が選ばれる）

**本番でも実機確認を取った**（デプロイ手順を通っただけで満足しない）:

```text
--- #4574 ゼロアドレス（shallu） ---
  0.0.0.0              internal=true
  ::                   internal=true
  64:ff9b:1::7f00:1    internal=true
  255.255.255.255      internal=true
  100.64.0.1           internal=true
  公開 8.8.8.8               internal=false
  公開 2001:4860:4860::8888  internal=false
--- #4575 setnx（shallu・テスト用キー。実キー program には触れない） ---
  1st=true 2nd=false value="v1"
```

⚠ **新設した予約レンジが正当な宛先を巻き込んでいないことも確かめた**（4 台とも `Rejected host` が 0 件）。
再起動後の生存 3 プロセスが吐いたログにエラーは 4 台とも 0 行（shallu 255 行 / zugoga 213 行 / gomander 244 行 / sweep 138 行 中）。
`/mulukhiya/`・`/mulukhiya/app/program`・`/mulukhiya/api/program.ics` も 4 台とも 200。

**リリース時点の実測**: `rake test` **975 tests / 1335 assertions / 0 failures / 0 errors / 313 omissions**。
5.33.0 でテストは 954 → 975 に増えたが **omission は 313 のまま**（新規 21 件はすべて実際に走っている）なので、
CI の `omission_baseline`（mastodon 313 / misskey 302）は据え置きでよい。

### リリース前 5 観点レビュー（2026-08-12 実施・赤 2 件を是正）

5 観点を独立したサブエージェントで並列に走らせ、指摘を合流させた。**重複を畳んで実質の赤は 4 件。**
⚠ **セキュリティ観点と観測性観点が独立に同じ 2 件へ到達**した（ゼロアドレス・キャッシュ温めの競合）。裏付けとしては強い部類。

| 観点 | 赤 | 黄 | 緑 |
| --- | --- | --- | --- |
| セキュリティ | 3 | 1 | 3 |
| 並行性・ライフサイクル | 1 | 2 | 4 |
| エラー処理・観測性 | 1 | 5 | 2 |
| API 契約 | 1 | 2 | 3 |
| スタイル・規約 | 0 | 3 | 3 |

**本リリースで対応した赤 2 件**（どちらも今回の新規コード自身の穴）:

- **#4574 内部アドレス判定がゼロアドレスを素通り**（PR #4580）— `private? / loopback? / link_local?` は `0.0.0.0` と `::` にすべて false を返す。**実測で `Net::HTTP#ipaddr = "0.0.0.0"` がループバックの待受へ 200 で到達**。⚠ **ブラインドではない**（各ホップの失敗が `errors` に積まれ `reportable?` が必ず true を返すので、`Connection refused` と `Bad response NNN` の差が投稿者へ戻る＝結果の見える内部ポートスキャン）。⚠ **#4524 が作った穴ではない**（v5.32.1 の `public?` も同じ 3 述語）。#4524 が変えたのは pinning で決定的な経路になった点で、**述語を書き直したのが 5.33.0 だから塞ぐならこのリリース**
  - Codex P1（マージ前）で **RFC 8215 の local-use NAT64 prefix `64:ff9b:1::/48`** の漏れを指摘され取り込んだ。RFC 6146 の well-known prefix `64:ff9b::/96` とは**別レンジ**。⚠ この Issue 自体が「NAT64 のある環境で顕在化しうる」を理由にレンジを足しているので、片方だけ塞ぐのは筋が通らない
- **#4575 読み経路のキャッシュ温めがロックの外**（PR #4581）— `load_from_yaml` が**読み経路のまま無条件 SET** を撃つ。**#4534 は書き手同士を直列化したが、書き手 × 読み手が残っていた**（「塞いだつもりで開いていた」の 4 度目）。`program` キャッシュに TTL が無く `load` はキャッシュを優先するので、以降すべての面が旧データを返し、次の編集が YAML まで巻き戻す。⚠ **窓はミリ秒ではない**（Redis 再起動直後は死んだソケットを掴んだ最初の 1 コマンドが必ず例外になり、リトライで 1 秒以上眠る＝**デプロイ直後の編集がいちばん危ない**）。読み経路だけ `SET NX` に分けた。⚠ **読み経路をロックに載せる方向は採らない**（読みは書きより桁違いに多く 409 が跳ね上がる）

**既存の赤 2 件は別建て（#4576・5.34.0）**。`is_cat` の webfinger が無検証（リダイレクト未検証 + pinning 無し）と、webhook の `image_url` が **full-read SSRF**。⚠ **5.33.0 に積まなかった**のは、修正が全画像ハンドラと webfinger 経路に及び、**CDN への pinning は「複数 A レコードのフォールバックが効かない」既知のトレードオフを広い面へ適用する**ことになるため（harness 実走込みの独立サイクルが要る＝2026-08-12 ユーザー判断）。

**黄・緑の受け皿は用途別に 3 本**: #4577（観測性 4 件）／ #4578（`views/*.slim` 16 本が未 lint）／ #4579（409 の恒久・一過性が判別できない）。

#### ⚠ サブエージェントの報告をコードで検証せずに写して、危険な docs を書いた

api.md に「Annict の staleness で載らなかったときは**再実行すれば解決する**」と書いたが、**従うとデータがずれる**（PR #4582 の Codex P1 で発覚、`20c872de` で是正）。

`increment_episode` のロック内は **①話数 +1 → ②`annict_episode_id` を nil → ③`next_on` を 7 日前進 → ④`annict_applicable?` の判定 → ⑤`save`（無条件）** の順で、**ガードが閉じるのは ④ の「Annict メタデータを載せるか」だけ**。増分そのものは成功して保存済みなので、再実行すると**話数を飛ばして日付が 7 日ずれる**。正しくは `PUT /admin/program/entry/:key` で補う。

**赤 4 件は実コードと実測で裏を取ったのに、黄 1 件を素通しした。**サブエージェントの結論は額面どおり受け取らない、が観点ごとに緩まないようにする。同じ誤りを写していた #4579 / #4577 にも訂正コメントを入れてある。

### ステージング検証・2 回目（2026-08-12・レビュー是正後・**4 台とも緑**）

赤 2 件の是正を含む `dd85ee7b` を dev24-27 へ再適用。**4 台とも version 5.33.0・health 200（全サブシステム OK）・
WebUI 200・番組表エディタ 200**。⚠ **再起動後のプロセスが吐いたログに新しいエラー署名は無い**
（生存 pid で絞って確認。残るのは GAS の HEAD 403 と #4573 の辞書エラーで、いずれも既存事象）。

**是正 2 件が実機で効いていることを dev25 で直接確認した**（手順を通っただけで満足しない）:

```text
--- #4574 ゼロアドレス ---
  0.0.0.0              internal=true
  ::                   internal=true
  64:ff9b:1::7f00:1    internal=true
  公開: 8.8.8.8 internal=false
--- #4575 setnx ---
  1st=true 2nd=false value="v1"
```

### ⚠ 旧: ステージング検証・1 回目（2026-08-12・4 台とも緑・**レビュー是正前の記録**）

`develop` の HEAD（`640ee959`）を dev24 美食丼 / dev25 キュアスタ！ / dev26 デルムリン丼（Mastodon）/ dev27 ダイスキー（Misskey）へ適用。
**4 台とも version 5.33.0・`/mulukhiya/api/health` 200（redis / sidekiq / postgres / streaming すべて OK）・WebUI 200**、
番組表エディタ（`/mulukhiya/app/program`）と `.ics`（`/mulukhiya/api/program.ics`）も 200。
**再起動後のプロセスが吐いたログにエラーは 1 行も無い**（生存 pid で grep して確認。再起動前の pid が吐いた辞書取得エラーは 5.32.0 時点からの既存事象）。

- ⚠ **`Gemfile.lock` の `BUNDLED WITH` が 4.0.18 に上がっている**（`640ee959`）のに 4 台の bundler は 4.0.17 だった。
  **FreeBSD では bundler の自己インストール → 再 exec が `/bin/sh` へフォールバックして落ちる**（[[project_staging-app-deploy-runbook]] の既知の罠）ので、
  `bundle install` の前に `gem install bundler -v 4.0.18` を明示した。**`bundle update` を含む回のデプロイでは毎回この確認が要る**
- ⚠ **ssh 越しに `service mulukhiya-listener restart` を素で叩くとセッションが返ってこない**。
  デーモンが ssh の stdout を握ったままになるため。`</dev/null >/dev/null 2>&1` を付けること（health は別セッションから叩けば確認できる）
- dev24-26 は monit が `/mulukhiya/api/health` を 3 サイクル監視して 3 サービスを再起動する構成なので、
  デプロイ中は `monit unmonitor mulukhiya` → 完了後 `monit monitor mulukhiya` で挟んだ。⚠ **`monit monitor` の反映は次サイクル**（直後の summary は `monitor pending` と出る）
- dev27 の `yjit_enabled: false` は既知の欠落（pooza/chubo2#123）で退行ではない。dev24-26 は `yjit_enabled: true`

**モンキーテスト待ち**: #4534（番組表の書き込みロック）と #4560（`warn` の JSON 化・マスキング）は
ステージングで目視できるためクローズせず開けてある。確認項目は各 Issue のコメントが正本。

### harness 実走ゲート（2026-08-12 再実走・**「新規の失敗ゼロ」で非ブロック化**）

レビュー是正後の HEAD（`2c69bb31`）で両系を再実走。**両系 0 failures は満たせていない**が、
**#4508 の前例（「既知集合と完全一致 = 新規の失敗ゼロ」で通す）に倣って非ブロック化した**（2026-08-12 ユーザー判断）。

| 系 | 結果 |
| --- | --- |
| Mastodon（`tagging_dictionary` 空） | **1050 tests / 0 failures / 0 errors** / 152 omissions |
| Mastodon（キャッシュ温） | 1050 tests / 1 failures（`RemoteTagHandlerTest`） |
| Misskey（キャッシュ空・3 回） | 1053 tests / **1 failures**（`RemoteTagHandlerTest`）/ 0 errors / 141 omissions |

**非ブロック化の根拠は A/B。**`tagging_dictionary` をクリアしたうえで**同一コミットを連続実行**して比較し、
是正前 HEAD（`640ee959`）でも Misskey 2/2 で同じく落ちることを確認した（現行は 3/3）。**新規の失敗ではない。**
受け皿は **#4584**（`キュアスタ!` が reject される・原因未特定）。

#### ⚠ この日踏んだ落とし穴 2 つ（#4583 / #4584 として起票）

- **`tagging_dictionary` が TTL 無し（実測 `TTL` = -1）で Redis に居座り、実行をまたいでもコミットを切り替えても残る。**
  **ゲートの結果が「前に一度回したか」で変わる**（同一コミット・同一 harness で 0 failures → 1 failures）。
  当面は **実走の前に `redis-cli -n 1 UNLINK tagging_dictionary`** を踏む。#4503 / #4559 と同じ「守れているつもりの緑」型 → **#4583**
  （⚠ **2026-08-15 着地。以降この手作業は不要**でスイートのロード時に自動で捨てる）
- ⚠ **A/B はコミットを交互に変えるだけでは足りない。**`DictionaryTagHandlerTest` を「5.33.0 の退行」と判断しかけた。
  交互に 4 回回すと 2→1→2→1 ときれいに再現したが、**同一コミットを 2 回続けて**回すと 2→1 と揺れた。
  **run 単位の状態依存とコミット差は、同一コミットの連続実行を入れないと区別できない。**

### ⚠ 旧: harness 実走ゲート（2026-08-11・両系緑で通過・**レビュー是正前の記録**）

同一 HEAD（`develop` = #4572 マージ後）で両系を実走。**判定基準（両系 0 failures / 0 errors、`TestHarness: controller=` が狙った系と一致）をいずれも満たす。**

| 系 | 結果 | announce |
| --- | --- | --- |
| Mastodon（harness v4.6.5） | **1042 tests / 2079 assertions / 0 failures / 0 errors / 152 omissions** | `controller=mastodon url=http://localhost:3000` |
| Misskey（harness 2026.7.0） | **1045 tests / 2112 assertions / 0 failures / 0 errors / 141 omissions** | `controller=misskey url=http://localhost:3000` |

omission は両系とも 2026-08-09 の参考値（152 / 141）と**完全一致**。tests が参考値（1001 / 1004）より増えているのは #4534 系列で 16 件足したぶんとシード差。上流バージョンの昇格は伴わないので台帳（harness-verified-versions.yaml）は据え置き。

#### ⚠ この日踏んだ落とし穴 3 つ（次回も踏む）

- **両ハーネスは同時に起動できない。**Misskey ハーネスも `MISSKEY_PORT=3000` で Mastodon と衝突する。**片方を `teardown.sh` してからもう片方を `setup.sh`**（`setup.sh` は 1 系あたり 8〜9 分）。⚠ **`url=` は両系とも `localhost:3000` なので取り違えの判別に使えない。`controller=` の側を見ること**（#4559 のドキュメント例にある `:3001` は実態と違う）
- ⚠ **系の分離に `env -i` を使うなら `LANG` を残す。**落とすと Ruby の外部エンコーディングが US-ASCII になり、**製品と無関係な `invalid byte sequence in US-ASCII` が 6 件（1 failures / 5 errors）出る**。退行と読み違えかけた。`env -i HOME PATH TERM LANG LC_ALL` で足りる（`MASTODON_count=0` を実走前に出して分離も確かめた）
- ⚠ **Mastodon 実走中に出る `TestHarness: DB 接続に失敗したためスキップ: ... password authentication failed for user "u"` は正常。**`TestHarnessTest` が配線を検証するために**わざと偽 DSN（`postgres://u:p@…`）を差している**もので、環境の不備ではない。DB 依存テストは実際に走っている（omission が 313 → 152 に減っているのが証拠）

### 着地済み: #4534 番組表の書き込みが無ロックの read-modify-write（2026-08-11）

**5.32.0 で意図的に見送っていた最後の実装項目。**「実況が使う書き込み経路そのものにロックを入れる変更」なので、ニチアサ（次は 08-16）まで runway のあるタイミングで入れた。

- `ProgramLockStorage` を新設。`ComposeTemplateLockStorage`（#4457 / #4460）と同型（`SET NX EX` + compare-and-delete + fail-open、TTL は**定数** 30 秒）。番組表はインスタンスに 1 つなので key も 1 つ
- 編集 4 メソッドは `lock.synchronize` の内側で `fetcher.save` を直接呼ぶ。⚠ **公開 `save` 経由にすると自分のロックと衝突する**
- **`save` もロックに載せた。**auto_update の pull（`ProgramUpdateWorker`）とエディタの編集は同じ YAML / Redis を触るので、別ロックにすると交差する
- `ProgramUpdateWorker` は競合を **alert に上げず**次の周回へ送る（every 1m で追いつく。直列化が意図どおり働いた結果を毎分 Sentry に流すのは #4542 と同型）
- ⚠ **ロックの正テストを `ProgramTest` に置かなかった。**あちらの `disable?` は `livecure?`（`var/program.yaml` が在るか `/program/urls` が設定されているか）で丸ごと倒れるので、番組表を持たない環境では**一度も走らない**（#4549 で `absolute_uri` をクラスメソッドへ出したのと同じ理由）。`ProgramWriteLockTest` として独立させた
  - ⚠ **例外クラスだけでなくメッセージまで見る。**`auto_update` の 409 も `ConflictError` なので、クラスだけだと**ロックが無くても緑になる**
  - ⚠ このテストは書き込みを 1 つも成功させない（全ケースがロック獲得の時点で倒れる）ので、`var/program.yaml` も Redis も触らない

#### ⚠ 初版は Annict をロックの内側に置いていた（同日中に是正・PR #4571）

**「話数の +1 とサブタイトルの解決は不可分だから」という理由で内側に置いたのは誤り**だった（PR #4569 の Codex P2）。

- `/service/annict/timeout: 5` は **open と read の双方**に効くので、3 回で素直に **TTL(30 秒) に届く**。ロックが先に失効すると別の編集が獲得でき、そこへ元のリクエストが書き戻して**塞いだはずの lost update がそのまま戻る**
- ⚠ **TTL を伸ばす手は採らない。**プロセスが死んだときに編集が止まる時間もそのまま伸びる
- ⚠ **ロックを持っている区間にネットワーク I/O を入れない**、が一般則。Annict はロックの外で先に引き、**「引いた時点の話数と作品 ID」を持ち回ってロックの中で一致を確かめる**。判定は純関数 `annict_applicable?` に出し、`ProgramAnnictStalenessTest` で検証する
  - ⚠ **話数だけでは足りない**（PR #4571 の Codex P2 → PR #4572）。`ProgramEntryUpdateContract` は `annict_work_id` の変更を許しているので、待っている間に作品を差し替えられると**話数は同じだが別作品**になり、旧作品のサブタイトルが載る。**照合は話数と作品 ID の両方**
- ⚠ **存在チェックの正本はロックの中に残す。**外で `NotFoundError` を上げると、**ロック競合より先に 404 を返す**ようになり `ProgramWriteLockTest` が実際に落ちた
- 付随: `persist` を潰して `fetcher.save` 直呼びにした。⚠ **`Metrics/ClassLength` の上限 200 行に合わせるための削りであって設計判断ではない。**この学びを踏まえ、PR #4572 で 201 行になった際は**同じ捻出をせず inline disable で明示**した。正しい直し方（参照系と編集系の分離）は **#4570**

⚠ **この #4534 の系列は「塞いだつもりで開いていた」が 3 連続で出た**（TTL 超過 → 作品 ID 未照合）。**ロックや排他を入れる変更は、入れた直後の Codex 追撃まで込みで 1 セットと見る。**

### 着地済み: #4567 route-not-found 以外の 404 を omit していた（2026-08-11）

PR #4557 の Codex P2。**2026-08-10 の棚卸し（直近 8 PR 横断）でも取り残されていた**もので、同期のリアクション 0 走査で拾った。`endpoint_missing?` が `statusCode == 404` だけを見ていたため、ルートには届いたうえで参照先が無い 404 まで「エンドポイント未提供」として omit し、webhook のルーティング退行を飲みうる状態だった。

⚠ **初版（PR #4568）の `message` 部分一致でも足りず、同日中に是正した**（PR #4568 の Codex P2 → PR #4571）。ハンドラが同じ Fastify 包絡で `Webhook <path> not found` を返すと path を含むので一致し、**ルートは在るのに omit する**。route-miss の文面ごと（`Route POST:<path> not found`）突き合わせる。`Webhook#command` は必ず POST なのでメソッド名も固定でよい。

⚠ 文言が将来ずれた場合は omit されず **assert で赤くなる**方向に倒れる。実退行を飲むより検証条件のズレに気づけるほうを採った。

### Codex レビューの棚卸し（2026-08-11）

**⚠ 前日「直近 8 PR を横断で走査し全件処理した」と記録したのに、PR #4557 の P2 が 1 件リアクション 0 で残っていた。**同じセッション中に PR をマージし続けると、走査の後に着いたコメントがそのまま落ちる。さらに本日マージした PR #4568 / #4569 の**両方**にマージ直後 P2 が届いた（どちらも実質的な穴で、同セッション中に PR #4571 で消化）。

**PR を出したセッションは、締める直前にもう一度リアクション 0 走査を回すこと。**「棚卸し済み」は次セッションへの免罪符にならない。

### 着地済み: #4524 SSRF allowlist の DNS リバインディング（2026-08-10）

**「名前で検証して名前で接続する」構造そのものを畳んだ。**`RemoteHost.public?` は解決結果を真偽値に潰していたので、権威 DNS を握った相手が検証時だけ公開 IP アドレスを返し、接続時に 127.0.0.1 を返せた（TOCTOU）。**#4410 のホップ検証も #4523 のプリフライト検証も、この構造がある限り素通りできる。**

- `RemoteHost.allowed_address` を新設し、`validator` は**真偽値でなく接続先の IP アドレス** を返す。ginseng-core 1.16.0 が文字列を受けると `Net::HTTP#ipaddr=` で接続先を固定する（pooza/ginseng-core#503 / PR #504、`Ginseng::PinnedAddressAdapter`）
- ⚠ **`ipaddr=` は接続先だけを差し替える。**`Host:` ヘッダと TLS の SNI・証明書検証はホスト名のままなので HTTPS の検証は壊れない
- ⚠ **pinning はホップごとに付け替える**（リダイレクト先は別ホスト）
- ⚠ **IPv4 があれば IPv4 を採る。**`getaddresses` は A と AAAA を混ぜて返すので素直に先頭を採ると IPv6 を掴む（#4464 で踏んだ `::1` の 305ms と同型）
- **トレードオフ**: アドレスを 1 本に固定するので、**複数 A レコードのフォールバックは効かなくなる**。対象は管理者が設定した少数の URL なので許容した
- ⚠ 拒否の戻りが **`false` → `nil`** に変わった。呼び出し元はいずれも真偽で判定しているので falsy であればよい

**マージ後に Codex の P1 が 2 件届き、同日中に是正した（PR #4565 / pooza/ginseng-core#505、1.16.1）。どちらも「塞いだつもりで開いていた」型。**

- **短縮 URL の展開だけ pinning を素通りしていた** — `ShortenedURLHandler#permitted_host?` が validator の戻り（IP アドレス）を捨て、`fetch_redirect` は名前で GET し直していた。⚠ **ここは `host_validator` に任せられない**（あちらは追従まで肩代わりして最終レスポンスだけ返すので展開先が取れない）。**追うのがこちらである以上、pinning もこちらの責務**
- **プロキシ経由では pinning が効かない** — `Net::HTTP#connect` は `proxy?` のとき `@ipaddr` を見ずプロキシへ繋ぎ、平文なら絶対 URI・HTTPS なら CONNECT でホスト名を渡す。**名前を解決するのはプロキシ**なのでリバインディングは成立する。fail-closed にした。⚠ `Net::HTTP.new` の proxy 引数は既定が `:ENV` なので、`http_proxy` を置いた環境では**明示していなくても**該当する
  - さらに P2 で「その拒否を `repeat` が 5 回叩き直す」（上流レスポンスの無い `GatewayError` は `source_status` が 502 = 一時障害と読まれる）ことが判明し、`Ginseng::PinningError` を新設して非再送に（pooza/ginseng-core#506、**1.16.2**）。⚠ **設定起因の失敗を再送で解決しようとしない**

### 5.31.0 レビュー由来の受け皿 Issue

5.32.0 で **#4535 / #4536 と #4537 の 1・4**、2026-08-10 に **#4537 の 2・3・5・6**（PR #4563）を消化した。残りは 1 本。

- **#4534** 番組表書き込みの無ロック RMW（サーバー側ロック・size:M）。**5.32.0 では意図的に見送った**（実況が使う書き込み経路そのものにロックを入れる変更で、二度押しは #4533 でクライアント側が塞いである）
- **#4537 の 2・3・5・6（着地）** — Spotify の `invalid_request` を運用側不備に分類（⚠ `Ginseng::AuthError` は **403**、401 ではない）／`webhook.url` を `available?` で nullable 化／効かない `silent_statuses: [413]` の撤去・透過を Hash 限定に・`source_body` のメモ化（ginseng-core 1.15.37）／`Mulukhiya::ForeignGatewayError` を新設し、**引用元（他人のサーバー）由来は #4480 の透過に乗せない**
  - ⚠ **ForeignGatewayError は現状どの経路からもリクエスト層へ届かない**（呼び出し元がすべて degrade する）。「届いたときに透過されない」不変条件を型で担保するためのもの

### Codex レビューの棚卸し（2026-08-10）

直近マージ 8 PR を横断でリアクション 0 走査（[[feedback_codex-review-window-too-narrow]]）。**取り残し 8 件（5 PR ぶん）**があり、全件に返信 + リアクションを付けて処理した。受け皿は 3 本で、**うち 2 本は同日中に着地**。

- **#4558 番組表の `next_on` に `Time` を手書きすると Redis キャッシュ往復で無効値になる（保留中）** — PR #4546 P1 / #4548 P2。**素の Ruby で再現済み。**`load_from_yaml` が coerce 前の生ハッシュを `update_cache` に渡すため、Redis には `"2026-08-08 18:00:00 +0900"` が入る。**1 回目（キャッシュミス）だけ正しく、2 回目以降は無効値**になって VEVENT が黙って消える。⚠ **キャッシュ層を挟むと上流の正規化が静かに外れる**のは #4549（`base_uri` の相対解決）と同型。あわせて `format_date` の無条件 `getutc` が明示オフセット付きの値を 1 日ずらす件（PR #4546 P2、`2026-08-08 00:30:00 +09:00` → 08-07）と、まとめコピーの見出しが `2026-02-31 (火)` と存在しない日付に曜日を付ける件（PR #4548 P2）も同 Issue へ
  - ⚠ **本番が実際に踏んでいるかは未確認**（VPN が繋がらず `var/program.yaml` を見られなかった）。ユーザー判断で**着手を保留**している。修正自体は単体テストで閉じるので、本番確認を待たずに書ける
- **#4559 リリースゲートの穴 2 件（着地・PR #4561）** — PR #4555 P1 / P2。①同じシェルで両系を source すると `MASTODON_*` が残り、**Misskey のつもりで Mastodon を 2 回走らせたまま「両系緑」と記録できる**（選択ルールは「手順（Misskey）」節にあるがゲートの節には無い）②omission 集計をパースできないと warning のまま success で、#4503 のラチェットが黙って無効化される
  - **選択ルール自体は変えていない。**`TestHarness#announce` が run の頭で `TestHarness: controller=... url=...` を stderr に出すようにし、**取り違えに気づける手段を足す**方向で直した。ゲートの判定基準にも「この行が狙った系と一致していること」を追加
  - 集計不能は `steps.test.outcome` で切り分けて fail closed。⚠ **テスト自体が落ちている run では追撃しない**（前段のステップが既に赤い）
- **#4560 `logger.warn` がマスキング層を通らない + `unresolved_enclosures` が伸び続ける（着地・PR #4562）** — PR #4551 P1 は**却下（👎）**。`Ginseng::Logger < Syslog::Logger` なので `warn` は存在し `NoMethodError` にはならない。ただし `Ginseng::Logger` が上書きしているのは **`info` と `error` だけ**で、`warn` は `create_message` を通らず **JSON 化もマスキング（#4511 / #4533）もされない**（4 箇所、うち 1 つは URL を載せる）
  - 直したのは ginseng-core 側（pooza/ginseng-core#499 → PR #500 / #501、**1.15.36**）。⚠ **呼び出し側を `info` に書き換えて回るのは対症療法**。severity は syslog の重要度として正当な使い分け
  - ⚠ **初版（#500）は `message` を必須引数にしていて、ブロック形式 `logger.warn {expensive}` を `ArgumentError` で殺していた**（Codex P2）。#501 で省略可能引数 + ブロックへ戻し、severity 無効時はブロックを評価しない形に是正。**マージ直後に Codex が指摘 → 同セッションで是正**の流れが機能した例
  - PR #4550 P2 側は `RSS20FeedRenderer#render` を新設して 1 レンダーぶんにスコープ。⚠ **テストは `RSS20FeedRendererTest` に置かない**（DBMS 無しでケースごと omit され一度も走らない。#4549 で `absolute_uri` をクラスメソッドにしたのと同じ理由）。親の `initialize` を呼ばないスタブで別クラスに置いた

### 着地済み（2026-08-09）

- **#4503 test: アカウント依存のテストが CI・手元で 1 件も走っていない** — **CI で走らせる方向は採らず、harness 実走をリリースゲートとして正式化する形で決着**した。CI には SNS の実サーバーも Mastodon の Postgres も無く、`config['/mastodon/url']` は `https://ci.example.com` のダミーなので、アカウント依存テストは**構造的に**走らない。3 点で着地:
  - **報告の是正（済）**: pooza/ginseng-core#488 / #489 で `disable?` を omission 報告に。実測 **929 tests 中 313 件が omission**（それまでは pass に混ざっていた）
  - **可視化とラチェット**: CI がジョブサマリに集計行と omission 件数を出し、`.github/workflows/test.yml` の `omission_baseline` を超えたら落ちる。⚠ **test-unit は 313 件 omission でも `100% passed` と出す**ので、集計行を読まないと気づけない
  - **ゲートの明文化**: 通常リリース手順に「harness 実走（省略不可・両系 0 failures / 0 errors）」を追加。判定基準と切り分けは [test-harness.md](test-harness.md)「リリースゲートとしての実走」
- **#4508 chore: sinatra 4.2.1 / rack-protection 4.2.1 / tilt 2.8.0 へ更新** — PR #4556。pin はモロヘイヤ側でなく **`pooza/ginseng-web` の gemspec** にあったので、そちらを `~>` から `>=` へ緩めるのが前提作業だった（pooza/ginseng-web#116 / 1.3.46。CVE-2024-21510 の下限 4.1.0 は保つ）
  - ⚠ **起票時の前提が 1 つ違っていた。`mustermann 4.0.0` はこの更新では入らない**（sinatra 4.2.1 が `~>3.0` を要求する）。**メジャー跨ぎを含まない更新**だった
  - **#4503 のゲートの初適用。**Mastodon（v4.6.5）1001 tests / 0 failures / 0 errors / 152 omissions ＝基準値と完全一致、Misskey（2026.7.0）1004 tests / 3 failures（当時の #4492 の既知集合と完全一致）/ 0 errors / 139 omissions。新規の失敗ゼロ
  - 副産物: **ゲート文言「両系 0 failures」が #4492 のせいで満たせない**ことが露見した。直後に #4492 を解消したので例外は残っていない
- **#4492 test: Misskey harness で恒常的に落ちる 3 件を解消** — PR #4557。**3 件のうち 1 件は harness 側の実バグ**で pooza/chubo2#161 / #162 で直した。これで **`project_harness-zero-error-goal`（両系エラー 0）を達成**
  - ⚠ **`WebhookImageHandlerTest#test_handle_pre_webhook` は製品もテストも変更していない。**Misskey harness の `files` ボリュームが root 所有で、uid 991 の misskey が書けず drive アップロードが `EACCES` → 500 で全滅していた。**起票時の「Amazon の外部依存が原因」は誤り**（当該 URL は 200 を返していた）。harness が drive を一度も通していなかったので露見しなかった
  - `SNSServiceTest#test_access_token` — Misskey の `access_token` 行は MiAuth / OAuth の認可時にしか作られず、harness が発行するのは**ユーザー固有トークン**なのでテーブルは 0 行。honest omit に。⚠ **Mastodon は Doorkeeper のトークン行を持つので対象外**にし、素通しさせている
  - `WebhookTest#test_command` — omit ガードが HTML エラーページ前提だった。⚠ **Misskey harness は nginx を挟まない**ので Fastify が 404 の JSON 包絡を返し、ガードが素通りしていた
- **#4516 / #4552 test/bug: harness 実走で常態化していた失敗 5 件をテスト側から解消** — PR #4553。5 件とも product の退行ではなく**検証側の前提ズレ**だったので、テスト側に寄せて **1001 tests / 0 failures / 0 errors / 152 omissions（100% passed）** にした
  - `SNSServiceTest#test_info` — ⚠ **`metadata.maintainer` を出すのは Misskey だけ**。Mastodon はフォークの `pooza/mastodon` も `nodeName` / `nodeDescription` しか返さないので、**本番 3 台でも `maintainer_name` は nil**。harness 固有の欠落ではない（起票時の「harness に contact account を設定すれば直る」は誤り）。副次的に `MediaFeedRenderer` の RSS author は Mastodon で常に nil
  - `MediaFeedRendererTest#test_to_s` — omit ガードを `#fetch` の描画条件と同じ順に並べ直した。`media_catalog?` が false なら entries は空のまま返る（既定 OFF・#4343）。**harness では依然 `<item>` の描画が検証されない**ので、通したければ harness 側で `media_catalog` を有効にする必要がある（chubo2#64 の続き）
  - `ComposeTemplateContainerTest#test_write_reloads_user_config_inside_lock` — ⚠ **`Account#user_config` はメモ化される**。`TestCase#account` が返す同じインスタンスを渡すと、書き込みが成功していても最初に掴んだ空スナップショットを読む。読み直しは新しい account から行う
  - `AttachmentTest#test_catalog` — ⚠ **製品側は直さない**。`:page` の既定値補完は API 境界の `MediaCatalogQueryService#normalize` が持っており（`cursor` 指定時は付けない、も含む）、モデル側にも足すと補完が 2 箇所に分かれる。起票時の「製品側で揃える」推奨は撤回
  - `MediaMetadataStorageTest#test_push` — Amazon の実画像取得をやめ、`test/fixture/sample.jpg` を WebMock で返す。取得失敗時のネガティブキャッシュ（`{}`）が期待値と食い違って毎回ランダムに落ちていた

### 振り返り

**「塞いだつもりで開いていた」がこのリリースだけで 4 回出た。**#4534 の系列で 3 回（ロック TTL 超過 → 作品 ID 未照合 → 読み経路がロックの外）、#4524 で 2 回（短縮 URL の pinning 素通り・プロキシ経由の fail-open）。
いずれも**排他や検証を「入れた」直後**に見つかっている。**ロックや SSRF ガードを入れる変更は、入れた直後の追撃レビューまで込みで 1 セットと見る**、が実測で裏付いた。

**レビュー・harness・ステージングの 3 段が、それぞれ別のものを捕まえた。**5 観点レビューが赤 2 件（#4574 / #4575）、ステージング検証が #4573（本番で `related` 辞書 3 本が死んでいた既存事象）、harness が #4583 / #4584。**どれも他の段では出てこなかった。**

**⚠ この回でいちばん危なかったのは、コードでなく docs だった。**サブエージェントの黄 1 件を検証せずに api.md へ写し、**従うとデータがずれる手順**を書いた（Codex P1 で発覚・`20c872de` で是正）。赤 4 件は実コードと実測で裏を取ったのに、黄だから素通しした。**観点や深刻度で検証の手を緩めない。**

## リリース済み: 5.32.1（2026-08-08、ホットフィックス）

⚠ **適用したのはデルムリン丼（zugoga）だけ**（ユーザー判断・実害が出ているのがこのサーバーのみのため）。
shallu / gomander / sweep は 5.32.0 のままで、**本番のバージョンは意図的に不揃い**だった。**2026-08-12 の 5.33.0 で 4 台とも揃えて解消済み。**

- **#4549 カスタムフィードの相対 enclosure URL が解決されない** — 5.32.0 の直後に、zugoga の syslog へ
  `base_uri undefined` が**日 2 万行**積まれているのを見つけたのが端緒。追うと**ログノイズではなく機能不全**で、
  `dqdai-anime`（80 エントリ）の `<enclosure>` が **1 件しか出ていなかった**
  - 原因は、モロヘイヤ側の `RSS20FeedRenderer#fetch_image` が `MediaMetadataStorage`（base_uri を
    持たない別の `HTTP`）へ委譲したことで、基底クラスが `@http.base_uri = channel[:link]` で担っていた
    **相対 URL の解決だけが落ちていた**こと。⚠ **キャッシュ層を挟むと基底クラスの前提が静かに外れる**
  - `RSS20FeedRenderer.absolute_uri(value, base)` を新設。⚠ **クラスメソッドにしたのは意図的**で、
    インスタンスは SNS（DB）と Redis を掴むため、DBMS 未設定の環境ではテストがケースごと omit され
    **この判定が一度も走らない**（既存の `RSS20FeedRendererTest` がその状態）
  - 絶対化できなかった値は**エントリごとに出さず 1 サイクル 1 行**にまとめる（`feed enclosure url unresolved`）。
    愚直に出すと #4549 の再来になる
  - `MediaMetadataStorage#push` のネガティブキャッシュを `GatewayError` 限定から広げた。
    呼び出し元が 5 分おきに全エントリを舐め直すので、**空を置かない失敗は永久に再試行される**
- **本番適用（zugoga のみ）**: version 5.32.1 / health 200 / monit OK。適用後のサイクルで
  `base_uri undefined` が **79 → 0**、`<enclosure>` が **1 → 80**（全エントリ）になったことを実機で確認
- **残（この修正の外・スクリプトは git 管理外）**: `bin/dqdai-vjump.rb` が**エントリ 0 件**を返している
  （⚠ **スクレイパの故障と決めつけない**。「V ジャンプがダイ大を取り上げなくなっただけ」の可能性がユーザーの見立て。
  放送していた頃は動いていた）／`bin/dqdai-anime.rb` の記事リンクが `https://dq-dai.com/../news/...` と `/../` を含む

## リリース済み: 5.32.0（2026-08-08）

番組表の実用改善 2 件を主軸に、5.31.0 リリース前レビュー由来の受け皿 Issue から SSRF ハードニング・観測性・テスト信頼性の 4 件を足した回。
当初の土台テーマ（「テストが実際に走っていない」の解消 = #4503 → #4508）は**着手せず 5.33.0 へ送った**。

### 着地済み（2026-08-07）

番組表まわりの実用改善 2 件。**この実況の予定管理はこれまで Google カレンダーで行っていた**もので、`next_on` + `.ics` + tomato-shrieker が揃ってモロヘイヤ側へ寄せられる過程で見えてきた不足。

- **#4540 番組表の並び順を `next_on` → `start_time` に統一** — エディタ一覧・JSON API・まとめコピー・iCalendar の 4 面が別々の（または無指定の）順序だった。`Program.sort_key` を共通の比較規則として新設。⚠ **`Program#data` 自体は並べ替えない**（編集の read-modify-write が `var/program.yaml` の行順を書き換えるため、並べ替えは API のレスポンス経路にだけ入れる）。エディタ一覧の列順も `次回放送日` / `開始時刻` 先頭へ。まとめコピーは日付が変わる位置に `2026-08-08 (土)` の見出しを挟む（全件コピーして手で削る運用なので、削る境界が見えるほうが速い）
- **#4541 番組表エントリに説明欄を追加し `.ics` の `DESCRIPTION` として出力** — 実況の準備のための注意書きを書く欄。`DESCRIPTION` は RFC 5545 の標準プロパティで Google 独自ではなく、**tomato-shrieker の `IcalendarSource` が既に `event.description` を読んでいるため購読側は変更不要**。上限 1,000 文字（他の文字列フィールドの 200 文字とは別枠）。未設定なら `extra_tags` のハッシュタグ行、それも無ければ `DESCRIPTION` を出さない。⚠ **`.ics` は無認証で公開され投稿にも載る**ので内輪メモを置く欄ではない

### 着地済み（2026-08-08 の追加スコープ）

**「番組表だけでリリースするのはさすがに拙速」**（ユーザー、2026-08-08）を受けて、5.31.0 レビュー由来の受け皿 Issue から今日中に収まる 4 件を足した。

- **#4535 security: 短縮 URL 展開の各ホップが SSRF allowlist を通っていない** — `ShortenedURLHandler#resolve_redirects` は Location だけ見て自前で最大 8 ホップ追うが、各ホップのホストを検証していなかった。`rewritable?` が `t.co` を無条件で許すため、短縮 URL 1 本で内部エンドポイントへ GET を撃たせられる（ブラインド）。⚠ **`Ginseng::HTTP` の `host_validator` には寄せられない**（あちらはホップ追従まで肩代わりして最終レスポンスだけ返すので、展開先 URL が取れず機能自体が壊れる）。弾いた URL は **GET しないだけでなく展開結果にも採らない**（採ると投稿本文が内部 URL へ書き換わったまま連合に流れる）。あわせて番組表・読み辞書の HEAD プリフライトが allowlist 拒否まで「判定不能」として飲み `true` に倒れていたのを `RemoteHost.validate!` で是正
- **#4542 obs: ALT 編集 PUT の 404 を Sentry alert から外す** — `STATUS_UPDATE_SILENT_STATUSES = [401, 404]`。他エンドポイントも棚卸しした結果、`favourite` の 404 は 6 週で 1 件しかなく据え置き、**投稿本体（`POST /api/:version/statuses`）の 404 は抑止しない**（投稿が 404 で落ちるのは alert すべき異常）
- **#4537 の 1 と 4** — `PERMITTED_YAML_CLASSES` に `Time` を追加（`next_on: 2026-08-08 09:00:00` で番組表全体が読めなくなる footgun。⚠ **秒なしの `09:00` は Psych が String で返すので元から無害**だった）。`next_on` が過去へ落ちたエントリを `.ics` 生成時に `logger.warn`。残り（2/3/5/6）は Issue に残置
- **#4536 test: `disable_gate` の盲点** — `log` の呼び出し有無で判定していたため、`log` を呼ばず自分の例外も飲む `DecorationApplyWorker` はゲートを外しても緑だった。`ScriptError` 派生の tripwire（`rescue => e` に飲まれない）＋**`perform` の最初の実行文をソースで見る静的テスト**＋検査器自身の空振り検査を追加。ついでに `Worker.descendants` が読み込み済みクラスしか返さず**単独実行では 1 本しか列挙していなかった**のも是正

**今日は入れないと決めたもの**（再提案しない）: **#4534**（番組表の無ロック RMW・size:M。翌日の実況が使う書き込み経路そのものにロックを入れる変更で、二度押しは #4533 でクライアント側が塞いである）／**#4520**（`APIController` の 404 body・capsicum 可視の変更）／**#4524**（DNS リバインディング・`Ginseng::HTTP` 側）

### 5.31.0 からの持ち越し（決着済み）

- **Codex #4527 P2: `ClippingWorker#create_body` が上流の `GatewayError` を握り潰す** — **却下（👎、2026-08-07）**。事実関係は正しい（`uri.to_md` 由来の `GatewayError` はガードを通らず生 URL へ倒れる）が、**非対称なのは意図的**。戻り値は投稿本文なので、上流が落ちたら「リンクだけの投稿」を残すほうがよく、再 raise すると `retry: 3` を使い切って dead 送り＝投稿そのものが消える。#4480 の透過は返す相手（API クライアント）がいるリクエスト層の要求で、ワーカーには及ぼさない。ガード自体は死んでおらず、`create_status_uri` 由来（`uri` が nil）の経路で `GatewayError` の二重包絡を防いでいる。同じ指摘が再発しないよう[コード側にも理由を明記](../app/lib/mulukhiya/clipping_worker.rb)

### メンテナンス

- **bundle update** — sentry-ruby / sentry-sidekiq 6.7.0、temple 0.10.6。bundler-audit クリーン、Dependabot アラート 0

### ステージング検証・本番デプロイ

- **ステージング検証（省略不可）**: dev24 美食丼 / dev25 キュアスタ！ / dev26 デルムリン丼（Mastodon）/ dev27 ダイスキー（Misskey）全 4 台で version 5.32.0・health 200・WebUI 200・番組表エディタ 200 を確認。加えて **dev25 の実機で新経路を 2 つ実行確認**した — 短縮 URL の展開が正常系（t.co → YouTube）で通り `http://127.0.0.1:6379/` は `Rejected host` で弾かれること、`next_on` を過ぎたエントリが `.ics` から落ちて syslog に `program next_on expired` が出ること
- **本番デプロイ: 4 台完了**（2026-08-08、shallu / zugoga / gomander / sweep、全台 version 5.32.0 / health 200、FreeBSD 3 台は `yjit_enabled: true` と monit OK）。Ruby は 4 台とも 4.0.6 据え置きで `rbenv install` 不要。デプロイ後の syslog に**新しいエラー署名は出ていない**（既存の `base_uri undefined`〈zugoga・多発〉と GAS の HEAD 403 のみ）

### 振り返り

- **「番組表だけでは拙速」の判断が正しかった**。追加した 4 件のうち #4535 は pre-existing の SSRF で、#4523 の掃討で取り残していた最後の 1 本だった。レビュー由来の受け皿 Issue は溜めると腐るので、主軸が軽い回の埋め草として消化するのが噛み合う
- **⚠ zugoga の syslog に `base_uri undefined` が 13 時間で 12,720 行出ている**（本リリースとは無関係の既存事象）。Sentry には上がっていない（`e.log` 止まり）ので、Sentry の棚卸し（#4543）だけでは拾えない。syslog 側のノイズ棚卸しは別途必要

## リリース済み: 5.31.0（2026-08-07）

重篤な不具合の解消を主軸に、capsicum の後続タスクと番組表機能を束ねた回。
優先順は「**重篤な不具合 → capsicum の後続タスクがあるもの → 番組表関連**」で消化した。
依存する ginseng-core も 1.15.31 → 1.15.34 へ（pooza/ginseng-core#495 / #498）。

### 1. 重篤な不具合（主軸）

- **#4474 nginx が `X-Mulukhiya-Purpose` 付きの PUT を 405 で弾く** — 本番 3 台で capsicum からの ALT 編集が不通だった。2026-08-05 に本番 3 台 + ステージングで復旧。サンプル vhost（#4475）・docs（#4517）も着地
- **#4511 security/obs: listener が streaming URL をアクセストークン付きで平文ログに書く（size:M）** — ginseng-core 1.15.32 + `config/application.yaml` の `/logger/mask_query_params`（#4518）。**リリース前レビューで「Misskey はボディのキー `i` で渡す＝主たる載り場所が空いていた」ことが判明**し、`Controller::SCRUBBED_LOG_PARAMS` を追加（#4533）
- **#4506 並行性: `disable?` を持つ定期 worker 7 本が perform で短絡していない** — #4519。sidekiq-scheduler は `perform_async` を介さず `Sidekiq::Client.push` を直接叩くため gate を通らない
- **#4487 bug: トークン未設定のアカウントでも webhook URL が生成される（size:S）** — #4522、Codex P2（壊れた行で走査が止まる）を #4525 で追加是正
- **#4523 security: リモート取得の HEAD プリフライトが SSRF allowlist を通っていない** — #4528 + pooza/ginseng-core#495（1.15.33）。#4410 で GET は塞いだが、**その 1 行上の HEAD が素通り**していた。Codex レビューの取り残しから発見（[[feedback_codex-review-window-too-narrow]]）

インフラ側の対の課題として **pooza/chubo2#131**（pgbouncer の `max_client_conn` / `default_pool_size` が未管理・既定 100 のまま）がある。
2026-08-02 06:09 JST に `FeedUpdateWorker` が `no more connections allowed (max_client_conn)` で全滅した実績があり、**ニチアサ窓の約 2.5 時間前**だった。
モロヘイヤ側からはサブプロセス（`bin/*.rb` 19 本）の接続バーストが疑わしいので、chubo2 の調査と突き合わせる。

### 2. capsicum の後続タスク

- **#4491 docs/api.md に `POST /mulukhiya/api/status/tags` のレスポンス仕様を明記する** — #4521（capsicum#909 のブロック解除）。Codex P2（**他人の投稿は 404 ではなく 403**）を #4525 で追加是正
- **#4480 refactor: 上流エラー包絡を捨てず透過する（size:M）** — 第 1 層 pooza/ginseng-core#498（`GatewayError#response` / `#source_body`）+ 第 2・3 層 #4527。棚卸し 5 件すべて回収。**⚠ `APIController`（モロヘイヤ独自 API）の rescue は scope 外で未着手**なので Issue は open のまま
  - 🔴 **本リリース最大の破壊的変更**: ゲートウェイエラーの `error` の型が **Misskey ではオブジェクト、Mastodon では文字列**になる

### 3. 番組表関連

- **#4373 番組表エントリに「次回放送日」を持たせ iCalendar を正しい日に出す** — #4529。**仕様を起票時の `frequency` + `weekday` から `next_on`（次回放送日）1 フィールドへ変更した。**
  - ⚠ **曜日ルールは却下済み・再提案しない。** fail-open で、更新を忘れると**古い話数のまま毎週誤発火する**。価値が話数である以上それは鳴らないより悪い。`next_on` は fail-closed で黙り、エディタの警告バッジで気づける
  - デルムリン丼の公式再放送が終了し、durable な対象はキュアスタ！のウィークリー 1 枠。**この機能は実質キュアスタ！のためのもの**
  - `var/program.yaml` の YAML footgun 2 件（無クォート日付の `Psych::DisallowedClass`、`20:30` の 60 進数解釈）も同時に塗りつぶした
  - 詳細は MEMORY `project_program-ics-shelved`
- **#4484 番組表エディタの一覧表に「有効」トグルボタンを付ける（size:S）** — #4526

### リリース前 5 観点レビュー（2026-08-06 実施・是正済み）

**赤 4 件・是正は #4533。** `rake lint` 全緑、`rake test` 873 件 0 failures / 0 errors。

- **🔴 Misskey のアクセストークンが request ログに平文で残る** — `i` は Misskey が**ボディのキー**で渡すが、`/logger/mask_query_params` は URL のクエリにしか効かない。#4511 はクエリ側しか塞いでおらず、トークンの主たる載り場所が空いていた。**dev27 のログで実在を確認**。`Controller::SCRUBBED_LOG_PARAMS` に `i` / `access_token` を追加。⚠ **これを止めない限り、デプロイ後のログ掃除は掃除した端から再汚染される**
- **🔴 `docs/api.md` が #4480 / #4491 に追随していない 3 件** — ①ゲートウェイエラーの `error` が **Misskey ではオブジェクト、Mastodon では文字列**になる（5.31.0 最大の破壊的変更なのに未記載）②`favorites/create` の冪等丸めが `ALREADY_FAVORITED` 限定に変わった ③`/status/tags` は docs が「上流のステータス」なのに実装は常に 502 だった（実装を `source_status` へ揃えた）
- **不正な `next_on` の fail-closed 化** — `Date::Error` を握って**毎日扱い**へ倒れていた。曜日ルールを却下した理由がそのまま当たり、しかも毎日鳴る。エディタの stale 判定も素の文字列比較で、`2026-02-31` を「過去日（通知は止まっています）」と表示しながら実際は毎日発火していた（表示と挙動が真逆）。過去日と不正値を別バッジに分離
- **番組表エディタの二度押し防止** — 「次回」の二度押しは話数 +2・`next_on` +14 日で**その週の VEVENT が消える**。送信中は ＋ / トグル / 削除を `disabled` に

黄・緑の送り先: **#4534**（番組表書き込みの無ロック RMW・サーバー側ロック）/ **#4535**（`ShortenedURLHandler` の SSRF、pre-existing・#4523 と同型）/ **#4536**（`disable_gate` テストの盲点）/ **#4537**（緑まとめ）。

### Codex レビューの棚卸し（2026-08-07）

直近 15 PR を横断でリアクション 0 走査（[[feedback_codex-review-window-too-narrow]]）。取り残し 4 件のうち 3 件を処理済み。

- **#4527 P1 / #4528 P1（`Gemfile.lock` が ginseng-core 1.15.32 のまま）** — lock は既に **1.15.34** なので解消済み。👍 を付けて処理済みに
- **#4538 P2（`toLocaleDateString('en-CA')` が ISO を保証しない）** — #4539 で是正。`M/D/YYYY` へ落ちると `isStaleNextOn` の字句比較が逆転し、未来日を「過去日」と誤表示する（`2027-01-01` < `8/6/2026`）。`Intl.DateTimeFormat#formatToParts` で明示的に組む
- **#4527 P2（`ClippingWorker#create_body` が上流の `GatewayError` を握り潰す）** — **2026-08-07 に却下（👎）**。詳細は 5.32.0 節

### ステージング検証（省略不可・2 回実施）

**1 回目（2026-08-06）**: dev24-27 全 4 台で develop=5.31.0・health 200・外部 HTTPS 200。実機で機械的に潰した項目:

- **#4373** — dev25 で `RACK_ENV=production` 実行し、`next_on` 未設定＝当日 20:00 / 未来日＝その日 / **過去日＝出力されない**を確認
- **#4480** — dev27 で `favorites/create` に不正 noteId → **`{"error":{"code":"NO_SUCH_NOTE",...}}` が 400 で透過**。同じ経路で **#4381 の過剰な丸めが直っている**ことも確認（以前は 200 + `{}` で成功と偽っていた）
- **#4511** — dev24-27 のログに生トークン 0 件
- **#4487** — dev25 で `Webhook.all` が全て `available?`、nil / 空白トークンを `ConfigError` で拒否

**2 回目（2026-08-07・レビュー修正 #4533 / #4539 込み）**: 1 回目はレビュー前の develop に対するものなので代わりにならない。4 台を `51d96f47` へ更新し、sidekiq → puma → listener の順に再起動（`Gemfile` 無差分のため再 bundle 不要）。

- 4 台とも health 200・version 5.31.0・外部 HTTPS 200
- **#4511 の再確認** — 4 台とも生トークン 0 件。listener は `?access_token=[FILTERED]`、request ログは `params: {"access_token":"[FILTERED]"}`。**dev27 で `/api/notes/create` を実投稿し、ボディの `i` が `"i":"[FILTERED]"` になることを確認**（レビューで見つけた赤の実機実証）
- **#4539** — dev25 の `/mulukhiya/app/program` が 200 で、`formatToParts` を含む新 JS が配信されている
- ⚠ dev27 は `yjit_available: false` のまま（既知・pooza/chubo2#123）

### 本番デプロイ（2026-08-07・4 台完了）

shallu / zugoga / sweep / gomander、全台 version 5.31.0 / health 200 / `yjit_enabled: true` / 外部 HTTPS で version 確認済み。monit も 3 台とも OK に復帰。Ruby は 4 台とも 4.0.6 で据え置き（`rbenv install` 不要）。

**#4511 のログ掃除も同日に完了。**デプロイで書き足しが止まったことを確認したうえで、残っていた生トークンを `[FILTERED]` へ置換した。

| ホスト | 掃除前 | 掃除後 |
| --- | --- | --- |
| shallu | 5 箇所（live） | 0 |
| zugoga | 2 箇所（live） | 0 |
| gomander | 3 箇所（live + `.0.gz`） | 0 |
| **sweep** | **386 箇所（live + `.1`〜`.7.gz`）** | 0 |

### 振り返り

**sweep の 386 箇所は「掃除済み」と思っていたものが残っていた**。2026-08-05 の #4511 掃除は listener の `access_token=` を対象にしており、**Misskey が使う `"i":"` は 3 台の Mastodon には存在しないパターン**だったので、ダイスキーだけ桁違いに残っていた。しかもその中身は**利用者本人のトークン**（`/api/notes/reactions/create` の body）で、エージェントのボットトークンより深刻だった。MEMORY `project_log-credential-exposure` が「`access_token=` だけで grep しない」と警告していた通りのことが、警告を書いた本人の掃除でもう一度起きている。

**リリース前レビューがこれを捕まえた**。`i` がボディで来るという指摘（🔴）が無ければ、デプロイ後の掃除は「掃除した端から再汚染される」状態で回っていた。ステージング検証が本番停止級を捕まえた 5.30.0 の #4509 と合わせて、**レビュー → ステージング → 本番の 3 段が 2 リリース続けて実際に仕事をしている**。

## リリース済み: 5.30.0（2026-08-02）

性能・観測性・セキュリティのハードニング回。新機能の追加はない。**主軸 #4464 のゴール（ニチアサ実況の数秒をハンドラ単位で説明できる状態）を達成し、その実測から出た修正をまとめて出荷した**回でもある。

- **#4464 perf: pre_toot ハンドラの所要時間を計装する** — 閾値超のイベントだけ 1 行 JSON。既定 OFF（`/profile/handler/enable`）。08-02 の実況で lbock 07-26 と突き合わせ、1 秒超 119 件(89%)→79 件(61%)・p50 4.8s→1.1s を確認（詳細は下記「投稿レイテンシ調査の記録」節）
- **#4481 / #4490 perf: 出荷設定からホスト名 `localhost` を排除** — Ruby 3.4+ の HEv2 により `/etc/hosts` に `::1 localhost` を持たないホストでは 1 接続 305ms。Redis DSN 3 箇所と nginx サンプルの `proxy_pass` 13 箇所を `127.0.0.1` 化。nginx 側は「暗黙 upstream 2 ピア → 負荷時に無条件 502」も同時に塞ぐ
- **#4494 / #4482 perf: タグハンドラの重複評価と辞書の重複構築を削る** — `result.push(addition_tags:)` の短縮記法がメソッド呼び出しになる副作用で 1 投稿 3 回評価。`TaggingDictionary`（Redis GET + Marshal・725KB）は 1 投稿で 6 回構築されていた
- **#4466 obs: `/health` に Ruby ランタイム情報（version / YJIT）** — YJIT は Rust の無い環境でビルド時に黙って外れる。既定では NG にせず `/runtime/require_yjit` で opt-in
- **#4461 obs/並行性: 5.29.0 レビュー黄まとめ 4 件** — 保存の二重 alert 解消（`UserConfig#update!` 新設）、StartupNotificationWorker の rescue デッドマン化、compose RMW の fresh read 強制、ロック TTL 10s→30s
- **#4410 security: リダイレクト経由 SSRF を per-hop ホスト検証で塞ぐ** — 初段だけ検証しても HTTParty がリダイレクトを追うため無意味だった。追従を切ると GAS（番組表・読み辞書の実体）が壊れるので、ginseng-core 1.15.29 に `host_validator` を入れて各ホップを検証。検証は再送処理の外
- **#4483 fix: 番組表エディタの ✔ が表示されない** — 素の U+2714 が Linux の絵文字フォント環境で描画されない。Font Awesome へ置換。⚠ **Issue に書かれていた flex-shrink 説を検証せずに実装して外した**（MEMORY `feedback_verify-before-claiming-fixed`）
- **#4509 fix: `RACK_ENV=production` で起動不能** — `json-schema` を Gemfile に書いておらず `Bundler.require` の対象外。ginseng-core 1.15.31 で `Environment.type` が ENV を先に見るようになり、`Ginseng::Config` の autoload 副作用が消えて顕在化。**ステージング検証で捕捉**
- **ginseng-\* の open Issue 6 件を全消化** — core 1.15.31（`Logger#mask` の破壊的変更・`Environment.type` の ENV 無視・`RBENV_VERSION` の引き継ぎ）/ fediverse 1.8.26（nodeinfo の contact_account nil・numeric_ap_id の publicize）/ redis 2.0.5（`create_key` の破壊的変更）。Ruby 4 の frozen string で落ちる `String#nokogiri`・`URI.normalize_component` も是正
- **テスト実行状況の可視化** — ginseng-core #488 で `disable?` のケースを pass ではなく omission として集計。**822 件中 304 件（37%）が実際には実行されていない**ことが判明（#4503）
- **リリース前 5観点レビュー** — 真の赤 0。赤近い黄 2 件（StartupNotificationWorker の `disable?` 未短絡・保存失敗メッセージへの例外クラス名混入）をインライン是正。残りは #4506 / #4508 / #4511 として 5.31.0 へ
- **ステージング検証（省略不可）**: dev24-27 全 4 台で 5.30.0・health 200・WebUI 200 を確認。さらに **#4461 の RMW / ロックを dev24 の実 DB + Redis で 9 項目検証**（この範囲は単体テストが実行されていないため実機で担保）
- **本番デプロイ: 4 台完了**（2026-08-02、zugoga / shallu / sweep / gomander、全台 version 5.30.0 / health 200 / `yjit_enabled: true`）。あわせて **Postgres DSN の `localhost` を `127.0.0.1` 化**、**`/runtime/require_yjit: true` を全台に投入**、**gomander を `develop` 運用から `main` へ戻した**（lbock→gomander 移行の残件を解消）

### 振り返り

**ステージング検証が本番停止級のバグを捕まえた 2 例目**。#4509 は `rake test` 822 件も CI も緑のまま通過していた（どちらも `RACK_ENV` を立てないため）。1 例目は 5.28.0 の省略障害（MEMORY `project_5280-staging-skip-postmortem`）で、あちらは「省略したから起きた」、今回は「実施したから防げた」。

**「守れているつもりの緑」を 2 つ潰した**。ひとつは #4503（822 件中 304 件が未実行なのに 100% passed と出ていた）。もうひとつは #4410 の作業中に既存テストが 1 件落ちた件で、これは **SSRF ガードが正しく効いた結果**だった（`https://dic.test/` は解決できず fail-closed）。差し替えを恒久化すると以後のテストでガードが効かなくなるため、当該テストだけ `ensure` で復元する形にした。

**⚠ `require_yjit: true` は monit と組み合わさると再起動ループになる**。monit は `/mulukhiya/api/health` の 200 を 3 サイクル監視し、失敗すると 3 サービスを再起動する。YJIT 欠落は再起動で直らないため、Rust 無しで Ruby を作り直した瞬間にループへ入る。全台 YJIT 有効を確認したうえで投入している。

## リリース済み: 5.29.0（2026-07-18）

投稿テンプレート（定形投稿）per-user CRUD API を主軸に、fedi-test-harness のテスト信頼性向上と本番で沈黙していた実バグ1件の修正を束ねた回。**5.28.0 で省略したステージング検証を Proxmox ステージング dev24-27 で全台実施できた最初のリリース**（前回の教訓 `project_5280-staging-skip-postmortem` を実運用で解消）。

- **#4457 feat: 投稿テンプレート（定形投稿）per-user CRUD API** — capsicum の投稿テンプレート（pooza/capsicum#767）の端末またぎ共有のため `GET/POST/PUT/DELETE /mulukhiya/api/compose/templates[/:id]` を新設。保存先は user_config（per-user Redis）、id サーバー採番 UUID・件数上限50・書き込み後 read-back で永続化検証（「保存したのに消えた」検知＝専用エンドポイントの主目的）。多端末同時書き込みの lost update は `ComposeTemplateLockStorage` の per-account ロックで直列化（保持中 409、Codex P2 / #4460）。フィールドは id/name/body/cw の 4 つ（scope/position は持たない）。`features.compose_templates` 露出。
- **#4448 fix: StartupNotificationWorker のヒステリシス通知が本番沈黙** — `bump_ng_count` の `redis.incr` が `Mulukhiya::Redis` 未実装で NoMethodError、ヘルス NG 時の再通知が沈黙していたのを ginseng-redis 2.0.4（`Service#incr` 追加）で復旧。harness が炙り出した実バグで 5.29.0 唯一の運用影響修正
- **#4447 test: fedi-test-harness で Mastodon/Misskey 両系エラー0** — stale/DB依存の是正、構造的未提供の honest omit、`harness?` シグナルで omit をゲート（非 harness では実退行を検出）、GroupTag community-map キャッシュのテスト間汚染解消。0 failures/0 errors baseline、残 omission は chubo2#63/#64 で追跡
- **リリース前 5観点レビュー** — 真の赤は CI lint（rubocop 5件）のみで是正。docs/api.md への compose エンドポイント追従・`GET /compose/templates` の alert 対称化・bundler-audit（loofah 2.25.2 / rails-html-sanitizer 1.7.1）をインライン同梱。残る黄（save 二重 alert・worker deadman・compose RMW の user_config メモ化 fresh-read・lock TTL）は #4461 へ送り
- **bundle update** — json 2.21.1 / oauth2 2.0.25 / parser 3.3.12.0 / fugit 1.13.0 等のルーチン更新（bundler-audit クリーン、Dependabot 0）
- **ステージング検証（省略不可・復活）**: dev24 美食丼 / dev25 キュアスタ！ / dev26 デルムリン丼（Mastodon）/ dev27 ダイスキー（Misskey）全4台で develop=5.29.0・health 200・`compose_templates:true` を確認。旧 dev04/15/22/23 は退役済み（現行構成は chubo2 `docs/infra-note.md`「ステージング」節が正）
- **本番デプロイ: 4 台完了**（2026-07-18、shallu / zugoga / lbock / sweep、全台 version 5.29.0 / health 200 / `compose_templates:true`）

## リリース済み: 5.28.1（2026-07-09、ホットフィックス）

5.28.0 本番適用後に判明した設立日まわりの是正ホットフィックス。**5.28.0 でステージング検証を省略（再構築中で使えず）したため本番で顕在化した**教訓つき（詳細は MEMORY `project_5280-staging-skip-postmortem`）。

- **fix: founded_at fallback の 1 日ズレ** — 5.28.0 の #4437（Codex P2）で入れた `created_at.strftime('...GMT')→getlocal` が、Sequel が既に zone 付き（実測 +0900）で返す created_at を二重シフトし設立日が翌日化していた（美食丼 2017-04-20 ← 実際 2017-04-19）。`account.created_at.getlocal` へ是正
- **fix: 未クォート日付での起動クラッシュ（footgun）** — ginseng-core 1.15.27 で Config の YAML ロードに `permitted_classes: [Date, Time, DateTime]` を許可。`founded_on: 2021-03-14` をクォート無しで書いても `Psych::DisallowedClass` で落ちない（従来はクォート必須）。delmulin/daisskey/lbock で実害が出ていた
- **ops: 誤設定 GitHub webhook 4 件削除** — GitHub 生イベントを mulukhiya の Slack 形式 webhook 受け口へ送っていた hook（ginseng-core/ginseng-fediverse/ginseng-web/cure-api）が全て 422 を返し美食丼で「webhook エラー連発」に見えていた。mulukhiya 無関係のため hook 削除で解消
- **本番デプロイ: 4 台完了**（2026-07-09、shallu / zugoga / lbock / sweep、全台 version 5.28.1 / health 200。美食丼 founded_at が 2017-04-19 に是正、各台 founded_at/preopened_at 確認済み）

## リリース済み: 5.28.0（2026-07-08）

capsicum 開発を実ブロックしていた `/about`・API 表層の急ぎ小物を束ねた快速リリース。#4393 media_catalog sub-second 化（size:L）は 5.29.0 の単独テーマへ分離。

- **#4430 feat: 読み付き単語辞書一括取得 `GET /word/all`** — capsicum 投稿サジェスト最適化（pooza/capsicum#687）。ETag/If-None-Match + digest フォールバック
- **#4433 feat: /about features に `annict_review` capability 露出** — #4342 未デプロイ台での review 投稿 404 を capsicum が feature-gate 可能に（pooza/capsicum#677）
- **#4434 feat: /about に `founded_at`（正式オープン日）+ `preopened_at`（プレ公開日）追加** — config `/founded_on`・`/preopened_on` 優先、founded_at は未設定時に最古ローカルアカウント作成日で近似（pooza/capsicum#818）
- **#4420 concurrency: sw_subscription 集約の race を決定化＋トランザクション化** — `order(:id)` 決定化＋`SELECT ... FOR UPDATE` 先取りロック。register↔unregister ABBA デッドロック・無変更 canonical ロック漏れも解消
- **#4423 test: AnnictReviewLockStorageTest フレーキー解消** — record_conflict 計上テストの minute_bucket 境界を Timecop.freeze で決定化
- **#4429 chore: nokogiri 1.19.4** — Dependabot 8 alert 解消
- **リリース前 5 観点レビュー / Codex 対応** — 真の赤 0。並行性 🟡（ABBA デッドロック #4441）、観測性 🟢（config 日付 typo 可視化）、Codex P2 3 件（TZ・FOR UPDATE・api.md #4443）を同梱。既存 `invalidate_sw_subscription_cache` の alert→log は #4442 へ繰越
- **本番デプロイ: 4 台**（2026-07-08、staging 検証省略のまま出したため上記 5.28.1 の是正が必要になった）

## リリース済み: 5.27.0（2026-06-19）

capsicum ナウプレ連携の「URL を自前で返せる経路」を拡張した回。Spotify user-level OAuth + currently-playing API (#4337) と URL→メタ逆引き `/nowplaying/resolve-url` (#4415) を新設。あわせて Misskey プッシュ購読の重複蓄積修正 (#4408)、5.26.0 リリース前レビュー繰越 (#4405)、本リリース前 5観点レビュー由来のログ scrub (#4418)。

- **#4337 feat: Spotify user-level OAuth + currently-playing API** — `GET /spotify/oauth_uri`・`POST /spotify/auth`・`DELETE /spotify/auth`・`GET /spotify/currently_playing` 新設。Authorization Code Flow で per-user トークンを UserConfig（Redis・暗号化）保管し失効/401 時に自動 refresh。client_secret は capsicum に置かずサーバー保持。`features.spotify_enabled`（サーバーゲート）/`spotify_linked`（ユーザー単位）露出。3 エンドポイント（#4382 resolve / currently_playing / #4415 resolve-url）を統一レスポンス形で設計。**ただし Spotify クォータ規約により capsicum #570 が塩漬けのため `user_oauth_enabled` は既定 OFF・全台 OFF で出荷**（連携導線は自動非表示、コード/config 構造は将来復活用に残置）。capsicum #465/#570 連携
- **#4415 feat: ナウプレ resolve-by-URL `POST /mulukhiya/api/nowplaying/resolve-url`** — 共有 URL→メタ（#4382 の title→URL の逆方向）。host 振り分け（Spotify/Apple Music）で `{url, provider, normalized:{title,artist,album}}` or `{url:nil}`。`features.nowplaying_url_resolver` 露出。ユーザー URL を直接 fetch せず ID 抽出のみで固定 API を叩く SSRF-safe 設計。capsicum #729 連携
- **#4408 fix: sw/register の重複 subscription 蓄積を修正** — dedup を `(userId, endpoint)` 単位にし、鍵ローテで残った既存重複行を 1 行へ集約
- **#4405 5.26.0 リリース前 5観点レビュー繰越（黄・緑まとめ）** — 公開 `/word/suggest` の cold-cache 同期 fetch を非同期化、`PronunciationDictionaryUpdateWorker` の size ログを `update` 戻り値から取り無限 enqueue を防止（Codex P1）、体裁修正
- **本リリース前 5観点レビュー赤近い黄インライン (#4418)** — OAuth 認可コード（`code`）が info ログに平文記録されていたのを scrub 対象に追加（`POST /spotify/auth`・既存 `POST /annict/auth` 共通改善）
- **bundle update** — bundler-audit クリーン、Dependabot 0
- ステージング: dev04（FreeBSD・美食丼）/ dev23（Misskey・ダイスキー）で develop=5.27.0 を確認（dev15/dev22 はメンテ外につき対象外）
- **本番デプロイ: 4 台完了**（2026-06-19、shallu / zugoga / lbock / sweep、全台 version 5.27.0 / health 200 全コンポーネント OK）

### 振り返り

**期間**: 5.26.0 リリース 2026-06-09 → 5.27.0 リリース・本番デプロイ 2026-06-19（10 日間）。

**消化**: 5.27.0 マイルストーン Issue 全消化（#4337/#4415/#4408/#4405/#4418 + #4417 ステージング config 戻し）。

**5観点レビュー仕分け**: 真の赤 1 件（Spotify token refresh の同時実行ロストアップデート）だが、**本機能が `user_oauth_enabled:false` で全台 OFF＝ライブ露出ゼロ**のため非ブロックと判断。同 `refresh!` 上の黄群（auth/oauth_uri/delete の alert→log 対称化、Spotify HTTP timeout 明示）と Codex P2（失効トークンクリア）をまとめて #4414（Spotify ハードニング、capsicum #570 復活と同時着手）へ繰越。赤近い黄 1 件（OAuth code ログ scrub）のみ #4418 でインライン同梱。別系統の黄（sw_subscription 集約の非トランザクション race）は #4420 へ。

**Codex 仕分け**: release PR #4412 に P2 1 件（refresh 失効時の stale トークンクリア）。機能 OFF のため #4414 へ集約し、返信 + リアクション付与済み。

## リリース済み: 5.26.0（2026-06-09）

ナウプレ enrich プロキシ (#4382) と読み付き単語サジェスト API (#4397) の新設を主軸に、capsicum 連携（投稿サジェスト・ナウプレ共有 URL 解決）の土台を整えた回。あわせて Program の ProgramFetcher 分割 (#4347)、5.25.0 レビュー送り (#4394) の構造改善、本リリース前 5観点レビュー由来のログ/アラート整備を含む。

- **#4382 feat: ナウプレ enrich プロキシ `POST /mulukhiya/api/nowplaying/resolve`** — Bearer 必須。構造化メタ（title/artist/album）→ Spotify/iTunes 検索 → 共有可能 URL 解決の読み取り専用 enrich。プロバイダ優先 `prefer`（capsicum トグル）> `source_app_name` ヒント > サーバー既定 `/nowplaying/resolve/default_provider`（既定 apple_music、フォールバック許可）。`features.nowplaying_resolver` 露出、整形は capsicum 側でモロヘイヤはステートレス。未使用の旧系統①（`itunes_nowplaying`/`spotify_nowplaying`）を削除し検索ロジックを resolver へ集約（capsicum #466/#484/#668/#570 連携）
- **#4397 feat: 読み付き単語サジェスト API `GET /mulukhiya/api/word/suggest`** — capsicum #614 投稿サジェスト連携。`PronunciationDictionary` が GAS の pron.json を Redis キャッシュし、読み（ひらがな→カタカナ正規化はモロヘイヤ側で吸収）前方一致 → 表層前方一致 → 部分一致でランク付け、同ランクは五十音順タイブレーク（#4403）。`features.word_suggest` を `/word_suggest/urls` 設定有無で `DynamicFeatures::REGISTRY` から動的導出。本体 API #4398、HEAD 非対応ホスト（GAS）の content-length 事前チェック 403 ログ抑止 #4400
- **#4347 refactor: Program クラスを ProgramFetcher へ分割** — fetch/キャッシュ責務を切り出し、rubocop Metrics/ClassLength disable 解除（5.25.0 から送り）
- **#4394 5.25.0 リリース前 5観点レビュー 5.26.0 送り（黄・緑まとめ）** — favorites 400 ログ、program.ics alert 昇格、harness の `test?` ガード、冪等ロック storage/rescue 重複の共通化（`AnnictIdempotencyLockStorage` 抽出）、request ログ本文 scrub、start_time 二段検証、slim 記法ゆれ、api.md 補記
- **本リリース前 5観点レビュー赤近い黄インライン (#4404/#4406)** — 公開 `/word/suggest` 由来の Sentry スパム抑止: `PronunciationDictionary` の Redis 読み/書き失敗（接続障害）を alert→log に倒し、破損（不正 JSON/非配列）のみ alert+invalidate に限定（read #4404 / write は Codex P2 を受け #4406 で対称化）。`nowplaying/resolve`・`word/suggest` のユーザー入力（曲名・検索語）ログ scrub 追加。残り黄・緑は #4405 で 5.27.0 送り
- **bundle update** — Gemfile.lock 変更なし（既に最新、bundler-audit クリーン、Dependabot 0）
- **運用向け設定変更**: word/suggest を有効化するサーバーは `config/local.yaml` に `/word_suggest/urls`（GAS pron.json）設定が必要。未設定なら `features.word_suggest=false` で無効（既定で無害）。`PronunciationDictionaryUpdateWorker` が 10 分毎更新
- ステージング: dev04（FreeBSD・美食丼）/ dev23（Misskey・ダイスキー）で develop=5.26.0 を確認（dev15/dev22 はメンテ外につき対象外）
- **本番デプロイ: 4 台完了**（2026-06-09、shallu / zugoga / lbock / sweep。辞書設定 `/word_suggest/urls`（GAS pron.json）を各サーバー `config/local.yaml` へ投入、全台 `features.word_suggest=true` / version 5.26.0 / health 200）

### 振り返り

**期間**: 5.25.0 リリース・本番デプロイ 2026-06-07 → 5.26.0 リリース 2026-06-09（2 日間）。

**消化**: 5.26.0 マイルストーン Issue 全消化（#4382/#4347/#4394/#4397）。

**5観点レビュー仕分け**: 真の赤 0 件。赤近い黄 2 系統（word/suggest の Redis 障害 Sentry スパム / 入力ログ scrub）をインライン (#4404)、Codex P2（save 側 write の alert スパム）を追い fix (#4406)、残り黄・緑（リダイレクト SSRF 非対称、cold-cache 同期 fetch、docs 表記揺れ・タイポ等）は #4405 にまとめて 5.27.0 送り。

**Codex 仕分け**: ドラフト解除した release PR #4396 に届く Codex レビューは 5観点と重複見込み。#4404 上の P2（Redis 全断時の write 側 alert スパム）は #4406 でインライン対応しリリースに同梱。

## リリース済み: 5.25.0（2026-06-07）

APIController 段階的リファクタの締め (#4285) + 5.23/5.24 レビュー送りの構造改善 + 番組表の iCalendar 出力・開始時刻欄 + Annict review API + 運用ログ整備 + 報告ベース修正を組み合わせた着地回。

- **#4287 feat: 番組表を iCalendar (.ics) 形式で出力** — `GET /mulukhiya/api/program.ics` 新設。tomato-shrieker IcalendarSource 購読想定で認証不要・livecure? ゲート。有効かつ妥当な start_time のエントリを単発イベント化。icalendar gem が SUMMARY 等を自動エスケープ
- **#4366 / #4372 feat: 番組表エディタに開始時刻 (start_time) 欄** — 24 時間制テキスト入力、保存時 `HH:MM` ゼロ埋め正規化。#4286 で見送った分の再実装、#4287 iCalendar の前提
- **#4342 feat: Annict review (作品全体感想) 投稿 API** — `POST /mulukhiya/api/annict/review`、createReview mutation 中継（searchWorks で数値 annictId → Relay node ID 解決、#4339 の前科を review 側で再発させない）。capsicum #592 連携。冪等ロック（Lua CAS、異常頻度の Sentry alert 昇格）を record API と同型実装
- **#4348 refactor: /about の features 動的合流を DynamicFeatures に集約**（5.23 レビュー送り、annict_linked / media_catalog / program_editable の集約）
- **#4285 refactor: PUT /scheduled_status/:id/tags を ScheduledStatusTagUpdater に移設** — #4233 段階的リファクタの 3 件目（最大、ロールバック含む）。ロードマップ完了
- **#4362 ops: Sidekiq 内部ログを syslog へ出し no-reader pipe 消失を防ぐ** — FreeBSD 3 台のログ消失を `Syslog::Logger` 切替 + stdio `/dev/null` reopen で解消（#4264 副次発見）
- **#4377 fix: CustomFeed が null/非配列を返すと FeedUpdateWorker クラッシュ** — RSS20FeedRenderer で防御し空配列フォールバック（Sentry MULUKHIYA-TOOT-PROXY-26 根治）
- **#4383 fix: Misskey favorites/create 冪等 400 パスの副作用非発火を明記・整合**（post_bookmark の PieFed ミラー等を冪等成功時に発火させない）
- **#4389 fix: TestHarness が DSN 上書き後に Postgres singleton を張り直す**（#4379 後続、stale 接続除去）
- **#4379 test: fedi-test-harness 接続情報の test config 注入導線**（DSN/info トークン自動配線、`config.reload` 跨ぎ保持）
- **#4360 test: ProgramTest の auto_update 順序依存修正**
- **リリース前 5観点レビュー赤近い黄インライン (#4395)** — annict record/review の rescue でユーザー入力起因の AuthError(403)/NotFoundError(404) まで Sentry alert していたのを log のみに抑止（反 alert-spam 方針）。廃止語「インスタンス」→「サーバー」整理。残り黄・緑は #4394 で 5.26.0 送り
- **bundle update** — Gemfile.lock 変更なし（既に最新、bundler-audit クリーン、Dependabot 0）
- ステージング: dev04（FreeBSD・美食丼）/ dev23（Misskey・ダイスキー）デプロイ済み（5.25.0 / health 全 OK / WebUI 200 / 新規 program.ics 200 text/calendar）
- **本番デプロイ: 4 台完了**（2026-06-07、zugoga / shallu / lbock / sweep、全台 version 5.25.0 / health 200 / 公開エンドポイント 200）。実況終了後に実施。本デプロイで Sentry MULUKHIYA-TOOT-PROXY-26 が解消
- **デプロイ時の教訓**（[chubo2 infra-history](https://github.com/pooza/chubo2) 参照）: 5.25.0 で `.ruby-version` が 4.0.5 に上がっており、未導入サーバー（今回 shallu）は `rbenv install 4.0.5` が前提。フレッシュ gemset での `bundle install` は rb_sysopen 一過性エラーが出ることがあり再実行で解消。SSH 越しは `bash -lc`（rbenv 読込）必須・サービス再起動は `</dev/null >/dev/null 2>&1` 必須・`bundle install` は省略不可

### 振り返り

**期間**: 5.24.0 リリース 2026-05-28 → 5.25.0 リリース・本番デプロイ 2026-06-07（10 日間）。

**消化**: 5.25.0 マイルストーン Issue 全消化（#4285/#4287/#4342/#4348/#4360/#4362/#4366/#4372/#4377/#4383/#4389 + #4379 関連サブ群）。当初計画の #4351 media_catalog 再有効化は 5.26.0 へ移動 — Gate 検証で partial index だけでは sub-second に届かず、前提として #4393（query 再構成/非正規化、size:L）が必要と判明しブロック。

**5観点レビュー仕分け**: 真の赤 0 件。赤近い黄 2 件（alert spam 抑止 / 廃止語）をインライン (#4395)、残り黄 4 + 緑 4（favorites 400 ログ、program.ics alert 昇格、harness の test? ガード、lock storage/rescue 重複の共通化、request ログ本文 scrub、start_time 二段検証、slim 記法ゆれ、api.md 補記）は #4394 にまとめて 5.26.0 送り。

**運用観察**: media_catalog 再有効化 (#4351) は zugoga 本番 EXPLAIN で partial index 単独では底値レイテンシが sub-second に届かず、query 再構成/非正規化 (#4393) を前提化。5.26.0 主軸候補に昇格。

## リリース済み: 5.24.0（2026-05-28）

5.23 レビュー送り消化 + 番組表エディタ拡張 + 報告ベース新規対応 + capsicum お知らせ通知連携を中心とする整理・小粒着地回。テーマ性は薄いが capsicum 側の機能解放に必要な API 改善（#4354 / #4355）と毎晩ルーチン補助（#4286 番組表まとめコピー）を組み合わせた。

- **#4272 feat: auto_update 有効時は番組表エディタを参照専用にする** — 書き込み 4 ルートが 409 Conflict を返し、WebUI 側は `features.program_editable` で編集 UI を出し分け
- **#4286 feat: 番組表エディタの有効エントリをまとめてクリップボードへコピー** — 毎朝の挨拶投稿運用支援。最小スコープ実装（`start_time` 欄追加は見送り、貼り付け後に手編集する運用）。Issue 本来スコープの開始時刻フィールド + iCalendar 出力 (#4287) は 5.25.0 送り
- **#4284 refactor: POST /status/tags を StatusTagAddService に移設** — #4233 段階的リファクタの 2 件目（26 行）
- **#4344 feat: status post の custom emoji shortcode 前後に ZWSP 自動挿入ハンドラを追加** — fedibird ユーザー報告起点。Mastodon target のみ介入。Codex P2 指摘で時刻形式 `12:34:56` 等の誤マッチを回避するため SHORTCODE_PATTERN を英字/`_` 始まりに限定
- **#4265 fix: メディアアップロードの 413 を Sentry alert 対象から外しユーザー向けメッセージへ変換** — `Ginseng::HTTP#upload` 経由の本家 413 (MAX_ATTACHMENT_FILE_SIZE 超過) をユーザー入力起因として扱い、Sentry MULUKHIYA-TOOT-PROXY-1T を抑止。本家 mastodon/misskey 両 controller に `handle_upload_gateway_error` ヘルパを追加
- **#4264 daemon 調査** — 本番 4 台に SSH 確認し production モード起動・stdio 状態・Environment.type すべて対応不要と判定してクローズ。副次発見の Sidekiq ログ消失 (FreeBSD 3 台で no-reader pipe へ書き込み) は #4362 として 5.25.0 送り
- **#4354 feat: features.announcement_push を /api/about で公開** — capsicum お知らせ通知連携。フラグ参照で push 配信 UI を出し分け
- **#4355 feat: GET /announcement/list を追加** — capsicum-relay (capsicum-relay#14) からの公開キャッシュ参照用、認証不要
- **#4345 fix: AnnictRecordLockStorage#release を compare-and-delete に変更** — TTL 跨ぎで他人ロックを誤削除しない、Lua CAS
- **#4346 feat: AnnictRecordLockStorage 冪等性ロックの異常頻度を Sentry alert に昇格** — 1 分 bucket / account_id 単位で `alert_threshold` (既定 10) 到達時に alert
- **#4349 refactor: /media disabled 応答を MediaCatalogDisabledRenderer に切り出し** — #4343 整理の継続
- **リリース前 5観点レビュー赤近い黄インライン対応** — EmojiSpacingHandler の `result.push(rewritten:)` が投稿本文 (DM 含む) を info ログへ流出させていたのを `inserted: count` メタ情報のみに圧縮。Program editor 4 ルートで `Ginseng::ConflictError` (409) が `e.alert` で Sentry alert spam を生んでいたのを ConflictError 限定で info ログ + alert 抑止する分岐に変更
- **リリース前 5観点レビュー docs 追記** — docs/api.md に `features.announcement_push` と `GET /announcement/list` を追記
- **5観点レビュー次リリース送り** — #4364 で黄 (episode_id alert payload, 暗黙 return 3 箇所, shortcode 単一文字コメント) + 緑 (EMPTY_PAYLOAD freeze, `lock&.` ノイズ, EVALSHA キャッシュ) をまとめて 5.25.0 へ
- **bundle update** — json 2.19.7
- 本番デプロイ: 4 台（zugoga / lbock / shallu / sweep）

### 振り返り

**期間**: 5.23.0 リリース 2026-05-23 → 5.24.0 リリース 2026-05-28（5 日間）。本リリース 8 PR + 5観点赤・黄インライン 1 コミット + bundle update + version bump。

**消化**: 11 Issue（番組表系 2 + capsicum 連携 2 + 5.23 レビュー送り 3 + 段階的リファクタ 1 + 調査 1 + 報告ベース 1 + 413 適正化 1）。#4287 / #4342 は 5.25.0 送り。

**主軸**: 当初「テーマレス回」と宣言、結果としては (1) 番組表エディタ系 (#4272/#4286)、(2) capsicum お知らせ通知連携 (#4354/#4355)、(3) ZWSP ハンドラ (#4344)、(4) 413 適正化 (#4265) の 4 系統が並列で着地。`pooza` 側の deploy 要求 (4354/4355) を起点に 5/28 中の短期リリースに向けて 1 セッション完結で残作業をすべて捌いた。

**5観点レビュー仕分け**: 真の赤なし。赤近い黄 2 件 (emoji_spacing 本文ログ流出 / Program editor ConflictError Sentry spam) を hotfix インライン、docs 追記 (announcement_push / announcement_list) もインライン、残り黄 3 件 + 緑 3 件は #4364 にまとめて 5.25.0 送り。

**Codex 仕分け**: PR #4356 (#4272) 上の P2 は #4360 として 5.25.0 送り。PR #4361 (#4344) 上の P2 (時刻形式誤マッチ) はインライン即修正してリアクション付与。

**運用観察**:

- `#4264` 調査で本番 FreeBSD 3 台の Sidekiq ログが no-reader pipe へ書き込まれ完全消失していることが判明。これまで Sentry の致命エラーしか観測できていなかった。#4362 で Mulukhiya::Logger (syslog) 経由へ切替検討
- PR ベース指定漏れ事故 — `gh pr create` が repo default (main) をベースに採用する仕様で、3 PR が main 起点でマージされ main / develop が diverge。merge commit で修復したが、次回以降 `gh pr create --base develop` の指定を徹底する必要

**反省**:

- `gh pr create --base develop` の指定漏れで意図しない main 起点マージが 3 件発生。CI が通っただけでマージしてしまったため気づくのが遅れた。PR 作成直後に `gh pr view <num> --json baseRefName` を確認するワークフローを徹底
- EmojiSpacingHandler の本文ログ流出は新ハンドラ開発時のテンプレ判断 (`result.push(text:)` で text の中身をどこまで残すか) の問題。今後新ハンドラを書く際は「Reporter に乗る値が info ログへ流れる」点を意識する

## リリース済み: 5.23.0（2026-05-23）

5.22 リリース前 5観点並列レビューの黄送り掃き出しと、本リリース前 5観点並列レビュー対応を主とする「整理回」。あわせて本番で観測された重 SQL 病理（2026-05-19 障害、底値レイテンシ 175 秒級）を受け、メディアカタログ機能を実験的扱いとしデフォルト無効化する運用判断を反映（#4343）。

- **#4343 feat: media_catalog をデフォルト無効化し disabled シグナルを返す** — `data.media_catalog` のデフォルトを `false` に反転（実験的機能扱い）。disabled 時の `/mulukhiya/api/media`・`/mulukhiya/feed/media` は **404 ではなく 503** + body `{"available": false, ...}` を返し、`/about` の `features.media_catalog` で discovery 可能にした。経緯と再開判断は [docs/media_catalog.md](media_catalog.md) を参照。capsicum 側 gate は [pooza/capsicum#606](https://github.com/pooza/capsicum/issues/606)
- **#4338 feat: features API に `annict_linked` を追加** — ユーザー単位の Annict 連携状態を `/about` の features に動的合流（capsicum 連携）
- **#4336 feat: 番組表エディタの各エントリにコピーボタン**（作品名・話数+サブタイトル、毎朝の挨拶投稿運用の手数削減、#4286 の代替最小実装）
- **#4331 feat: Addrinfo.getaddrinfo にタイムアウト** — Puma スレッド枯渇防止
- **#4330 feat: POST /annict/record に冪等性** — 重複 record 投稿を抑止
- **#4329 feat: AnnictService の GraphQL エラーをカテゴリ別 status code で返す**
- **#4318 feat: ProgramEntryContract のエラーメッセージにフィールド名を含める**
- **#4316 fix: Program#update_cache の rescue 整理と失敗文脈付与**
- **#4334 perf: RateLimitStorage を EVALSHA + NOSCRIPT フォールバックに移行**
- **#4328 perf: HTTP fetch のサイズ検証を Content-Length 事前判定に切替え**
- **#4335 refactor: MediaCatalogUpdateWorker の `cursor_pagination?` を Attachment 側に移譲**（#4343 の前提整理）
- **#4333 refactor: RemoteHost.public? の bare rescue を具体例外に絞る**
- **#4319 refactor: tagging_handler.rb / program.rb の暗黙 return を明示**
- **#4313 refactor: ProgramEntryUpdateContract の params 抽出順序整理**
- **#4314 docs: docs/api.md に ProgramEntryContract の上限値・null セマンティクスを補記**
- **#4280 docs: docs/api.md の表記揺れ修正**（インスタンス→サーバー）
- **#4332 wontfix クローズ** — SwSubscriptionContract allowed_hosts は allow-all デフォルトが妥当（endpoint がベンダー管理で allowlist 列挙不能、内部宛 SSRF は #4271 で対応済み、NOTE コメントに理由明記）
- **リリース前 5観点レビュー赤対応** — MediaCatalogUpdateWorker の scheduler 直叩き経路で `disable?` が効かない穴（sidekiq-scheduler が `Sidekiq::Client.push` を直接呼ぶため `Worker.perform_async` 側 gate を通らない）を `perform` 先頭ガード追加で封じ込め。docs 表記揺れ追加修正、`/feed/media` の disabled 時挙動を `docs/api.md` で明確化
- **リリース前 5観点レビュー黄インライン** — ConflictError 経路に info ログ、RateLimitStorage NoScriptError フォールバックに warn ログ、`/media`・`/feed/media` の disabled 応答にも構造化 info ログ、AnnictRecordLockStorage#ttl の memoize
- **5観点レビュー次リリース送り** — #4345（fix: AnnictRecordLockStorage release の compare-and-delete、5.24.0）、#4346（feat: alert しきい値）、#4347（refactor: Program 分割）、#4348（refactor: /about 動的合流フック化）、#4349（refactor: MediaCatalogDisabledRenderer 切り出し）。後者 4 件は未設定
- **Ruby 4.0.4 に更新**
- **bundle update**
- 本番デプロイ: 4 台（zugoga / lbock / shallu / sweep）

### 振り返り

**期間**: 5.22.1 リリース 2026-05-15 → 5.23.0 リリース 2026-05-23（8 日間）。本リリース 7 コミット（#4343 関連 + 5観点対応 + version bump）。

**消化**: 17 Issue（5.22 レビュー送り 8 件 + 番組表エディタ補助 1 件 + media_catalog #4343 + 諸 docs/refactor 7 件）。

**主軸**: #4343 が事実上の主軸として急遽組み込まれた。当初計画は「滞留した小粒の整理回」で主軸なしだったが、2026-05-19 障害（zugoga 等の DB プール枯渇で全サーバー投稿不可）と zugoga 本番ベースライン EXPLAIN で確証した 175 秒級病理を受け、当該機能の実験的扱い化に切替。本来の最適化 #4323（partial index `idx_mlkhy_statuses_local_catalog` 追加）は on-hold へ移動（ベースラインと candidate A は再開時の起点として残す）。

**5観点レビュー仕分け**: 真の赤 1 件（scheduler 経路）を hotfix インライン、黄 2 件と自明赤 7 件（docs 表記等）をまとめて対応、緑容易分 2 件もインライン。残り構造改善 5 件は #4345〜#4349 で次リリース送り。誤検知 2 件（AAAA 取得・`e.alert(**hash)` kwargs）は実証で覆して対応外とした。

**運用観察**:

- sidekiq-scheduler は `Sidekiq::Client.push` を直叩きするため、`Worker.perform_async` 側 gate は scheduler 経由では効かない（本リリースで判明）。今後 `disable?` を持つ worker は `perform` 先頭でも評価する必要がある
- 本番病理（重 SQL の DB プール枯渇）は本番規模特有で、ステージング dev04 等では再現不能（n_live_tup の桁が違う）。性能検証は本番で `EXPLAIN ANALYZE` を取る必要がある（#4323 で実証）

**反省**:

- #4343 で本番停止に駆け込んだが、scheduler 直叩き経路の穴を 5観点レビューが拾わなかったら本番で「local.yaml で false にしたつもりが止まっていない」が継続するところだった。並列レビューを規定どおり実施する価値を再確認

## リリース済み: 5.22.1（2026-05-15）

ホットフィックス。5.22.0 #4227 で追加した `POST /mulukhiya/api/annict/record` が、capsicum エピソードブラウザの送る数値 annictId をそのまま Annict GraphQL `createRecord(episodeId: ID!)` に渡しており、Annict が要求する Relay グローバルノード ID と不一致で `Invalid input` 失敗していた回帰を修正（dev04 ステージングで観測）。capsicum 側からの直接コミット（#4339）をリリース体裁に整えて出荷。

- **#4339 fix: Annict createRecord に数値 annictId を渡して Invalid input で失敗** — `AnnictService#create_record` が `episodeId: episode_id.to_s`（数値 annictId 文字列化）を渡していたのを、`searchEpisodes(annictIds:)`（新 `app/query/annict/resolve_episode.graphql`）で Relay ノード ID に解決してから mutation を呼ぶよう修正。capsicum 側の API 契約（`episode_id` は正の整数）は据え置き、解決はモロヘイヤ内部の責務に閉じる。#4227 実装時の取りこぼし。関連: pooza/capsicum#298
- **#4339 fix: Annict の auth/scope 失敗を AuthError(403) に正規化** — write スコープ不足トークンを Annict が HTTP 401/403 で返す経路・200+GraphQL `errors` で返す経路の双方を `Ginseng::AuthError`（403）に吸収し、capsicum へ「要（再）連携」を 403 一本で見せる。エピソード未解決時は `Ginseng::NotFoundError`（404）。`docs/api.md` の `POST /annict/record` エラー記述（403/404/422/502）を新セマンティクスに更新
- **リリース体裁整備** — capsicum 直コミットでは更新漏れだった `create_record` 系ユニットテストを新 2 段フロー（resolve_episode → createRecord）に追従させ、AuthError(403)・NotFoundError(404) 正規化のカバレッジを追加。rubocop 確認済み
- **bundle update** — ginseng-fediverse 1.8.24 / sidekiq 8.1.5 / jwt 3.2.0 / redis-client 0.29.0 / faraday 2.14.2 / dry-configurable 1.4.0 / rubocop 1.86.2
- 本番デプロイ: 4 台（zugoga / lbock / shallu / sweep）

## リリース済み: 5.22.0（2026-05-08）

番組表リニューアル フェーズ4（Annict 視聴記録・感想投稿 API）達成、5.21 リリース前 5観点並列レビュー黄送りの掃き出し、番組表エディタ品質強化、5.21.x ホットフィックス Codex 指摘対応、本リリース前 5観点並列レビュー赤・黄インライン対応。

- **#4227 feat: Annict 視聴記録・感想投稿 API の追加** — `POST /mulukhiya/api/annict/record` 新設、`createRecord` mutation 中継。capsicum エピソードブラウザ（pooza/capsicum#298 v1.26 ペア）からの感想投稿を可能にする。番組表リニューアル #4234 のフェーズ4 達成。OAuth scope を `[read, write]` に拡張、5.21.x までの既存ユーザーは再認可必須
- **#4322 perf: media_catalog 専用 Sidekiq Capsule に分離** — `default` キュー詰まり防止、concurrency 1。#4306 中期項目の 2 件目（5.21.2 の cursor 化に続く根治策）
- **#4271 feat: /sw/register SSRF allowlist に DNS 解決検証 / IDN 対策を追加** — `allowed_hosts` 空 = allow-all の運用は変わらず、追加でホスト名→IP 解決して private/loopback を弾く
- **#4279 feat: Program#fetch_remote にレスポンスサイズ・スキーマ検証** — 異常な巨大レスポンスや非 JSON で番組表が破壊される経路を塞ぐ
- **#4269 feat: logger.mask_fields に endpoint を追加** — Push 配信先 URL のログ漏れ対策
- **#4312 feat: ProgramEntryContract の source_url にスキーム検証** — `http(s)` 以外を弾く（XSS 緩和）
- **#4283 refactor: GET /media を MediaCatalogQueryService に移設** — #4233 段階的リファクタの 1 件目（24 行、最小）
- **#4325 fix: MediaCatalogUpdateWorker の cursor が Misskey の非ユニーク順序で添付欠落** — Misskey では cursor 無効化し OFFSET ページング維持。SQL の複合キー cursor 化は #4323 と合わせて将来検討
- **#4326 fix: Program#data の extra_tags 正規化を非 Hash entry でも安全にする**（5.21.1 PR #4321 への Codex P1）
- **#4327 fix: Program#fetch_remote 全 URL 失敗時に YAML 上書きを抑止**（本リリース前 5観点 Codex P1）
- **#4309 fix: APIController#token の Bearer 経路で復号後の nil/空チェック**
- **#4310 fix: AnnictService#enrich_episode の dup ガード**
- **#4311 fix: Handler#non_federated_payload? の真偽判定・key 判定正規化** — `localOnly` の string `"true"` や symbol/string キー両対応
- **#4315 fix: AnnictService#episodes 戻り値を nil/[] に統一**
- **#4317 fix: Controller#error の Sentry.capture_exception を rescue で防御**
- **#4277 fix: RateLimitStorage#increment の TTL 取り残しを Lua で防ぐ**
- **#4278 fix: 番組表エディタの重複キー登録を 409 Conflict** — ginseng-core v1.15.25 で ConflictError を追加、`Program#add_entry` を 422→409 に変更
- **#4308 chore: ProgramEntryContract の source_type/source_url を audit メタデータとして整理 / /program/urls 棚卸し**
- **リリース前 5観点レビュー赤 R1 R2 R3 + 昇格 Y9** — SidekiqDaemon.health の capsule 反映、refines.rb の Sentry capture rescue、docs/api.md の 401→403 訂正、AnnictService の非 Hash response 防御
- **黄 6 件インライン** — only_person 正規化を Contract 検証前に戻す / Sidekiq capsule の defensive default / Program#fetch_remote の per-URL rescue / RemoteHost.public? の rescue ログ / test の teardown leak 修正 / `/annict/record` の e.alert 昇格
- **5観点レビュー次リリース送り** — 黄 4 件・緑 4 件は #4328 #4329 #4330 #4331 #4332 #4333 #4334 #4335 で 5.23.0 / 5.24.0 / 未設定へ
- **bundle update**
- 本番デプロイ: 4 台（zugoga / lbock / shallu / sweep）

### 振り返り

**期間**: 5.21.0 リリース 2026-05-02 → 5.22.0 リリース 2026-05-08（6 日間）。期間中ホットフィックス 2 回（5.21.1 当日 / 5.21.2 4 日後）、本リリース 27 コミット。

**消化**: 17 Issue（S=11 / M=6 / L=0、重み 29）。予算 25 を +4 超過。

**主軸 2 件**:

- #4227 Annict 視聴記録・感想投稿 API → 番組表リニューアル #4234 全フェーズ完了。**capsicum v1.26（pooza/capsicum#298）に先行してモロヘイヤ側 API を着地できた** ため、capsicum 側はこちらの仕様を見ながら実装できた（毎晩のルーチンの最終ピース）
- #4322 media_catalog 専用 Sidekiq capsule 分離 → 5.21.2 cursor 化と合わせ、5.20.2 の `every: 30m` 暫定緩和を根治へ寄せた

**5観点レビュー仕分け**: 赤 4 件 / 黄 6 件をインライン、黄・緑 8 件は次リリース送り（#4328〜#4335）。Codex P1 1 件（#4327）もインライン。

**運用観察（chubo2 #36 系）**:

- delmulin_mulukhiya エイリアスは pooza 着地でリポジトリは `/home/mastodon` 配下。デプロイは delmulin_mastodon 経由が必要（SSH エイリアス間で着地ユーザーが食い違う運用）
- FreeBSD で sidekiq daemon が stdio を握って ssh セッションが抜けない → `</dev/null >/dev/null 2>&1` リダイレクトで回避。根治は #4264（5.23.0）

**反省**:

- 5.21.0 当日ホットフィックス #4320（番組表エディタ空フィールドで `extra_tags` 欠落）はステージング手動検証で踏めるはずの回帰だった。番組表エディタ系の手動シナリオを充実させる必要
- 5.22.0 重み 29 で予算 +4 超過。Codex / 5観点レビュー由来の小粒 Issue が積み上がる傾向は構造的で、5.23.0 の計画では主軸を据えず「整理回」として 24 重みに圧縮（#4286 #4287 等の番組表拡張は 5.24.0 へ繰越）、レビュー送り Issue を 1 リリースで吸収する方針に転換。番組表は #4336（最小実装、size:S）で日々運用の手数を先に削る

## リリース済み: 5.21.2（2026-05-04）

ホットフィックス。`MediaCatalogUpdateWorker` の DB クエリ劣化が 2026-05-01 zugoga (デルムリン丼) に続き 2026-05-04 shallu (美食丼) でも再発し、本番でユーザーログイン・連合受信が止まる事象が観測された問題への対処。

- **#4306 fix: MediaCatalogUpdateWorker を OFFSET → cursor ページングに切替** — `app/lib/mulukhiya/worker/media_catalog_update_worker.rb` の `pages.times` ループを cursor ベースに置換。SQL テンプレート (`app/query/mastodon/media_catalog.sql.erb`) は #4220 で既に cursor 分岐実装済みだったため、worker 側で `cursor:` を渡すだけの最小変更。OFFSET ページングの典型劣化（成功 10 秒 ⇄ 劣化 数百秒の二極化）が解消され、PostgreSQL を長時間専有して Mastodon Web (port 3000) の `POST /inbox` 等を 60 秒タイムアウトに追い込む経路が断たれる。中期項目（専用キュー分離 / index 見直し）は #4322 / #4323 として 5.22.0 / 5.23.0 へ分離

## リリース済み: 5.21.1（2026-05-02）

ホットフィックス。5.21.0 で番組表エディタの「追加タグ」を空にして保存すると `GET /api/program` のレスポンスから `extra_tags` フィールド自体が欠落し、Mastodon WebUI 側で番組表全体が表示されなくなる回帰を修正。

- **#4320 fix: GET /api/program のレスポンスで extra_tags を常に配列に正規化** — 5.21.0 #4282 で番組表エディタが空欄を `null` で送信するようになり、`Program#update_entry` が `nil` を「キー削除」として処理した結果、`extra_tags` が空のエントリで API レスポンスからフィールド自体が欠落していた。`Program#data` で読み出し時に `extra_tags` を必ず配列に正規化することで、ストレージ層の `null=削除` セマンティクスを維持しつつ API レスポンスを安定させる。既存エントリ（5.21.0 で `extra_tags` が消えたもの）にも遡及効果

## リリース済み: 5.21.0（2026-05-02）

番組表エディタ品質確保とリリース前 5観点並列レビュー赤対応。番組表リニューアル（#4234）のフェーズ3 #4237 はフェーズ2 #4236 のエディタ実装で実質達成済みと整理してクローズ、フェーズ4 #4227 を 5.22.0 主軸に組み込み。

- **#4270 feat: ProgramEntryContract に長さ・パターン制約を追加（DoS 緩和）** — `MAX_KEY_SIZE=64` / `MAX_TEXT_SIZE=200` / `MAX_TAGS=32` / `MAX_TAG_SIZE=64` / `KEY_FORMAT=/\A[A-Za-z0-9_-]+\z/`
- **#4274 feat: PUT /admin/program/entry/:key を真の部分更新できるようにする** — `ProgramEntryUpdateContract` を新設、`null` でキー削除セマンティクス
- **#4258 chore: APIController#token の params[:token] フォールバック完全廃止** — capsicum プリセットサーバー全台 5.18+ 確認済み（2026-04-22）。以降の認証は `Authorization: Bearer` のみ
- **#4267 fix: Sinatra error ハンドラが Ginseng::Error 以外で落ちて 500 が無ログになる問題の改善**
- **#4268 fix: 連合しない投稿（チャンネル / localOnly）でタグ付与系ハンドラがスキップされない** — `Handler#non_federated_payload?` を導入し `tagging_handler` / `default_tag_handler` で投稿前にスキップ
- **#4273 fix: Program#update_cache 失敗時に invalidate_cache でフェイルセーフ** — Redis 書き込み失敗時の YAML/Redis 乖離を防ぐ
- **#4275 fix: /program/works/:id/episodes の `url` を正しく返す** — `AnnictService#episodes` が空文字を返していた
- **#4282 fix: 番組表エディタで optional フィールドを空にしてもクリアできない** — フォーム保存時に空フィールドを `null` で送るよう修正、`ProgramEntryUpdateContract` の null セマンティクスと組み合わせて削除可能に
- **#4276 chore: ProgramEntryContract をホワイトリスト経由で抽出する** — `PARAMS_KEYS` 定数で許可キーを定義
- **リリース前レビュー赤対応** — Controller#error の非 Ginseng エラー経路（#4267 で導入）でクライアントレスポンスに `e.message` 生値を返していた問題を修正。レスポンス body を `'Internal Server Error'` 固定に、ログは `e.log(path: ...)` 経由で `/logger/mask_fields` 適用に統一
- **#4237 chore: フェーズ3 を B 案でクローズ** — フェーズ2 のエディタ実装が旧フローを上流から置き換える設計だったため、フェーズ3 のスコープは実質達成。残った掃除タスクは #4308 で 5.22.0 へ
- **bundle update** — minitest 6.0.6 / sequel 5.104.0
- **マイルストーン管理を重み予算ベース (size:S/M/L) に移行** — 5観点レビュー由来の小粒 Issue が大量発生して件数目安が機能しなくなったため、重み合計 20〜25 を目安に運用変更。docs/CLAUDE.md の「マイルストーン管理」節を更新
- **積み残し**: 5観点並列レビュー黄送り 11 件は #4309〜#4319 として 5.22.0 / 5.23.0 へ分配。ステージング乖離は [chubo2#36](https://github.com/pooza/chubo2/issues/36)
- 本番デプロイ: 4 台（zugoga / lbock / shallu / sweep）

## リリース済み: 5.20.2（2026-05-01）

ホットフィックス。`MediaCatalogUpdateWorker` の DB クエリ劣化で Sidekiq `default` キューが詰まり、ユーザー操作起点ジョブ（タグセットクリア通知ほか）が数十分遅延する事象に対する応急処置。

- **#4306 fix: media_catalog_update のスケジュール間隔を 3m → 30m に緩和** — OFFSET ベースクエリが 170〜200 秒に劣化、1 ジョブ完走 12〜16 分 × `every: 3m` 投入で concurrency=5 のスロットを使い切り、`default` キュー全体を塞いでいた。デルムリン丼本番（zugoga）で 6,749 件滞留・最古 25 時間前を観測。`UserTagInitializeWorker` の `at:` 経路（タグセットクリア通知）が想定 4 分→実 43 分遅延、`DecorationInitializeWorker` 等も同様に遅延。発生レートを抑える短期対処。cursor ページング切替・専用キュー分離など根治対応は #4306 で別途対応。関連: 真因が同じため #4302（cron 経路の遅延）/ #4303（タグセットクリア通知遅延報告）も解消見込み
- 本番デプロイは zugoga（デルムリン丼）のみ実施。他サーバ（shallu / lbock / sweep）は同症状の確認後に別途対応

## リリース済み: 5.20.1（2026-04-30）

ホットフィックス。Misskey ドライブのアップロード時に `folderId` がドロップされ、画像がユーザーの既定アップロード先フォルダに格納されない回帰を修正。

- **#4297 fix: Misskey ドライブのアップロードで folderId が無視され既定フォルダに入らない** — `MisskeyController#post '/api/drive/files/create'` が `params[:folderId]` を `sns.upload` に渡しておらず、Misskey 純正 WebUI 等が送出する `defaultUploadFolderId` がドロップされていた。本番 syslog で `folderId` 送出を実証。`folderId` を含めて転送するよう修正。ginseng-fediverse 1.8.23 で `MisskeyService#upload` 側でも `folderId` を受け付けるよう拡張済み（ダイスキー本番でりゅうがさん報告）
- **bundle update** — ginseng-fediverse 1.8.22 → 1.8.23
- 本番デプロイは Misskey 系のダイスキー本番のみ実施、ステージングは dev23 のみ実施（Mastodon 系には無関係なため）

ドライブ閲覧側（「ファイルが見えずフォルダのみ表示される」症状）は nginx で `/api/drive/files`、`/api/drive/folders` が本体直結のためモロヘイヤ無関係。Misskey 本体 / Linode Object Storage 側として別途調査。

## リリース済み: 5.20.0（2026-04-28）

番組表エディタ実装（フェーズ2）、/sw/register 強化、リリース前レビュー赤対応。

- **#4236 feat: 番組表エディタ（フェーズ2）の実装** — admin 限定 CRUD UI、Annict 検索連携で `series` / `subtitle` / `episode` / `annict_work_id` / `annict_episode_id` を自動補完。`var/program.yaml` を Single Source of Truth とする
- **#4256 feat: POST /mulukhiya/api/sw/register にレート制限を導入** — `RateLimitStorage` 新規追加、アカウント単位で window 内回数制限（5.19.0 リリース前レビュー R4 の送り）
- **#4259 feat: /sw/register に endpoint ホスト allowlist を追加** — `config['/sw/register/allowed_hosts']` で許可ホストを設定可能（空 = 無制限）（5.19.0 R3 の送り）
- **#4262 fix: register_sw_subscription の存在チェックから sendReadMessage を除外** — 5.19.0 Codex P2 の送り、冪等性
- **リリース前レビュー赤対応** — `/admin/program/entry` 4 ルートの `e.log` → `e.alert` 昇格、`Program#next_annict_episode` の独自 logger を `e.alert` に統一、`views/program.slim` 有効列の命名修正
- **bundle update** — nokogiri 1.19.3
- **積み残し**: 5 観点並列レビューの赤・黄を Issue 化（#4269〜#4280、12 件）→ 5.21.0 で対応

## リリース済み: 5.19.1（2026-04-23）

ホットフィックス。モロヘイヤ WebUI / capsicum で認証 Bearer トークンが通らず更新系 API が 401 で失敗する回帰を修正。

- **#4260 fix: APIController#token の Bearer 分岐で暗号化トークンを復号** — `/oauth/callback` が発行する `access_token_crypt` を `Authorization: Bearer` で受けた際に生値のまま `@sns.token` に入り、SNS 本家への API コール (`sns.repost` / `sns.toot` / Misskey の `body[:i]` / Mastodon の `Authorization: Bearer`) で 401 になっていた。影響していた機能: WebUI「削除してタグづけ」、capsicum 予約投稿タグ付け、`/sw/register` / `/unregister`（5.19.0 Codex P1 指摘と同根）。`MastodonController` / `MisskeyController` のプロキシ経路（純正クライアントの平文 Bearer 前提）は無変更

## リリース済み: 5.19.0（2026-04-22）

Misskey Web Push 登録プロキシ API の追加 (capsicum プッシュ通知対応)、WebUI の Bearer ヘッダー化、Poipiku 対応廃止、スキーマバリデーション見直し、段階的リファクタ、リリース前レビュー手順の導入。

- **#4254 feat: Misskey Web Push 登録プロキシ API (POST /mulukhiya/api/sw/register / /unregister)** — Misskey 本家の GHSA-7pxq-6xx9-xpgm 対応を踏まえた境界張り直し。`write:account` スコープ要求 + `sw_subscription` テーブルへ直接 INSERT + Misskey Redis キャッシュ無効化
- **#4230 feat: WebUI の GET トークン送信を Authorization ヘッダーに移行** — GET クエリ経由のトークン送出を廃止。後方互換として `params[:token]` フォールバックは 5.21.0 で完全廃止予定
- **#4255 fix: リリース前レビューで検出した赤 7 件を修正** — SSRF ガード / 冪等性仕様整合 / Redis プール漏れ / /tagging/tag/search rescue 復活 / e.alert 昇格 / /health に misskey_redis 追加 / Sentry PII scrub 拡張
- **#4251 fix: スキーマバリデーションで未設定の任意項目が required エラーになる** — 5.18.0 #4245 の取り残し
- **#4253 refactor: POST /tagging/tag/search を TagSearchService に移設** — 親 #4233 段階的リファクタ
- **#4250 chore: ポイピク (Poipiku) 対応機能の全廃止**
- **is_cat キャッシュ TTL デフォルトを 6h → 1h に変更** — 運用観察のため
- **リリース前レビュー手順をプロジェクトガイドに導入** — 5 観点並列サブエージェント + Codex リアクション運用 (capsicum 側から移植)
- **bundle update**

## リリース済み: 5.18.0（2026-04-17）

番組表永続化・Postgres ヘルスチェック改善・is_cat キャッシュ制御・puma/parallel メジャー更新。

- **#4235 feat: 番組表の永続 YAML ストア導入・Program クラス差し替え** — `var/program.yaml` を Single Source of Truth とし Redis は読みキャッシュに。外部 URL pull 機構は維持、既存 API 契約は変更なし
- **#4244 feat: Postgres.health に WARN 分類、通知にヒステリシス導入** — プール枯渇を WARN として区別し、スポット誤報を抑制
- **#4248 feat: is_cat キャッシュの TTL を設定可能にし、デフォルトを 6 時間に短縮**
- **#4249 feat: is_cat キャッシュ管理の rake タスクを追加**
- **#4245 fix: base.yaml の top-level required を merged 検証前提に見直し** — ginseng-core #477 追随
- **#4243 fix: postgres.pool.size の既定値を 4 → 10 に引き上げ** — Sequel::PoolTimeout を回避
- **#4247 fix: fetch_actor が ActivityPub レスポンスをパースできていなかった**
- **fix: Misskey メディアカタログの next_cursor を note_id ベースに修正**（Codex レビュー指摘）
- **fix: Ginseng::ApplicationError を Ginseng::Error に修正**（Sentry MULUKHIYA-TOOT-PROXY-10）
- **#4241 chore: parallel 2.0 へ更新**
- **#4240 chore: puma 8.0 へ更新** — 明示的に `tcp://0.0.0.0` を bind

## リリース済み: 5.17.0（2026-04-14）

Postgres ヘルスチェック・接続プール・API 認証の改善。

- **#4228 fix: Postgres.health が Mastodon API 応答に依存していた問題を修正** — `SELECT 1` を直接実行。goatdeam の PostgreSQL 停止誤報を解消
- **#4232 feat: Postgres 接続プールサイズ・タイムアウトを設定可能にする** — `/postgres/pool/{size,timeout}` を local.yaml で上書き可能に。zugoga の Sequel::PoolTimeout 対策
- **#4223 fix: APIController で Authorization: Bearer ヘッダー認証に対応（security）** — GET クエリにトークンが漏れる問題を修正
- **#4238 fix: Authorization ヘッダが Bearer 形式の場合のみトークンとして採用**
- **#4207 refactor: /emoji/palettes の実装を MisskeyService に移設** — APIController を 42行 → 9行に縮小
- **#4222 feat: メディアカタログキャッシュの管理 rake タスクを追加**
- **#4226 docs: メディアカタログ API のレスポンス形式をドキュメントに反映**
- **#4240/#4241 chore: puma/parallel をピン留めし bundle update 巻き込みを回避**

## リリース済み: 5.16.1（2026-04-09）

ホットフィックス。絵文字ショートコードのタグ化退行修正と gem 互換性修正。

- **#4224 RemoteTagHandler: 絵文字ショートコードがタグとして復活する退行を修正** — `strict_key?` で strict 辞書由来キーのみ除外し、#4089 と #4217 を両立
- **rspotify fork 参照に切替（Ruby 4.0 互換）** — mime-types 2.99.3 の SyntaxError を解消

## リリース済み: 5.16.0（2026-04-07）

メディアカタログ集中改善。

- **#4219 メディアカタログ: ステータスURLが不正になる環境がある** — S3_ALIAS_HOST環境でドメイン・パスが不正。`/mastodon/attachment/base_url` 設定を追加
- **#4220 メディアカタログ: 大規模インスタンスでのクエリパフォーマンス改善** — Redisキャッシュ+Sidekiq定期ジョブ+カーソルページング
- **#4221 emoji/palettes API: scopeカラムのARRAYリテラル型不一致** — capsicumから修正済み・動作確認完了
- **ginseng-postgres#96 SQLインジェクション対策** — QueryTemplate#escape追加、全テンプレート適用

## リリース済み: 5.15.0（2026-04-06）

メディアカタログ API パフォーマンス改善、リモート isCat 判定 API、各種バグ修正。

- **#4211 メディアカタログAPI: N+1クエリの解消** — catalog/feedのself[row[:id]]をwhere(id: ids)の一括取得に変更
- **#4212 メディアカタログAPI: Misskey版SQLパフォーマンス改善** — 冗長なGROUP BY削除、LIMIT/OFFSETをキーワードフィルタ後の外側クエリに移動
- **#4210 メディアカタログAPI: ページネーションメタデータ** — レスポンスを `{items, page, has_next}` 形式に変更。LIMIT+1件取得で次ページ判定。WebUI対応済み。capsicum側も要対応（pooza/capsicum#71）
- **#4206 設定監査: 配列内オブジェクトの不明キー検出** — `detect_unknown_keys` で配列ノードの場合にスキーマの `items` を参照して各要素に再帰
- **#4198 リモートアカウントのisCat判定API** — `POST /mulukhiya/api/account/is_cat` でWebFinger→ActivityPub Actor取得、Redisキャッシュ付き
- **#4217 RemoteTagHandler: リモートタグ欠落修正** — `dic.key?` フィルタを削除し `local_tags.member?` のみに
- **#4215 RSS20FeedRenderer#cache: 例外型を明示**
- **#4214 NowplayingHandler.trim: Artist/Title行が削除されない** — trimロジックのバグを修正
- **#4209 NowplayingHandler.trim: uri.hostがnilの場合のNoMethodError** — nilガード追加
- fix: removal_rule_tagスキーマの重複パス(tags.rules)を削除
- fix: isCat APIでactor取得失敗時にnilをキャッシュしない
- fix: isCat APIのセキュリティ改善（SSRF防止・スレッド安全性・配列上限）
- test: IsCatContract・IsCatStorageのテスト追加、Storage系テストにRedis接続チェック追加

## リリース済み: 5.14.1（2026-04-04）

- fix: about APIで`/status_url`未設定時に500エラーになる問題を修正

## リリース済み: 5.14.0（2026-04-04）

設定監査機能の本格化、ハンドラー画面 UI 刷新、不要設定の廃止。

- **#4118 設定監査API・不要キー検出UI** — `GET /admin/config/audit` でバリデーションエラーと不明キーを検出。本番4台の local.yaml で網羅テスト実施
- **#4117 WebUI: 複雑なハンドラーパラメータ編集（CRUD一覧管理）** — 辞書タグ等の配列・オブジェクト型パラメータを管理画面から編集可能に
- **#4203 about API に `/status_url` を追加**
- **#4202 Misskey 絵文字パレット取得 API** (`GET /mulukhiya/api/emoji/palettes`)
- **#4205 `/ruby/jit`・`/ruby/bundler` 設定を廃止** — YJIT はランタイム判定に変更、bundler 自動実行はカスタム API 分離で不要に
- fix: 設定監査スキーマの偽陽性を解消（`/sentry`, `/service`, `/diag`, `/agent/info/webhook` 等）
- fix: ハンドラー画面の label / description 表示、コンテナ幅拡大、ボタンデザイン統一
- fix: 設定監査レイアウト崩れ修正（バリデーションエラーと不明キーの縦積み）

## リリース済み: 5.13.0（2026-04-03）

rack セキュリティ修正（CVE 13件）とハンドラーメタデータ・TagContainer修正。

- **セキュリティ: rack 3.2.6** — CVE-2026-34829 (High: 無制限チャンクアップロード)、CVE-2026-34827 (High: multipart DoS)、CVE-2026-34785 (High: Static ファイル露出) 他 Medium 9件、Low 1件を修正
- **#4194 ハンドラーに label / description メタデータを追加** — 全44スキーマYAML + Handler#label, #description アクセサ
- **#4199 文章の末尾に `#` が加えられる** — TagContainer で空タグ・nil値をフィルタ。ginseng-fediverse v1.8.22 で gem 側も修正
- **#4191 rc.d スクリプトに redis 依存を追加**
- fix: json-schema gem の MultiJSON 非推奨警告を抑制

## リリース済み: 5.12.1（2026-03-28）

ホットフィックス。Sentry で検出された本番障害 2 件を修正。全4台デプロイ済み。

- **#4193 ImageResizeHandler が type メソッド未実装で ImplementError** — #4184 で `update_metadata` 追加時に `ImageResizeHandler` への `type` 実装を漏らしたリグレッション。`nil` を返すことで早期リターン
- **#4192 Program#update で HTTParty::Response に .to_h を呼んで NoMethodError** — `.parsed_response` に修正

## リリース済み: 5.12.0（2026-03-27）

全5 Issue クローズ。動画アップロード改善、予約投稿タグ編集API、デコレーション復元、短縮URL改善。全4台デプロイ済み。

- **#4188 エピソードブラウザのコマンドトゥートにデコレーション解除を含める**
- **#4187 デコレーション復元APIの追加とタグセット解除時の連動**
- **#4186 予約投稿のタグ編集API** — ScheduledStatusStorage（Redis TTL付き）、ScheduledStatusSaveHandler（post_tootパイプライン先頭に登録）、PUT /scheduled_status/:id/tags
- **#4185 ShortenedURLHandler: youtu.be削除とt.co特別扱い** — youtu.beをホワイトリストから除外、t.coはホワイトリストに依存せずハードコードで常に展開対象
- **#4184 VideoFormatConvertHandlerテスト基盤整備とエッジケース対応** — pix_fmtチェック、video_codec nilガード、音声なし動画へのサイレント音声トラック自動付加、変換後のContent-Type/ファイル名更新
- fix: daemon環境でのOpen3 Broken pipe対策（EPIPE検出時のみ/dev/nullにリオープン）
- 本番Mastodon 3台に`S3_FORCE_SINGLE_REQUEST=true`適用（S3マルチパートダウンロードの動画破損対策）
- Ruby 4.0.2に更新

## リリース済み: 5.10.1（2026-03-22）

Codexレビュー指摘3件の修正。

- **fix: Config#admin_role_ids が空配列を返す** — `positive?`（Ruby Numeric）はSequel DSLではなく正しいSQLに変換されなかった。`> 0` に修正（#4172）
- **fix: StartupNotificationWorker の通知前ステータス保存** — `notify_if_changed` で通知前に `save_status` していたため、通知失敗時にステータスが更新済みになる不整合を修正（#4170 P1）
- **fix: GroupTagHandler#db_display_name のアクセサ経由参照** — Sequelモデルの生カラム値 `account[:display_name]` を直接参照するよう修正（#4169 P2）

## リリース済み: 5.10.0（2026-03-22）

全3 Issue クローズ。HEVC動画対応、about API拡張、ヘルスステータス変更通知。

- **#4168 ヘルスステータス変更時に再通知** — 前回のヘルスステータスをRedisに保存し、5分ごとのチェックで変更（OK→NG、NG→OK）を検出した場合にinfo_botから管理者へ再通知
- **#4172 about APIで管理者ロールIDを返す** — `GET /mulukhiya/api/about` の `config` に `admin_role_ids` フィールドを追加。capsicumの管理者バッジ表示に利用（pooza/capsicum#159）
- **#4171 HEVC動画のアップロード422修正** — VideoFormatConvertHandlerにコーデック互換性チェックを追加。H.265 mp4をlibx264でトランスコードしてからMastodonに送信
- GroupTagHandler#db_display_nameをアクセサ経由に戻す
- bundle update (nokogiri 1.19.2, mcp 0.9.0)

## リリース済み: 5.9.1（2026-03-21）

- **#4167 GroupTagHandler: 空タグ修正** — `db_display_name` が空文字列を返す場合に `#` のみが付加される不具合を修正

## リリース済み: 5.9.0（2026-03-20）

全4 Issue クローズ。カスタムAPI独立デーモン化、PieFed gem切り出し、GroupTagHandler、セキュリティ対応。全4台デプロイ済み。

- **#4144 カスタムAPIを独立デーモンに分離** — Bundler二重管理・Open3.capture3の不安定さを解消。cure-api v3.0.0として独立HTTPサーバーに移行。設計意図は [custom-api-redesign.md](custom-api-redesign.md) を参照
- **#4146 PieFed対応をginseng-piefedに切り出し** — ginseng-piefed gem を新規作成
- **#4164 GroupTagHandler** — PieFed community-hashtag-map 連携によるグループタグ自動付与
- **CVE-2026-33210** json gem format string injection 対応済み
- ginseng-piefed 0.1.1: Service#logger/config未定義バグを修正
- CIでGroupTagHandlerの外部HTTPリクエストを抑制

## リリース済み: 5.8.0（2026-03-16）

全7 Issue/PR クローズ。セキュリティレビュー対応、reblog_labelカスタマイズ、投稿編集APIパススルー（実験的）。

- **#4161 about APIでブースト/リノートのカスタムラベルを返す** — config/local.yamlで `mastodon:/misskey: > status: > reblog_label:` を設定し、capsicumから参照可能に
- **#4162 PUT /api/v1/statuses/:id パススルーの追加（実験的）** — capsicumからの投稿済みメディアALT編集に向けた基盤。capsicum側は継続検討中
- **#4157 Sentry: before_sendフィルタによる秘匿情報スクラビング**
- **#4158 bundler-auditの導入とCI統合** — sinatra CVE-2025-61921 は rack 3.2問題のため ignore 設定
- #4159 フロントJSテストのアサーション修正
- #4155 Wiki: Sentry.ioの設定項目をドキュメントに追加
- #4156 セキュリティレビュー実施済み

## リリース済み: 5.7.0（2026-03-14）

全5 Issue クローズ。Sentry エラートラッキング導入、Misskey localOnly フラグ、フロントエンド JS モジュール抽出。セキュリティレビュー（#4156）実施済み。

- **#4154 Sentry.ioによるエラートラッキングの導入** — sentry-ruby + sentry-sidekiq。既存のalertメソッドにSentry.capture_exceptionを統合。DSNはconfig/local.yamlの`/sentry/dsn`で設定
- **#4153 Misskey: 内部DMにlocalOnlyフラグを設定する** — コマンドトゥート、お知らせボット通知DM、ボットメンション時のDM強制変更でlocalOnly: trueを設定
- **#4140 config.slimのフォーム処理ロジックを外部JSに抽出** — config_form.jsに10個の純粋関数を抽出、27テストケース追加
- **#4141 テンプレート内JSの段階的なモジュール抽出** — webui_utils.jsに6個の純粋関数を抽出、18テストケース追加
- #4152 Annict連携セクションの認証要件をドキュメントで修正

## リリース済み: 5.6.0（2026-03-11）

全5 Issue クローズ。Lemmy 対応廃止、ストリーミング死活監視の再導入、capsicum エピソードブラウザ向け API 整備。

- **#4143 ヘルスチェックにストリーミングプロセスの死活監視を追加** — `/api/v1/streaming/health` への直接チェックに変更し、小規模サーバーでの誤検知を防止
- **#4145 Lemmy対応を廃止し、PiefedClipperを自立化** — LemmyClipper を削除し、PiefedClipper を独立化
- **#4150 `GET /annict/oauth_uri` エンドポイントを追加** — capsicum のエピソードブラウザから Annict OAuth 認可を開始するためのエンドポイント
- #4137 ナウプレ系ハンドラーの tagging パラメータを廃止
- #4139 アップロード時のペイロード調整をginseng-fediverseに移動
- #4148 capsicum エピソードブラウザ向け API ドキュメントの整備

## リリース済み: 5.5.1（2026-03-08）

ホットフィックス。全8サーバーデプロイ済み。

- **#4142 ヘルスチェックからstreaming死活監視を除外** — 小規模サーバーで10分間イベントがないだけでhealth全体が503になり、monitの不要な再起動を誘発していた

## リリース済み: 5.5.0（2026-03-08）

全8 Issue クローズ。WebUI ハンドラーパラメータ編集の拡張、リスナー死活監視、フロントエンドテスト基盤導入。全8サーバーデプロイ済み。

- **#4116 WebUI: object型・配列型ハンドラーパラメータの編集に対応** — スキーマ定義に基づくネストされたオブジェクトや配列の追加・削除をWebUIから直接編集可能に
- **#4124 リスナーのWebSocket死活監視と安全な停止** — 指数バックオフによる再接続、Redisイベント記録、SIGTERM/SIGINTでの安全な停止
- **#4131 フロントエンドJSのブラウザテスト基盤導入** — Mocha/Chaiによるブラウザテストランナー。handler_form.js を抽出し26テストケースを実装（MulukhiyaLib 30件と合わせ計56件）
- **#4134 Misskey: アップロード時にセンシティブ・説明が保存されない問題を修正**
- **#4136 Mastodon: アップロード時にalt textが保存されない問題を修正**
- #4132 WebUI: ハンドラー設定パネルがイベントセクションを突き抜ける問題を修正
- #4133 WebUI: ハンドラーが含まれないイベントを非表示にする
- #4138 local.yaml未存在時のスキーマバリデーションエラーを修正

## リリース済み: 5.4.0（2026-03-04）

全5 Issue クローズ。WebUI ハンドラーパラメータ編集機能の追加と `/about` API の修正。全8サーバーデプロイ済み。

- **#4115 WebUI: 軽量ハンドラーパラメータの編集機能** — boolean・数値・文字列などの単純なパラメータを WebUI から直接編集可能に
- **#4128 `/about` の capabilities・features が空になる問題を修正**
- **#4129 メディアカタログ: Misskey 環境でステータス URL が不正になる問題を修正**
- #4126 起動時の標準出力メッセージを廃止
- #4127 CI ログの Sequel::Error メッセージを抑制

## リリース済み: 5.3.0（2026-03-02）

全12 Issue クローズ。nodeinfo 循環呼び出し問題を解消した重要リリース。ステージング検証（zugoga）完了後にリリース。

- **#4121 nodeinfo 依存の見直し** — nodeinfo を Redis にキャッシュし、循環呼び出し・429 エラー・WebUI のレスポンス低下を解消。詳細は [postmortem-2026-03-nodeinfo.md](postmortem-2026-03-nodeinfo.md) を参照
- **#4098 daemon-spawn gem 廃止** — プロセス管理を OS の init システムに委任。`rake start/stop/restart` を廃止しサービスマネージャへ誘導
- **#4113 `/mulukhiya/api/about` のレスポンス拡張（capsicum 対応）** — `status.label`、`status.max_length`、`theme.color`、`capabilities`、`features`、`handlers` を追加
- **#4125 起動通知 DM** — お知らせボットから管理者へヘルスチェック結果 + スキーマチェック結果を DM 通知
- **#4123 ListenerDaemon.health の PID ファイル非依存化** — `pgrep` フォールバック追加。rc.d の stop に `pkill -9` フォールバック追加
- #4102 WebUI での設定編集機能の拡充
- #4119 FreeBSD rc.d: listener restart 時にログが流れ続ける問題の修正
- #4075 `with_indifferent_access` を `Sinatra::IndifferentHash` に統一
- #4108 Webhook.create の digest 照合を効率化、#4109 エラーレスポンス改善
- #4114 未使用ハンドラースキーマ・パラメータの削除、#4110 Webhook digest 回帰テスト追加

## リリース済み: 5.2.1（2026-03-01）

緊急パッチリリース。全8サーバーデプロイ済み。

- **#4106 Webhook URL が無効になる不具合の修正** — 5.2.0 で `Webhook.create_digest` の salt 取得を `/crypt/salt` → `Crypt.password` に変更したが、両者が異なる値のサーバーで digest が変化し Webhook が 404 になった。`/crypt/salt` 優先にリバート

## リリース済み: 5.2.0（2026-02-28）

全7 Issue クローズ。全8サーバーデプロイ済み。

- **#4096 実況デコレーションの時限付き自動解除** — 番組終了後にアバターデコレーションを自動で剥がす（Misskey `i/update`）
  - Misskey 側: [pooza/misskey#404](https://github.com/pooza/misskey/issues/404) もクローズ（TagsetWidget で `decoration.minutes` を追加送信）
  - 検証時に発見した問題と対策:
    - トークン競合: `UserConfigCommandHandler` で token 保存を update より前に移動（async worker が古いトークンを読む問題）
    - API body sanitization: `DecorationApplyWorker` で `avatarDecorations` の各要素を valid_keys のみに slice（レスポンス専用フィールドの混入防止）
    - Misskey ロール設定: ベースロールのデコレーション上限を +1 する必要あり（追加で1枠使うため）
- #4094 HTTPクライアント統一、#4101 CommandLine.exec タイムアウト
- #4082 Sidekiqワーカーテスト、#4099 Worker個別コンテキストログ、#4103 テストの外部API依存解消
- #4105 FreeBSD rc.d 起動ブロック原因切り分け（Mastodon streaming が主犯 → [pooza/mastodon#900](https://github.com/pooza/mastodon/issues/900)）
