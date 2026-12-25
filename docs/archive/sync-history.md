# セッション同期の記録の履歴

[CLAUDE.md](../CLAUDE.md) から分離した、過去のセッション同期の記録（新しい順）。直近の5回分は CLAUDE.md にある。
2026-09-09 以前の記録は [release-history.md](release-history.md) の各版の節の中にある。

### 2026-12-12 セッション同期の記録

**本番には触っていない。**chubo2 の Issue 棚卸し（11-26）と harness の upstream（12-11）はスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`c70d09d9`）。open PR は 5.51.0 のリリース用 #4967（ドラフト）と Dependabot の #4972（test-unit 3.8.0・webmock・CI 緑）。Dependabot アラート **0 件**
- **Codex**: 直近マージ（#4963〜#4970）に行コメントなし・PR 本体の申し送りもなし
- **Issue**: open 8（#4971・#4953 と on-hold 6）。変動なし
- **ginseng-\* のピン**: **新しく ginseng-core v7.2.0 → v7.2.1**（12-11・pooza/ginseng-core#779: `Ginseng::URI.scan` が読めない候補 1 つで全体を例外にしていたのを、飛ばすように）。本文の URL の扱いに当たる。同日 PR #4973 で取り込んだ。fediverse v9.0.0 → v10.0.1 は③見送りのまま
- **Annict の API**: 基準（11-05）と同じ。公式アカウントも 12-05 のメンテナンス告知が最新（既読）
- **タグ辞書の後継**（§6-5）: `tags` 2411・`pron` 2412・`dic` 2890 でいずれも 🟢。#4953 は動きなし
- **辞書台帳**（pooza/chubo2 `af443fb`）: **🔴 の新規なし**（直書き 1・台帳に無い 2 は既知）。gomander の `v2/fairy.json` が 🟡 間欠 1/144、vulcan / zugoga の delmulin `common.json` が 🟡 → 🟢、`singer.json` が 51 → 56 語
- **chubo2**: 未取り込み 1 コミット（gomander の mastodon-puma の monit 上限を 2560MB へ）。open 15 件
- **Sentry**: unresolved **22 件**・**コメント 0 は 0 件**（2026-12-12 時点）。12-11 から新しい発生なし

### 2026-12-11 セッション同期の記録

**本番には触っていない。**辞書台帳の生成と chubo2 の Issue 棚卸し（11-26）はスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`bab2ab74`）。open PR は 5.51.0 のリリース用 #4967（ドラフト）と Dependabot の #4972（test-unit 3.8.0・webmock）。Dependabot アラート **0 件**
- **Codex**: 直近マージ（#4959〜#4970）に行コメントなし
- **Issue**: open 8（#4971・#4953 と on-hold 6）。on-hold 以外でマイルストーンの無いものは無い
- **ginseng-\* のピン**: fediverse v9.0.0 → v10.0.1（③見送りのまま）
- **Annict の API**: 基準（11-05）と同じ。公式アカウントの取得は空の応答（`JSON::ParserError`・11-17 と同じ一過性と見ている）
- **タグ辞書の後継**（§6-5）: `tags` 2411・`pron` 2412・`dic` 2890 でいずれも 🟢。#4953 は動きなし
- **chubo2**: ローカルが 8 コミット遅れ（leech・writersBASE の作業）。open 15 件
- **Sentry**: unresolved **22 件**・**コメント 0 は 0 件**（2026-12-11 時点）。-1X が count 455（+1）＝ 12-08 のきゅあすきーの null byte。コメントを書いた
- **harness の upstream**: ✅ **Mastodon v5.0.1（12-10）を実走して緑・`verified` を v5.0.1 へ昇格した**（ユーザー依頼・pooza/mastodon はマージ中）。develop `bab2ab74`・`controller=mastodon url=http://localhost:3000` 2066 tests / **0 failures / 0 errors** / 189 omissions。詳細は台帳。Misskey は 2026.12.0-beta.1 まで・Akkoma は v3.20.1

### 2026-12-09 セッション同期の記録

**本番には触っていない**（ログの読み取りのため zugoga・vulcan へ SSH したのみ）。chubo2 の Issue 棚卸し（11-26）はスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`6f9111c1`）。open PR は 5.51.0 のリリース用 #4967（ドラフト）と Dependabot の #4966（webmock 4.1.0）で、CI はどちらも緑。Dependabot アラート **0 件**
- **Codex**: 直近 5 マージ（#4960〜#4965）に行コメントなし
- **ginseng-\* のピン**: fediverse v9.0.0 → v10.0.1（③見送りのまま）。ginseng-style は SHA 固定のため `127c2854` → v1.1.16 と出る
- **Annict の API**: 基準（11-05）と同じ。公式アカウントに 12-05「12-07 2:00〜8:00 のメンテナンス」（API の変更ではない）
- **タグ辞書の後継**（§6-5）: `tags` 2411・`pron` 2412・`dic` 2890 でいずれも 🟢。#4953・pooza/cure-api#389 は動きなし
- **chubo2**: 未取り込み 2 コミット（Node.js の更新・#326 / #327）。open 15 件
- **Sentry**: unresolved **22 件**・**コメント 0 は -3B の 1 件**（2026-12-09 時点）。shallu の AnnouncementWorker が 12-05 07:23 JST に自サーバへの接続を拒否された（土曜朝の一斉更新の窓・-3A / -39 / -2Q と同時刻）。一過性としてコメントを書いた
- **harness の upstream**: 新しい stable なし（Mastodon v5.0.0・Misskey は 2026.12.0-beta.1・Akkoma v3.20.1）。`last_checked` を更新
- **利用者からの報告**（https://misskey.delmulin.com/notes/aujg1rb6ah ）: デルムリン丼で画像付きの投稿に「削除してタグつけ」を行うと、投稿し直しが 422 になり投稿が消えたままになる → #4968・ホットフィックス 5.50.2（PR #4969）。Mastodon の後処理（`RemovalWorker`）が画像を外す前に投稿し直していた。5.0 の仕様変更ではない

### 2026-12-05 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。chubo2 の Issue 棚卸し（11-26）・harness の upstream（`last_checked` 12-03）はスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`657c419f`）。open PR なし。Dependabot アラート **0 件**
- **Codex**: 直近 5 マージ（#4959〜#4964）に行コメントなし（要約のみ）
- **Issue**: open 8
- **ginseng-\* のピン**: fediverse v9.0.0 → v10.0.1 だけ（③見送りのまま）
- **Annict の API**: 基準（11-05）と同じ。公式アカウントの新しい投稿なし
- **タグ辞書の後継**（§6-5）: `tags` 2408・`pron` 2409・`dic` 2890 でいずれも基準どおり 🟢。残りは手順 7（`dic.json` の扱い）と 9（片づけ）。手順 10 は makoto2 の番。#4953・pooza/cure-api#389 とも 11-29 から動きなし
- **chubo2**: 未取り込みのコミットなし。open 14 件
- **辞書台帳**（pooza/chubo2 `fc2ed4f`）: 新しい 🔴 なし。🟡 は delmulin の `common.json` が vulcan 2/143・zugoga 1/143 の間欠
- **Sentry**: unresolved **21 件**・**コメント 0 は 0 件**（2026-12-05 時点）。12-03 の同期以降に新しい発生なし

### 2026-12-03 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。chubo2 の Issue 棚卸し（11-26）はスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`3d9a6b8e`）。open PR なし。Dependabot アラート **0 件**
- **Codex**: 直近 5 マージ（#4947〜#4951）に行コメントなし
- **Issue**: open 13（11-29 から #4953 が増えた分だけ）
- **ginseng-\* のピン**: fediverse v9.0.0 → v10.0.1 だけ（③見送りのまま）
- **Annict の API**: 基準（11-05）と同じ。公式アカウントの新しい投稿なし
- **タグ辞書の後継**（§6-5）: `tags` 2408・`pron` 2409・`dic` 2890 でいずれも基準どおり 🟢。残りは `dic.json` の停止（#4953）
- **chubo2**: 未取り込みのコミットなし。open 13 件（#319 録画 2 台目・#321 Mastodon 5.0 後のメモリ見直しが増えた）
- **辞書台帳**（pooza/chubo2 `e14fab3`）: 🔴 は既知の行だけ。🟡 は delmulin の `pron.json` の「未使用」（11-28 と同じ）
- **Sentry**: unresolved **21 件**・**コメント 0 は 0 件**（2026-12-03 時点）。-1X が +7（count 454）＝ gomander の 11-29 12:44〜15:48 JST のカスタムフィードの取得先 504（6 件・ニチアサの窓の外）と、きゅあすきーの週 1 回の null byte（12-01）。コメントを書いた
- **harness の upstream**: **Mastodon v5.0.0 の stable が 12-02 に出た**（同時に v4.7.7）。v5.0.0 で harness を作り直して実走し **2022 tests / 0 failures / 0 errors / 189 omissions**（develop `3d9a6b8e`・`controller=mastodon`）。台帳の `verified` を v5.0.0 に上げ、#4850 を閉じた。v4.7.7 は本番が 5.0 へ移るので検証しない。Misskey は 2026.12.0-alpha のみ、Akkoma は v3.20.1 のまま

### 2026-12-03 セッション同期の記録（2 回目）

- **ブランチ**: `develop` は `origin/develop` と同一（`30d6639e`）。open PR 5 件（5.50.0 の #4954・#4955・#4956・#4958 と Dependabot の #4959 webmock 4.0.0）、CI はすべて緑。Dependabot アラート **0 件**
- **Codex**: PR #4956 に 3 件目の P2（`/source` が読めないと改行の落ちた本文で投稿し直す）→ `a0df62fd` で、素の本文が読めない投稿は 502 で断るようにした。返信・👍 済み（P2 なので再レビューは頼まない）
- **Sentry**: unresolved **21 件**・**コメント 0 は 0 件**（2026-12-03 時点）。-2W の 12-02 21:06Z（zugoga・Mastodon 5.0.0 の本番適用の再起動の窓）にコメントを書いた
- **ginseng-\* のピン**: fediverse v9.0.0 → v10.0.1 だけ（③見送りのまま）。Annict・タグ辞書の後継は 1 回目と同じ
- **chubo2**: 2 コミット（ゾーンの整理・seas の tarball）でモロヘイヤに関わらない。#321 は本番が 5.0.0 になったので着手できる（chubo2 の作業）
- **pooza/mastodon**: 12-03 に本番 3 台・ステージング 3 台を 5.0.0 にし、URL の切り出し（pooza/mastodon#1024・PR #1025）も同日に入った。#4851 の画面の通し確認を dev25 で始めた。ナビの「API」（`/mulukhiya/app/api`）は 3 系統とも 404 の死んだリンク（#4144 で cure-api へ移した画面）

### 2026-11-29 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ。日曜 05:20 台＝ニチアサの窓の前）。chubo2 の Issue 棚卸し（11-26）はスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`2f5812f5`・CI 緑）。open PR なし。Dependabot アラート **0 件**
- **Codex**: 直近 20 マージ（#4923〜#4951）に未返信・👍 なしの行コメントは無い
- **Issue**: open 12。5.50.0 の 4 件（#4850・#4945・#4946・#4952）と「Mastodon 5.0 対応」の 2 件（#4851・#4893）は記載どおり open、残り 6 件は on-hold
- **ginseng-\* のピン**: fediverse v9.0.0 → v10.0.1 だけ（③見送りのまま・理由は 5.49.0 のリリース準備の節）
- **Annict の API**: 基準（11-05）と同じ。公式アカウントの新しい投稿なし
- **chubo2**: 1 コミット取り込み（`a001f79`）。open 12 件（#320 が増えた）。#320 は 11-28 06:32〜07:15 に本番 3 台の PostgreSQL の稼働版と導入版が食い違って 500 になった件で、対策済み・次の一斉更新（12-05）で効果を見る
- **辞書台帳**（pooza/chubo2 `663d829`）: 🔴 は既知の 3 行だけ。delmulin の `pron.json` の「未使用」は ⚪ に戻った
- **Sentry**: unresolved **21 件**・**コメント 0 は 0 件**（2026-11-29 時点）。-31 に 11-27 22:04Z の 4 件目（11-28 の同期で落としていた）＝ gomander・上の #320 の窓の中。-1X の 11-24 の 2 件はきゅあすきー。どちらもコメントを書いた
- **harness の upstream**: 前回（11-26）から 3 日なので規定では対象外。一覧だけ見て、新しい stable は無い（Mastodon は v5.0.0-rc.2 のまま）。v5.0.0 の stable を早く拾うため `last_checked` は動かしていない

### 2026-11-28 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。harness の upstream（11-26 から 2 日）と chubo2 の Issue 棚卸し（11-26）はスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`f8f26b8a`）。open PR は #4942（ginseng-core v7.1.1）と Dependabot の #4940（icalendar 2.14.0・webmock 3.39.0）で、どちらも CI 緑・Codex 指摘なし。Dependabot アラート **0 件**
- **Codex**: 直近 5 マージ（#4932〜#4937）は返信・👍 とも済み
- **Issue**: open 14（11-26 から変化なし）。5.49.0 の 6 件はすべて open
- **ginseng-\* のピン**: ginseng-core v7.1.1 のずれ（PR #4942 で取り込み待ち）と fediverse v10.0.0（③見送り）のまま
- **Annict の API**: 基準（11-05）と同じ。公式アカウントの新しい投稿なし
- **chubo2**: 1 コミット取り込み（`f3521fa`・週末の一斉更新の記録。本番 4 台は pkg のみで再起動は vulcan だけ）。open 11 件で変化なし
- **辞書台帳**（pooza/chubo2 `0bc85aa`）: 🔴 は既知の 3 行だけ。🟡 は delmulin の `pron.json` が「未使用」（access log の集計の窓が縮み、全行の件数が 3 割ほど減った回。他所からも 0 件）
- **Sentry**: unresolved **21 件**・**コメント 0 は 0 件**（2026-11-28 時点）。11-26 から新しいイベントなし

### 2026-11-26 セッション同期の記録（2 回目）

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。1 回目（07:18）からの差分だけを見た。harness の upstream・chubo2 の Issue 棚卸しは同日に済んでいるのでスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`445930cd`）。open PR は #4942（ginseng-core v7.1.1・CI 緑・Codex 指摘なし）と Dependabot の #4940（CI 緑）。Dependabot アラート **0 件**
- **Issue / ginseng-\* のピン / Annict / chubo2**: 1 回目から変化なし（ginseng-core のずれは PR #4942 で取り込み待ち）
- **辞書台帳**: 🔴 は既知のまま。delmulin の `emoji.json` の 🟡 は 🟢 に戻った
- **Sentry**: unresolved **21 件**・**コメント 0 は 0 件**（2026-11-26 時点）。-33 に 11-25 23:53Z の 2 件目（count 2・gomander 5.48.0・番組表エディタの話数取得で Annict の応答遅延）。単発としてコメントを書いた

### 2026-11-26 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。

- **ブランチ**: `develop` は `origin/develop` と同一だった（`26a68b97`）。open PR は Dependabot の #4940（icalendar 2.14.0・webmock・CI 緑）。Dependabot アラート **0 件**
- **Codex**: 5.48.0 のリリース PR #4937 に未返信の P2（`save_live` が `update` なので Redis が落ちても記録の無いままデコが付く）。修正前に落ちるテストで再現して `update!` に直した（`d22660c4`）。返信・👍 済み
- **Issue**: open 13（#4936・#4938・#4939 が増え、5.48.0 の 6 件がリリースで閉じた）
- **ginseng-\* のピン**: ginseng-core v7.1.0 → **v7.1.1** の新しいずれ（`max_bytes:` を付けたときの `Response#to_s` の修正・httparty 0.25.1 の対照テスト）。fediverse v10.0.0 は③見送りのまま
- **Annict の API**: 基準（11-05）と同じ。公式アカウントの新しい投稿なし
- **chubo2**: ローカルは `origin/main` と同一。open 11 件（#319 が増えた）。Issue 棚卸しは 10-25 から 32 日だったので同日に実施した（pooza/chubo2 の最終 Issue 棚卸しを 11-26 に）。**close 候補は 0 件**。動きは #315（HTTP/3）のきっかけが揃ったこと＝ 11-21 までに 7 台とも HTTP/2 を戻し終えた（infra-history）。ドキュメント棚卸しは 11-22
- **辞書台帳**（pooza/chubo2 `24d63e1`）: 🔴 は既知の 3 行だけ。🟡 は `service.json`（shallu 1/144）と delmulin の `emoji.json`（vulcan 1/144）の間欠
- **Sentry**: unresolved **21 件**（11-22 から 4 減）・**コメント 0 は 0 件**（2026-11-26 時点）。-1X に 11-24 23:15Z の新しいイベント
- **ginseng-core v7.1.1** は #4941 / PR #4942 で取り込み（`max_bytes:` の呼び出しは 2 か所とも `.body` / `parsed_response` を読むので振る舞いは変わらない）。⚠ その `rake test` で、`d22660c4` が `DecorationApplyLiveTest` の作り物（`update` しか無い）を 4 件落としていたのが分かり、`5b50db5d` / `ddf49517` で直した
- **harness の upstream**: **Mastodon v5.0.0-rc.1（11-25）**。Misskey は 2026.11.1 の RC のみ・Akkoma は変化なし。`last_checked` を 11-26 へ

### 2026-11-22 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。harness の upstream 確認は `last_checked`（11-19）から 3 日なのでスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`ecaf3086`）。**open PR は 0**（#4930〜#4935 はマージ済み）。Dependabot アラート **0 件**
- **Codex**: #4930〜#4935 は新しい指摘なし。#4932 の P1・#4933 の P2 は返信・👍 済み（#4932 は `@codex review` で指摘なしを確認）。申し送りもなし
- **Issue**: open 15（増減なし）。5.48.0 の 6 件は PR で入ったが GitHub 上は open のまま（リリースで閉じる）
- **ginseng-\* のピン**: 11-21 と同じ（fediverse v10.0.0 は③見送り）。新しいずれなし
- **Annict の API**: 基準（11-05）と同じ。公式アカウントの新しい投稿なし
- **chubo2**: 3 本遅れていたので早送りした（infra-history に MAKOTO v1.2.0 のデプロイと kues の SATA ケーブル交換・infra-note の変更なし）。open 10 件（#271 が 11-21 にクローズ）。棚卸しはどちらも 30 日未満
- **辞書台帳**（pooza/chubo2 `6fe14ea`）: 🔴 は既知の 3 行だけ。🟡 は `service.json` の間欠が各台 1〜2/144（#4659 の既知）
- **Sentry**: unresolved **25 件**・**コメント 0 は 0 件**（2026-11-22 時点）。-1X が count 396 → **445**。新しいイベントは gomander（5.47.2）中心で zugoga が 1 件、
  どれも 11-21 06:5x〜07:36 JST の週末の一斉更新の窓（同じ時間帯に -1W・-39・-3A）。カスタムフィードの取得先の 503 で一過性と判断し、コメントを書いた

### 2026-11-21 セッション同期の記録

**本番には触っていない**（辞書台帳の生成と、Sentry の判断のための gomander のログの読み取りだけ）。harness の upstream 確認は `last_checked`（11-19）から 2 日なのでスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`0fb05348`）。open PR は 4（#4930〜#4933・どれも 5.48.0）。Dependabot アラート **0 件**
- **Codex**: #4922〜#4929 は指摘なし。open PR に 2 件あり、どちらもテストで再現してから直した
  - PR #4933 の P2（5.48.0 より前に付けたデコを戻すと、`live` が nil で通知の文面が `NoMethodError`・通知が届かない）→ `4277f8b1`。返信・👍 済み
  - PR #4932 の P1（廃止した `mecab` 型のエラーに辞書の URL が入り、`?access_token=` がマスクされない・#4630 と同じ形）→ `9438fd0c`。返信・👍・`@codex review` 済み
- **Issue**: open 15（前回から増減なし）。5.48.0 の 5 件は GitHub 上も open のまま
- **ginseng-\* のピン**: 11-20 と同じ（core・piefed・redis・youtube は PR #4930、fediverse v10.0.0 は③見送り）。新しいずれなし
- **Annict の API**: 基準（11-05）と同じ。公式アカウントの新しい投稿なし
- **chubo2**: 1 本遅れていたので早送りした（infra-history に FreeBSD 4 台の nginx 1.30.7 化と、週末の一斉更新・infra-note の変更なし）。open 11 件で増減なし。棚卸しはどちらも 30 日未満
- **辞書台帳**（pooza/chubo2 `006989e`）: 🔴 は既知の 3 行だけ。🟡 は `mstdn.b-shock.org` の `service.json` / `common.json` が各台 1/143 前後（今朝の一斉更新の再起動と見ている）
- **Sentry**: unresolved **25 件**・**コメント 0 は 0 件**（2026-11-21 時点・判断を書いたあと）。新しく立った -39（count 11）・-3A（count 7）は
  gomander（5.47.2）の Redis の接続拒否で、07:26 / 07:32 / 07:39 JST の 3 回。週末の一斉更新（07:37:57 に `shutdown -r now`・起動 07:40）の中なので一過性。コメントを書いた

### 2026-11-20 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。harness の upstream 確認は `last_checked`（11-19）から 1 日なのでスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`f90a2fd3`）。**open PR は 0**。Dependabot アラート **0 件**
- **Codex**: #4922〜#4929 はどれも指摘なし（サマリーのみ）。PR 本体への申し送りもなし
- **Issue**: open 15。#4928（ginseng-youtube / redis の取り込み）がマイルストーンなしだったので 5.48.0 へ載せた
- **ginseng-\* のピン**: 新しいずれが 3 本。redis v2.1.2 → **v2.1.3**・youtube v4.0.0 → **v4.0.1** は #4928 で受ける。
  fediverse v9.0.0 → **v10.0.0**（breaking: `upload_remote_resource` に受信の上限 256 MiB と `TooLargeError`）は、
  モロヘイヤが `upload_remote_resource` を丸ごと上書きしている（`app/lib/mulukhiya/sns_service_methods.rb:27`）ので届かない。**③見送り（ユーザー判断: 大きな破壊的変更を含むものは送る）**。残りの 4 本（core・piefed・redis・youtube）は gemspec を見ても fediverse v10 に縛られていないので、切り離して取り込める。core v7.1.0・piefed v0.7.0 は 11-16 の判断どおり②
- **Annict の API**: 基準（11-05）と同じ。公式アカウントの新しい投稿なし
- **chubo2**: open 11 件（#315・#316・#317 が増えた）。ローカルが 1 本遅れていたので早送りした（infra-note の変更なし）。Issue 棚卸し（10-25）・ドキュメント棚卸し（10-31）とも 30 日未満
- **辞書台帳**（pooza/chubo2 `b51f91a`）: 🔴 は既知の 3 行だけ。🟡 は gomander の `fairy.json` が 🟢 に戻り、delmulin の `pron.json` が「🟡 未使用」。
  `script.google.com` の行が「⚪ 取得のみ」で 5 行増え、口の表の「その他」がほぼ 0 になった（読み辞書の正常な姿として扱う）
- **Sentry**: unresolved **23 件**（11-17 から 3 減）・**コメント 0 は 0 件**（2026-11-20 時点）。新しいイベントは 3 件ともきゅあすきー（`server_name=mulukhiya`・5.45.0）で、
  -1X（count 396・先方のカスタムフィードの jq の解析エラー・11-10 と 11-17）・-38（count 14・11-19 10:00Z の Redis の接続拒否）・-2W（count 2・11-19 11:25Z の AnnouncementWorker の 502）。3 件ともコメントを書いた。pooza の本番 4 台ではない

### 2026-11-17 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。harness の upstream 確認は `last_checked`（11-16）から 1 日なのでスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`f6926074`）。**open PR は 0**。Dependabot アラート **0 件**
- **Codex**: 新しい指摘なし（#4914・#4919 の P2 は返信・👍 済みのまま）。PR 本体への申し送りもなし
- **Issue**: 前回から増減なし（open 25）
- **ginseng-\* のピン**: 11-16 の判断どおり core v7.1.0・piefed v0.7.0 の 2 本が②（次のマイルストーン）で残る。redis は v2.1.2 で最新。新しいずれは無い
- **Annict の API**: 基準（11-05）と同じ。公式アカウントの新しい投稿なし（最新は 11-03 の二要素認証）。
  ⚠ `annict_api_watch.rb` の公式アカウントの取得はこの日 2 回とも空の応答（`JSON::ParserError`）。curl で直接引くと取れたので、10 秒の打ち切りに当たった一過性と見ている
- **chubo2**: open 8 件（前回 9）。ローカルは `origin/main` と同一。Issue 棚卸し（10-25）・ドキュメント棚卸し（10-31）とも 30 日未満
- **辞書台帳**（pooza/chubo2 `6f60a9a`）: 🔴 は既知の 3 行だけ（gomander の GAS 直書き・delmulin の `pron.json` / `character/v1/detail.json` が台帳に無い）。
  gomander のノード表から `dic.json` が消え、口の表で `dic.json` が「⚪ 他所のみ」になった＝ #4880 の手順 2（`tags.json` への切り替え）どおり。
  🟡 は b-shock の `service.json` が 4 台とも 🟢 に戻り、gomander の `fairy.json` が 1/145
- **Sentry**: unresolved **26 件**・**コメント 0 は 0 件**（2026-11-17 時点）。最新イベントは 1X の 11-10 23:00 のままで、確認済み

### 2026-11-16 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。

- **ブランチ**: `develop` は `origin/develop` と同一（`9e11e0c0`）。**open PR は 0**（#4909 は 11-15 にマージ済み・#4901 は open のまま）。Dependabot アラート **0 件**
- **Codex**: #4914 の P2 は返信・👍 済み（#4912・5.48.0 で、付けたデコの ID を別に保存して戻すときに外す）。#4919 の P2 も返信・👍 済み。#4915〜#4918 は指摘なし。PR 本体への申し送りもなし
- **Issue**: 前回から増減なし（open 25）
- **ginseng-\* のピン**: 11-15 に取り込んだ 3 本（core v7.0.1・fediverse v9.0.0・redis v2.1.1）の先に、**また 3 本ずれた**。判断（ユーザー）: redis は①すぐ取り込む（develop へ直接・`rake lint` 緑・`rake test` 1937 tests / 0 failures / 0 errors）、core・piefed は②次のマイルストーン（core は拒否のログ行が増えるので harness で確かめてから・piefed は core のついで）
  - ginseng-core v7.0.1 → **v7.1.0**: `host_validator` の拒否を `GatewayError#rejection`（`:rejected_host` / `:unresolvable_host`）で分け、拒否したら error を 1 行残す。`uri:` を受ける validator にはホップの URI も渡す。
    型は `GatewayError` のまま・文言は `Rejected host` の前方一致を保つので、`RemoteHost.validator` / `ProgramFetcher` / `MediaFile.download` は壊れない見込み。拒否のログ行が増える
  - ginseng-redis v2.1.1 → **v2.1.2**: URL として読めない DSN の例外にパスワードを載せない（pooza/ginseng-redis#85）。資格情報の漏れの塞ぎ
  - ginseng-piefed v0.6.1 → **v0.7.0**: `Service#api_version` を params で上書きできる・テストの直し・style v1.1.15。モロヘイヤが触る面には当たらない
- **Annict の API**: 基準（11-05）と同じ。公式アカウントの新しい投稿なし
- **chubo2**: open 9 件（#305・#309・#311・#313 などが閉じた）。ローカルが 5 本遅れていたので早送りした（infra-note の変更なし・`infra-common.md` / `infra-history.md` のみ）。Issue 棚卸し（10-25）・ドキュメント棚卸し（10-31）とも 30 日未満
- **辞書台帳**（`7985049`）: 🔴 直書き（gomander の GAS）・台帳に無い 2 行（delmulin の `pron.json` / `character/v1/detail.json`）は既知。
  **新しく 🔴 台帳に無い が 1 行: `precure.ml/api/dic/v1/tags.json`**（#4880 の手順 2 で gomander が引き始めた口。nginx は公開・取得は 🟢 2,407 語）。
  → ユーザーの依頼で、こちらがキュアスタ！の台帳の「真琴単語」の下へ「タグ」の行を足した（Sheets のコネクタ）。作り直して 🔴 が消え、転送先も一致（✓）
  🟡 は b-shock の `service.json` が 4 台とも間欠（3〜5/144・#4659 の型）、delmulin の `common.json` は 🟡 → 🟢
- **harness の upstream**: 新しいものは無い（Mastodon v5.0.0-beta.1 のまま・Misskey 2026.11.0・Akkoma v3.20.1）。`last_checked` を 11-16 へ
- **Sentry**: unresolved **26 件**（11-15 から 2 減）・**コメント 0 は 0 件**（2026-11-16 時点）。最新イベントは 1X の 11-10 23:00 のままで、確認済み

### 2026-11-15 セッション同期の記録

**本番には触っていない。**辞書台帳の生成は省いた。harness の upstream 確認は `last_checked`（11-12）から 3 日なのでスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`abf83d87`・#4914 のマージ）。open PR は #4909（#4901・Codex の指摘なし・マージ待ち）。Dependabot アラート **0 件**
- **Codex**: **#4914 に P2 が 1 件（未返信）**。`DecorationInitializeWorker#restored_decorations` が外すデコを今の `/decoration/id` で探すので、
  付ける前にデコが無かった利用者が番組中に設定のデコを変える・消すと、付けた方のデコが残る。#4912（5.48.0）の残りと同じ面なので、扱いはユーザー判断待ち
- **Issue**: 前回から増減なし
- **ginseng-\* のピン**: 11-13 と同じ 3 本のずれ（core v7.0.1・fediverse v9.0.0・redis v2.1.1）。まだ取り込んでいない
- **Annict の API**: 基準（11-05）と同じ。公式アカウントの新しい投稿なし
- **chubo2**: open 15 件（#309 が閉じ、#311〜#313 が増えた。こちらへの影響なし）。ローカルが 1 本遅れていたので早送りした（infra-note の変更なし）。棚卸しはどちらも 30 日未満
- **Sentry**: unresolved **28 件**・**コメント 0 は 0 件**（2026-11-15 時点）。最新イベントは 1X の 11-10 23:00 のままで、確認済み

### 2026-11-13 セッション同期の記録（2 回目）

**本番には触っていない。**朝の同期から半日なので、辞書台帳の生成と harness の upstream 確認（`last_checked` は 11-12）は省いた。

- **ブランチ**: `develop` は `origin/develop` と同一（`21169088`・#4908 のマージ）。open PR は #4909（#4901・CI 緑・Codex の指摘なし・マージ待ち）。Dependabot アラート **0 件**
- **Codex**: #4908・#4909 とも指摘なし。PR 本体への申し送りもなし
- **Issue**: #4910（残りのハンドラ）・#4911（メディアカタログ）を起票して 5.47.0 に載せた。5.47.0 は open 14
- **ginseng-\* のピン**: **3 本ずれた**（どれもこちらに関係がある）
  - ginseng-core v7.0.0 → **v7.0.1**: Logger の `unknown` / `add` もマスクを通す（pooza/ginseng-core#759）・cacert の更新。トークンの伏せ字の漏れなので早めに取り込みたい
  - ginseng-fediverse v8.0.0 → **v9.0.0**: こちらが出した pooza/ginseng-fediverse#337（Pleroma のトークンを `Sec-WebSocket-Protocol` で渡す）の着地。
    モロヘイヤの `PleromaService` は gem の `PleromaService` を継いでいないので、`streaming_protocols` の上書きは残す。
    上げると全サービスが `streaming_protocols` に応えるので、`Listener` の `respond_to?` の分岐は要らなくなる
  - ginseng-redis v2.1.0 → **v2.1.1**: pooza/ginseng-redis#80（DSN を `self.class.dsn` から引く）の着地。#4898 の後半（`Redis#initialize` の写しを消す）の待ちが解けた
- **Annict の API**: 基準（11-05）と同じ。公式アカウントの新しい投稿なし
- **chubo2**: open 15 件（+#309 ハドラーブロス用の CT・こちらへの影響なし）。ローカルが 5 本遅れていたので早送りした
- **Sentry**: unresolved **28 件**・**コメント 0 は 0 件**（2026-11-13 夕方時点）

### 2026-11-13 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。harness の upstream 確認は前回（11-12）から 1 日なのでスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`21161a2f`）。open PR は 0 件。Dependabot アラート **0 件**
- **Codex**: 未対応なし（直近マージ 6 本。#4903 の P2 は返信・👍 済み）。PR 本体への申し送りもなし
- **Issue**: 前回から増減なし。5.47.0 は open 12 / closed 5（#4895〜#4907 でマージ済みの Issue は develop 宛てなので、リリースで閉じる）
- **ginseng-\* のピン**: ずれなし
- **Annict の API**: 基準（11-05）と同じ。公式アカウントの新しい投稿なし（最新は 11-03）
- **辞書台帳**: **🔴 の新規なし**（直書き 1・台帳に無い 2 は既知）。vulcan / zugoga の delmulin `common.json` が 🟢 → 🟡 間欠（6/144・1/144）、delmulin `pron.json`（未使用）は台帳の取得が ReadTimeout。再生成を chubo2 へ
- **chubo2**: open 14 件で前回と同じ。差分なし。棚卸しはどちらも 30 日未満
- **Sentry**: unresolved **28 件**・**コメント 0 は 0 件**（2026-11-13 時点）。最新イベントは 1X の 11-10 23:00 で、前回確認済み

### 2026-11-12 セッション同期の記録

**本番には触っていない。**用件は Misskey 2026.11.0 の harness 検証（上の 5.47.0 の節）。辞書台帳の生成は省いた。

- **ブランチ**: `develop` は `origin/develop` と同一（`05383a94`）。open PR は 0 件。Dependabot アラート **0 件**
- **Codex**: 未対応なし（直近マージ 6 本・#4903 の P2 は返信・👍 済み）。PR 本体への申し送りもなし
- **Issue**: 前回から増減なし
- **ginseng-\* のピン**: ずれなし（#4904 / #4905 で取り込み済み）
- **Annict の API**: 前回と同じ。公式アカウントの新しい投稿なし
- **chubo2**: open 14 件。新しいものは #305（Mac に Chrome）・#307（ボットの台帳）など、こちらへの影響なし。ローカルが 11 本遅れていたので早送りした
- **Sentry**: unresolved **28 件**・**コメント 0 は 0 件**（2026-11-12 時点）。1X（CustomFeed の null byte）に 11-10 23:00 のイベントがあるが既知の再発
- **harness の upstream**: Misskey **2026.11.0** を検証して昇格（chubo2 `c6d50da`）。Mastodon は v5.0.0-beta.1 のまま、Akkoma は v3.20.1 のまま。`last_checked` を 11-12 へ

### 2026-11-10 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。harness の upstream 確認は前回（11-08）から 2 日なのでスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`1ccb6283`）。open PR は #4885（5.46 のリリース PR）・#4894 / #4895（5.47.0 の #4195 / #4196・draft）。Dependabot アラート **0 件**
- **Codex**: 未対応なし（直近マージ 5 本と open 3 本）。PR 本体への申し送りもなし
- **新しい Issue が 1 件**: #4899（ginseng-fediverse 8.0.0 / ginseng-core 7.0.0 への追随・ginseng の当番から）。同期のあと 5.47.0 へ載せた（ユーザー判断）
- **ginseng-\* のピン**: 前回から **core v6.0.0 → v7.0.0・fediverse v8.0.0・redis v2.1.0・web v4.0.0・youtube v4.0.0** が出た。
  - core v7.0.0 / fediverse v8.0.0 は #4899 の中身。⚠ fediverse 8.0.0 は `Mulukhiya::Listener` に `headers: @sns.streaming_headers` を足さないと、Misskey は黙って匿名で繋がる
  - redis v2.1.0 は再送・失敗のログに command とキーの頭が載る（`Logger` に当たる）。#4898 が Redis の上書きを触るので、そこで一緒に見る → **② 5.47.0**
  - web v4.0.0 / youtube v4.0.0 は major だが、中身は style の参照と ginseng-core の床（>=1.23.1）の宣言だけ → **③ 見送り**（#4896 で core を上げるときに一緒に上げてよい）
- **Annict の API**: 前回と同じ（`rails/app/graphql` は 10-17、Go 側は API の 4 ディレクトリ）。公式アカウントの新しい投稿なし
- **辞書台帳**: **🔴 の新規なし**。delmulin の `pron.json` が ⚪ 他所のみ → 🟡 未使用（窓の中に他所からの取得が無かっただけ）。再生成を chubo2 へ（`a75c31c`）
- **chubo2**: open 15 件（前回 16）。新しいものは #302（workstation レシピ）・#296・#291・#290・#289 など、どれもこちらへの影響なし。Issue 棚卸し 10-25・ドキュメント棚卸し 10-31 でどちらも 30 日未満
- **Sentry**: unresolved **29 件**・**コメント 0 は 0 件**（2026-11-10 時点）。最新イベントは前回確認済みの -34 / -2F（11-07 08:23 JST）で、新しいイベントなし

### 2026-11-08 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。

- **ブランチ**: `develop` は `origin/develop` と同一（`c339bab6`）。open PR は #4885（5.46 のリリース PR）・#4894 / #4895（5.47.0 の #4195 / #4196・draft）。Dependabot アラート **0 件**
- **Codex**: 未対応なし（直近マージ 5 本と open 3 本。#4891 の P2 は返信・👍 済み）。PR 本体への申し送りもなし
- **Issue**: 前回から増減なし。#4896・#4897 は同期のあと 5.47.0 へ載せた（ユーザー判断）
- **ginseng-\* のピン**: 前回からの変化は **postgres v2.0.2 → v2.0.3** だけ（`QueryTemplate#params=` が引数の Hash を書き換えなくなった・pooza/ginseng-postgres#118、上書きへの印・pooza/ginseng-style#149）。
  モロヘイヤの `Mulukhiya::QueryTemplate` は `escape` と `dir` を差し替えるだけで、`params=` を渡したあとの Hash を読み直す箇所も無い（`announce_handler` / `mention_handler` の `params=` は `Template` 側）→ **③ 見送りのまま**（#4896 で core を上げるときに一緒に上げてよい）。core v6.0.0（#4896）・style v1.1.15 は 11-07 の判断（② #4896）のまま
- **Annict の API**: 前回と同じ（`rails/app/graphql` は 10-17、Go 側は API の 4 ディレクトリ）。公式アカウントの新しい投稿なし
- **辞書台帳**: **🔴 の新規なし**。状態の列は変化なし（取得回数だけ動いた）。再生成を chubo2 へ（`7f886f3`）
- **chubo2**: open 16 件（前回 15）。増えたのは #299（ginseng-\* 由来の上書きの洗い出し・`/ginseng:audit-overrides`）で、#4898 の chubo2 版。こちらへの影響なし。Issue 棚卸し 10-25・ドキュメント棚卸し 10-31 でどちらも 30 日未満
- **Sentry**: unresolved **29 件**・**コメント 0 は 0 件**（2026-11-08 時点）。最新イベントは前回確認済みの -34 / -2F（11-07 08:23 JST の Redis 再起動）で、新しいイベントなし
- **harness の upstream**（前回 11-04 から 4 日）: 新しい stable・RC なし。Mastodon は v5.0.0-beta.1 のまま、Misskey は prerelease の **2026.11.0-alpha.0（11-06）** が出た、Akkoma は v3.20.1 のまま。`last_checked` を 11-08 へ

### 2026-11-07 セッション同期の記録

**本番には触っていない**（辞書台帳の生成と gomander の syslog の確認で、本番へ SSH した読み取りのみ）。harness の upstream 確認は前回（11-04）から 3 日なのでスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`cbcf01c4`）。open PR は #4885（5.46 のリリース PR）・#4894 / #4895（5.47.0 の #4195 / #4196・draft）。Dependabot アラート **0 件**
- **Codex**: 未対応なし（直近マージ 5 本と open 3 本）。PR 本体への申し送りもなし
- **新しい Issue が 2 件・どちらもマイルストーン無し**: #4896（ginseng-core 6.0.0 への追随・ginseng の当番から）と #4897（Apple Music の MV の URL が短縮されない・makoto2 のリリース前レビューの緑）。箱はユーザーが決める
- **ginseng-\* のピン**: **core v5.0.0 → v6.0.0（major・#4896）**。既定の経路でもリダイレクトを自前で追う。メディアの添付が再送するようになる点と、リダイレクトのホップごとのログ行が増える点が、モロヘイヤが触る面（`HTTP`）に当たる。
  ginseng-style は v1.1.15 へのずれ（rubocop 1.92 系への更新・同期スキルの追加など）。lint の結果が変わりうるので、core v6.0.0 と一緒に上げる → **② #4896 で**。postgres / redis / web / youtube は 11-06 の判断（③ 見送り）のまま
- **Annict の API**: 前回と同じ（`rails/app/graphql` は 10-17、Go 側は API の 4 ディレクトリ）。公式アカウントの新しい投稿なし
- **辞書台帳**: **🔴 の新規なし**。状態の列は変化なし（取得回数だけ動いた）。再生成を chubo2 へ（`d54b109`）
- **chubo2**: open 15 件（前回 17）。新しいものは #298（Node.js の lint を Biome の共有設定へ）で、こちらへの影響なし。Issue 棚卸し 10-25・ドキュメント棚卸し 10-31 でどちらも 30 日未満
- **Sentry**: unresolved **29 件**・**コメント 0 は 0 件**（2026-11-07 時点）。-34（count=21）と -2F（count=65）に新しいイベント。
  gomander・5.45.0・Sidekiq で、**2026-11-07 08:23:42 JST の 1 秒間だけ**。直前に `mastodon` ユーザーが sudo で `service redis restart` を打っていて、再起動後は 8.10.2 製の RDB を 8.10.3 が読んでいる＝ Redis の pkg 更新に伴う手動の再起動。一過性・対応不要（両方にコメント済み）

### 2026-11-06 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。harness の upstream 確認は前回（11-04）から 2 日なのでスキップ（参考に覗いた範囲では、Mastodon は v5.0.0-beta.1 が最新で RC はまだ・Misskey は 2026.10.2-alpha.0 のまま）。

- **ブランチ**: `develop` は `origin/develop` と同一（`d2011602`）。open PR は #4885（5.46 のリリース PR・draft）だけ。Dependabot アラート **0 件**
- **Codex**: 未対応なし（直近マージ 6 本と open 1 本。#4891 の P2 は返信・👍 済み）。PR 本体への申し送りもなし
- **マイルストーン**: 5.46.0 は変化なし（Mastodon 5.0 RC 待ち）
- **ginseng-\* のピン**: postgres v2.0.1 → v2.0.2・redis v2.0.8 → v2.0.9・web v3.0.4 → v3.0.5・youtube v3.0.2 → v3.0.3 のずれ。
  中身はどれも ginseng-style の参照の更新と、`TestCase` の load / names / dir の写しを消して ginseng-core のものを使う変更だけ（各 gem の `test_case.rb`）。
  **モロヘイヤが触る面に当たらない → ③ 見送り**（次にこれらの gem を上げる用事ができたときに一緒に上げる）。core / fediverse / piefed / style は最新
- **Annict の API**: 前回と同じ（`rails/app/graphql` は 10-17、Go 側は API の 4 ディレクトリ）。公式アカウントの新しい投稿なし
- **辞書台帳**: **🔴 の新規なし**。gomander の `fairy.json` と shallu の b-shock `common.json` が 🟡 → 🟢。delmulin の `pron.json` が 🟡 未使用 → ⚪ 他所のみ。再生成を chubo2 へ（`84c0e34`）
- **chubo2**: open 17 件（前回 16）。増えたのは #297（seas の MINC のバックアップ先）で、こちらへの影響なし。Issue 棚卸し 10-25・ドキュメント棚卸し 10-31 でどちらも 30 日未満
- **Sentry**: unresolved **29 件**・**コメント 0 は 0 件**（2026-11-06 時点）。最新イベントは前回確認済みの -38（10-29）で、新しいイベントなし

### 2026-11-05 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。harness の upstream 確認は前回（11-04）から 1 日なのでスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`fae63fe7`）。open PR は #4885（5.46 のリリース PR・draft・CI 緑）だけ。Dependabot アラート **0 件**
- **Codex**: 未対応なし（直近マージ 5 本と open 1 本。どれも指摘なし）。PR 本体への申し送りもなし
- **マイルストーン**: 5.46.0 は 9 件すべて open。マイルストーン無しは on-hold の 7 件だけ
- **ginseng-\* のピン**: 前回から 2 本が進んだ。
  - **core v4.3.0 → v5.0.0（major）**: 文字列の key=value とパスワードの無い userinfo を伏せる（#661 / #717）、資格情報として読む名前を足す（#718・破壊的）。
    破壊的変更は `RedirectGuard` を挿した口で `X-Admin-Key` などのヘッダ・`private_token` などのクエリを持つ要求の 3xx を `GatewayError` にするもの。
    向こうの調べではモロヘイヤはこれらの名前を送っていない → **② #4876 と一緒に 5.46.0 で v5.0.0 まで上げる**
  - **fediverse v7.0.1 → v7.1.0**: `MastodonService.escape_sigils` を足した（#321）。モロヘイヤは `escape_sigils` / `sanitize_status` を呼んでいない＝**触る面に当たらない** → **② #4875 と一緒に 5.46.0 で**
  - piefed・postgres・redis・web・youtube は前回と同じ（判断は 10-30 のまま）
- **Annict の API**: `rails/app/graphql` は前回と同じ（10-17）。⚠ **Go 側に REST API V2 の土台が入った**（11-04・`go/internal/apihandler` ほか。
  フィーチャーフラグの裏で、作品・エピソード・anime・旧 ID の変換・OpenAPI 記述の読み取りだけ）。記録・感想の口は無く、**今のモロヘイヤには影響なし**。
  同期手順の基準を更新した。公式アカウントの新しい投稿は 2 件（11-02 Annict DB のエピソード手動登録・11-03 二要素認証）で、API には関わらない
- **辞書台帳**: **🔴 の新規なし**（直書き・台帳に無い はどれも既知）。gomander の `fairy.json` と shallu の b-shock `common.json` が 🟢 → 🟡（間欠 1/144）、vulcan の delmulin `common.json` が 🟡 → 🟢。delmulin の `pron.json` が ⚪ → 🟡 未使用。再生成を chubo2 へ（`215f13a`）
- **chubo2**: open 16 件（前回 19）。増えたのは #295（writersbase-tools v1.12.0）/ #296（常時起動の見張り）で、こちらへの影響なし。ドキュメント棚卸しは 10-31 で 30 日未満
- **Sentry**: unresolved **30 件**・**コメント 0 は 0 件**（2026-11-05 時点）。最新イベントは前回確認済みの -38（10-29）で、新しいイベントなし

**同期のあとの判断（ユーザー・2026-11-05）**:

- 5.46.0 は Mastodon 5.0 の stable を待たない。5.46.0 のほかの Issue が片付いた時点で出ていなければ、#4850 / #4851 は 5.47.0 へ送る
- ginseng-core は #4876 で **v5.0.0** まで、ginseng-fediverse は #4875 で **v7.1.0** まで上げる
- #4734（HEIF）は 5.47.0 のまま
- #4880（`dic.json` を related 形式へ）は、着手時の実測次第で 5.47.0 へ先送りしてよい
- #4851 は移植を待たずに 2 項目を dev24 で見た（[結果](https://github.com/pooza/mulukhiya-toot-proxy/issues/4851)）。コマンド投稿の DM は新 UI のホームとプロフィールから消える（予想どおり）。
  dev24 では info からの通知 DM が通知リクエストへ振り分けられた（Mastodon 4.3 の通知ポリシー・5.0 の変更ではない）。
  **本番は `mastodon_follow`（毎時）で全員が info をフォローしているので起きない**（ユーザー指摘）。
  ⚠ **ステージングには `mastodon_follow` が無い**ので、通知 DM を確かめるときは先に test から info をフォローしておく

### 2026-10-31 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。harness の upstream 確認は前回から 1 日なのでスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`c25e1a4b`）。Dependabot アラート **0 件**
- **open PR 4 件**（いずれも CI 緑・Codex 指摘なし）: #4877（#4854）/ #4878（#4860）/ #4879（手順 12 の掃除）/ #4881（5.45 のリリース PR・draft）
- **Codex**: 未対応なし（直近マージ 8 本と open 4 本）。PR 本体への申し送りもなし
- **ginseng-\* のピン**: 前回と同じ 7 本のずれ（core v4.3.0 / fediverse v7.0.1 / piefed v0.6.1 / postgres・redis・web・youtube は patch）。判断は 10-30 のまま
- **Annict の API**: 前回と同じ（`rails/app/graphql` の最新は 10-17・公式アカウントの最新は 10-25）
- **辞書台帳**: **🔴 の新規なし**。vulcan の delmulin `common.json` が 🟢 → 🟡（間欠 1/144）
- **chubo2**: open 19 件（前回 18）。増えたのは #293（pve の再起動とカーネル更新）
- **Sentry**: unresolved **31 件**・**コメント 0 は 0 件**（2026-10-31 時点）。最新イベントは前回確認済みの -38（10-29）で、新しいイベントなし

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。harness の upstream 確認は前回から 2 日だが、Mastodon v4.7.4 が出たので回した（下記）。chubo2 の Issue 棚卸し（10-25）はスキップ。

- ✅ **Mastodon v4.7.4（10-29 リリース）の互換性を確認し、verified を昇格した**（ユーザー依頼）。develop `ac1f316d` で
  `TestHarness: controller=mastodon url=http://localhost:3000` 1869 tests・**0 failures / 0 errors**・158 omissions。
  差分にマイグレーション無し・モロヘイヤに効く変更なし（詳細は harness-verified-versions.yaml）。harness は `stop.sh` で止めた
- **ブランチ**: `develop` は `origin/develop` と同一（`ac1f316d`）。open PR **0 件**・Dependabot アラート **0 件**
- **Codex**: 未対応なし（直近マージ 8 本。#4867 の P1・P2、#4870 の P2 とも返信・👍 済み）。PR 本体への申し送りもなし
- ⚠ **マイルストーン無しの Issue が 3 件増えた**（10-28 23:40Z・ginseng-\* 当番からの告知）: #4874（ginseng-piefed 0.5.0）/ #4875（ginseng-fediverse 6.0.1）/ #4876（ginseng-core 4.3.0 で `TestCase.load` の写しを消せる）。→ **3 件とも 5.46.0 へ**（ユーザー判断: 緊急性なし。漏れる先は運用者だけが読めるログで、問い合わせる相手は信頼できる姉妹サーバーだけ）。
  fediverse は 7.0.1 まで上げる案を #4875 にコメントした（7.0.0 の破壊的変更は `RemoteTagHandler` の rescue で受けられる）。piefed 0.6 系は、アカウントのオブジェクトがジョブごとに作り直されるかを着手時に確かめる
- **ginseng-\* のピン**: 7 本ずれ。core v4.2.0 → v4.3.0（#4876）/ **fediverse v6.0.0 → v7.0.1（major・`fix!: MulukhiyaService もリダイレクトのガードを通す`（#320）。告知 Issue は 6.0.1 の #4875 だけ）** / piefed v0.4.1 → v0.6.1（#4874 の先・ログイン失敗でログインし直さない）/
  postgres・redis・web・youtube は patch（ginseng-style の参照と、テストの `TestCase.load` の写しを消しただけ＝**見送り**・実害なし）
- **Annict の API**: 前回と同じ（`rails/app/graphql` の最新は 10-17・公式アカウントの最新は 10-25 の規約の告知）
- **辞書台帳**: **🔴 の新規なし**。vulcan の delmulin `common.json` が 🟡 → 🟢。再生成を chubo2 へ（`7bcc12a`）
- **chubo2**: open 18 件（前回 15）。増えたのは #289〜#292（DMARC・DNS・miki のシークレット・MAKOTO ライブ週末の apt 凍結）で、こちらへの影響なし
- **Sentry**: unresolved **32 件**・**コメント 0 は 0 件**（2026-10-30 時点）。**-38 に 10-29 の新しいイベント 5 件**（instance-20220704-2044 の 5.43.0 で 2 件・きゅあすきーの 5.44.0 で 3 件。どちらも 1 秒以内の Redis 接続拒否＝更新に伴う再起動の起動順）。count=11 で判断をコメントした

### 2026-10-28 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。chubo2 の Issue 棚卸し（10-25）はスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`fc507620`）。open PR **4 件**（#4862・#4863・#4870 ＝ 5.45.0、#4868 ＝ dependabot の rack-test）・Dependabot アラート **0 件**
- ⚠ **Codex: PR #4870 に未返信の P2 が 1 件**（10-25 22:45Z）。`/service/annict/works` に `format: regex` を付けたまま検査の効く場所へ移したので、
  括弧の閉じていない作品名などが設定エラーになる（値は GraphQL の titles と `include?` に渡す文字列で、正規表現ではない）。
  指摘は正しい → `a7f05fd0` で外して push、返信・👍 済み（P2 なので `@codex review` はしない）。`rake yaml:lint` 通過
- 🔴 **bundler-audit が sanitize 7.0.0 の新しい advisory（GHSA-wgw9-qhqg-8hv5・CSS のネストで許可リストをすり抜ける・7.0.1 で修正）を出している。**
  ginseng-core（`>= 6.0.2`）経由。Dependabot のアラートはまだ立っていない。develop の `rake lint` がこれで落ちていた → ✅ **同日 7.0.1 へ上げた（develop へ直接・ユーザー承認）**。`rake lint` 脆弱性なし・`rake test` 1795 tests・0 failures / 0 errors
- **マイルストーン**: 前回と同じ（5.45.0 は Issue 8 件＋PR 4 件、5.46.0 は 2 件）。on-hold 以外でマイルストーン無しは 0 件
- **ginseng-\* のピン**: 前回と同じ（ginseng-core v2.4.2 → v4.2.0 ＝ #4862 を 5.45.0 で v4.2.0 へ）
- **Annict の API**: 前回と同じ（`rails/app/graphql` の最新は 10-17・公式アカウントの最新は 10-25 の規約の告知）
- **辞書台帳**: **🔴 の新規なし**（直書き 1・台帳に無い 2 は既知）。🟡 の増減のみ。再生成を chubo2 へ（`3dd81c1`）
- **harness upstream**: 新しい版なし（Mastodon v4.7.3 / Misskey 2026.10.1）。`last_checked` を 10-28 に
- **chubo2**: open 15 件（前回と同じ）
- **Sentry**: unresolved **32 件**・**コメント 0 は 0 件**（2026-10-28 時点）。前回の同期以降の新しいイベントはなし（最新は -31 の 10-23T22:35Z）

### 2026-10-26 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。harness の upstream 確認（10-24）と chubo2 の Issue 棚卸し（10-25）はスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`58a0a31e`）。open PR **5 件**（#4866・#4867 ＝ 5.44.0、#4862・#4863 ＝ 5.45.0、#4868 ＝ dependabot の rack-test）・Dependabot アラート **0 件**
- ⚠⚠ **Codex: PR #4867 に未返信の P1・P2 があった**（10-25 16:15Z）。直して `7d19e82c` で push、返信・👍・`@codex review` 済み
  - **P1**: 辞書の鍵（`?key=`）がリクエストログ（パースした params）に平文で残る。`/logger/mask_query_params` の `key` は URL の文字列にしか効かない → `SCRUBBED_LOG_PARAMS` に `key`。
    ⚠ **10-26 に `?key=` を足してから、配る側（gomander / zugoga）の syslog には鍵が平文で書かれている**（5.43.0 のまま）。nginx の access log も同様の見込み。→ **作り直さない**（ユーザー判断・上の 5.44.0 の節）
  - **P2**: スキーマの最短 16 文字が効いていない（スキーマはトップレベルの `/annict/*`、設定は `/service/annict/*`）。`service` に properties を足すと `Config#audit` がほかの `/service/*` を unknown_keys にするので、
    **実行時に 16 文字未満の鍵を無視**し、効かない記述を消した。⚠ **スキーマの `annict:` の枝はまるごと同じ状態**（`dictionary/cache/*`・`episodes`・`oauth` も検査されていない・2020 年の名残）→ ユーザー判断で対応: **#4869 / PR #4870（5.45.0）**。spotify / peer_tube も同じ状態だった
  - `rake lint` 通過・`rake test` 1791 tests・0 failures / 0 errors（harness の Redis で回して下ろした）
- **マイルストーン**: 前回と同じ（5.44.0 は #4865 ＋ PR 2 件、5.45.0 は Issue 7 件＋PR 2 件、5.46.0 は 2 件、5.43.0 は open 5 件）。on-hold 以外でマイルストーン無しは 0 件
- **ginseng-\* のピン**: 前回と同じ（ginseng-core v2.4.2 → v4.2.0 ＝ #4862 を 5.45.0 で v4.2.0 へ）
- **Annict の API**: 前回と同じ（`rails/app/graphql` の最新は 10-17・公式アカウントの最新は 10-25 の規約の告知）
- **辞書台帳**: **🔴 の新規なし**（直書き 1・台帳に無い 2 は既知）。🟡 の増減のみ。台帳に鍵は出ていない。再生成を chubo2 へ（`089aaf6`）
- **chubo2**: open 15 件（前回 16）。infra-note の更新は Kuma・dqdai の監視まわりで、こちらへの反映なし
- **Sentry**: unresolved **34 件**・**コメント 0 は 0 件**（2026-10-26 時点）。前回の同期以降の新しいイベントはなし（最新は -31 の 10-23T22:35Z）

### 2026-10-25 セッション同期の記録（2 回目・#4865 の計画のあと）

**本番には触っていない**（18:02 JST。辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。harness の upstream 確認（10-24）はスキップ。chubo2 の Issue 棚卸しは向こうで 10-25 に済んでいる。

- **ブランチ**: `develop` は `origin/develop` と同一（`a7929fee`）。open PR **2 件**（#4862・#4863。5.44.0 を出すまでマージしない）・Dependabot **0 件**。`feature/4865-annict-terms`（`21c811c0`）はローカルのみ（capsicum v2.6 待ち）
- **Codex / 申し送り**: #4852・#4855・#4856・#4858・#4859 は完了。#4862・#4863 は要約だけで行の指摘なし
- **マイルストーン**: 5.44.0（割り込み）は #4865 の 1 件。5.45.0 は Issue 7 件＋PR 2 件、5.46.0 は 2 件。5.43.0 は open 5 件のまま（ユーザーがクローズする予定）
- **ginseng-\* のピン**: **ginseng-core に v4.2.0 が出た**（#4862 は v4.1.0）。差分は CommandLine が実行中に ENV を差し替えない修正（pooza/ginseng-core#710・カスタムフィードの実行に当たる）と、テスト中の exit を失敗にする修正。**② #4862 を 5.45.0 で v4.2.0 へ上げて取り込む**
- **Annict の API**: `rails/app/graphql` の 10-17 のコミットは人物（キャスト・スタッフ）の絞り込みで、モロヘイヤは引かないので影響なし。公式アカウントは 10-25 に規約とレート制限の告知（＝ #4865）。同期手順の基準を更新した
- **辞書台帳**: **🔴 の新規なし**（直書き 1・台帳に無い 2 は既知）。🟡 の増減のみ。再生成を chubo2 へ（`1f7fe66`）
- **chubo2**: open 16 件（棚卸しで 22 → 16）
- **Sentry**: unresolved **34 件**・**コメント 0 は 0 件**（2026-10-25 18:00 JST 時点）。前回の同期以降の新しいイベントはなし

### 2026-10-25 セッション同期の記録

**本番には触っていない**（日曜 05:56 JST・ニチアサ窓の前。辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。chubo2 の Issue 棚卸し（10-02・23 日）と harness の upstream 確認（10-24）はスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`02be0ffe`）。open PR **0 件**・Dependabot **0 件**
- **Codex / 申し送り**: #4849・#4852・#4855・#4856・#4858・#4859 とも完了（前回から新しいマージなし）
- **マイルストーン**: 5.43.0 は open 5 件のまま（ユーザーがクローズする予定）。5.44.0 は open 6 件・**`config/application.yaml` のバンプは未着手**
- **ginseng-\* のピン**: 前回と同じ（ginseng-core v2.4.2 → v4.1.0 ＝ #4848、ginseng-piefed v0.4.0 → v0.4.1 ＝ 5.44.0 の頭で取り込む）
- **Annict の API**: 前回と同じ（`rails/app/graphql` の最新は 10-17・公式アカウントは 10-06 のまま）
- **辞書台帳**: **🔴 の新規なし**（直書き 1・台帳に無い 2 は既知）。🟡 は gomander の `precure.ml/api/dic/v1/dic.json` が 4/143 → **17/143** に増えた（#4659 の型）。再生成を chubo2 へ（`7a04e60`）
- **chubo2**: open 22 件（前回と同じ）。作業ツリーはクリーン
- **Sentry**: unresolved **34 件**・**コメント 0 は 0 件**（2026-10-25 時点）。前回の同期以降に発生したイベントはなし（最新は -31 の 10-23T22:35Z）

### 2026-10-24 セッション同期の記録（2 回目・5.43.0 の本番デプロイ後）

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。chubo2 の Issue 棚卸し（10-02・22 日）と harness の upstream 確認（10-23）はスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`23f74599`）。open PR **0 件**・Dependabot **0 件**
- **Codex / 申し送り**: #4849・#4852・#4855・#4856・#4858・#4859 とも完了（行コメントは #4852 の 1 件で返信・👍 済み。他は要約コメントのみ・`pooza` の申し送りなし）
- **マイルストーン**: 5.43.0 は closed 13 / **open 5（#4853 / #4845 / #4838 / #4677 / #4566）＝ユーザーがクローズする予定**。閉じたらマイルストーンを閉じ、5.43.0 の節の「Issue 4 件は open のまま」を直す。5.44.0 は open 6 件
- **ginseng-\* のピン**: ginseng-core v2.4.2 → **v4.1.0**（#4848）と、新たに **ginseng-piefed v0.4.0 → v0.4.1**。
  piefed は login の排他（並んだスレッドがそれぞれログインしていた・pooza/ginseng-piefed#32 / #34）のみ＝**② 5.44.0 の頭の `bundle update --bundler` と別に `bundle update ginseng-piefed` で取り込む**
- **Annict の API**: 10-23 と同じ（`rails/app/graphql` の最新は 10-17・公式アカウントは 10-06 のまま）
- **辞書台帳**: **🔴 の新規なし**。🟡 は #4659 の型の入れ替わり。再生成を chubo2 へ（`2cb4c01`）
- **chubo2**: open 22 件（前回 24）。作業ツリーの別セッションの変更は無くなっていた

#### Sentry（2 回目）

- unresolved **34 件**・**コメント 0 は 0 件**（2026-10-24 時点）
- -31（count=3・2026-10-24 時点）の最新は 10-23T22:35Z・shallu・**release 5.42.0**＝デプロイ前。tomato 側で原因特定済み（コメントあり）。**5.43.0 のデプロイ後の新規は 0 件**

### 2026-10-24 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。chubo2 の Issue 棚卸し（10-02・22 日）と harness の upstream 確認（10-23）はスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`8e0e0028`）
- **Dependabot**: open アラート **0 件**
- **open PR**: **#4852（#4838）・#4849（#4845）とも CI 緑（mastodon / misskey）・Codex の指摘は返信・👍 済み＝マージ待ち**
- **Codex / 申し送り**: #4840〜#4844・#4849・#4852 とも完了（未返信・リアクション漏れなし・`pooza` の申し送りなし）
- **マイルストーン**: 5.43.0 は open 5 件（#4853 / #4845 / #4838 / #4677 / #4566）、5.44.0 は open 5 件（#4854 を含む）。on-hold 以外でマイルストーン無しは 0 件
- **ginseng-\* のピン**: ginseng-core v2.4.2 → v4.0.0 のずれのみ（#4848・5.44.0 の判断どおり）
- **Annict の API**: 10-23 と同じ（`rails/app/graphql` の最新は 10-17・公式アカウントは 10-06 のまま）
- **辞書台帳**: **🔴 死亡 0**。🔴 直書き（gomander の GAS）・🔴 台帳に無い 2 行は既知のまま。🟡 は #4659 の型の入れ替わり。再生成を chubo2 へ（`d47d678`）
- **chubo2**: open 24 件（前回 23）。新規は #288（Ubuntu の nvm 台の Node を 10 月のセキュリティリリースへ）。#286（Ruby 4.0.9 を rbenv に）は open のまま＝ #4853 はサーバー待ち。
  ⚠ 作業ツリーに別セッションの変更（`config/node/*.yaml` 4 本・`tools/weekly-update.rb`）があるので触っていない

#### Sentry

- unresolved **34 件**（-1X を resolve した後）。**コメント 0 は 0 件**（2026-10-24 時点）
- ✅ **-1X（count=394・2026-10-24 時点）**: 最後は 10-23T00:57Z のまま約 1.5 日再発なし → **resolve**（Sentry にコメント）。再発したら URL の移転・再閉鎖を疑う
- -J（count=168）・-38（count=6）・-2X（count=585）とも 10-23 から増えていない（2026-10-24 時点）

### 2026-10-23 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。chubo2 の Issue 棚卸し（10-02・21 日）はスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`a527a0e7`）
- **Dependabot**: open アラート **0 件**
- **open PR**: **#4849（#4845）は CI 緑（mastodon / misskey）・MERGEABLE・Codex 指摘なし＝引き続きマージ待ち**
- **Codex / 申し送り**: #4840〜#4844・#4849 とも完了（未返信・リアクション漏れなし）
- **ginseng-\* のピン**: ginseng-core v2.4.2 → v4.0.0 のずれのみ（#4848・5.44.0 の判断どおり）
- **Annict の API**: 10-18 と同じ（`rails/app/graphql` の最新は 10-17・公式アカウントは 10-06 のまま）
- **辞書台帳**: **🔴 死亡 0**。🔴 直書き（gomander の GAS）は既知の 1 行で、今回 1/144 の間欠。🟡 は #4659 の型の入れ替わり。再生成を chubo2 へ（`7751789`）
- **harness upstream**: 新しい版なし（Mastodon v4.7.3 / Misskey 2026.10.0。Misskey 2026.10.1-alpha.1 は alpha）。`last_checked` を 10-23 に
- **chubo2**: open 22 件（前回 21）。新規は #284（FreeBSD の Node を 10 月のセキュリティリリースへ・pkg 待ち。vulcan は 26.12.1 済み `f7cb78d`）

#### Sentry

- unresolved **35 件**。**コメント 0 は 0 件**（2026-10-23 時点）
- ⚠ **-1X（count=349・前回 10-18 は 110）**: 増分の 238 件は **zugoga で 2026-10-22T01:27Z から 5 分おきに継続中**。
  カスタムフィードが `www.dqdai-official.com:443` へつなげない（Connection refused）。手元からも 443 が拒否される＝**相手のサイトの停止**。
  対応なし・復旧待ち（Sentry にコメント）。復旧後も止まらなければ URL の移転を疑う。残り 1 件は gomander の 502（一過性）。
  停止の理由は **PHP2Shell**（CVE-2026-109618 / 109619・PHP 本体の未認証 RCE・修正版は 10-21 14:00 UTC）への対応で
  ポータル（PHP）を閉じている可能性が高い（ユーザー指摘）。拒否の開始は修正版公開の約 11 時間後で時刻が合う。閉鎖が長引くことはありうる
  → **同日 2 回目の同期（08:45Z）で復旧を確認**: count=394・最後は 00:57Z。サイトは 200。再発しなければ次の同期で resolve を検討（Sentry にコメント）

#### 同日 2 回目の同期（08:45Z）

- **新規 Issue #4853（Ruby 4.0.9・Onigmo の CVE 4 件）**: ginseng-style 側のセッションが 07:21Z に起票（pooza/ginseng-style#131 の配布）。
  マイルストーンが無かったので **5.43.0 に載せた**。⚠ **順番はサーバーが先**（chubo2#286 で rbenv に 4.0.9 を入れてから `.ruby-version` の PR）。
  🔴 当たりは `RemoteDictionary#create_pattern`（遠隔の辞書の語でパターンを組む・語が長いほど繰り返しが増える）
  → ✅ **確認の結果、当たりなし**（#4853 にコメント・ginseng-style#131 へ申し送り）。4.0.9 の修正（ruby/ruby@c3c8863acd）が止めたのは
  range repeat / null check の ID だけで、`.?` と `[あぁ]` はどちらも使わない。メタ文字は全部 `.? ?` になるので辞書の語からは作れない。
  公開の辞書 15 本・8,230 語で記号の最大は 9 個。**語の長さの上限は不要。**残りは `.ruby-version` をサーバーの後で上げることだけ
- **PR #4852**: Codex の P2（チェックリストが Mastodon のテーブルしか案内していない）を `6441983f` で直して返信・👍。CI は両系とも緑
- **辞書台帳**: 前回と同じ（🔴 死亡 0・直書きは既知の 1 行）。chubo2 へ `6f574ec`
- **chubo2**: open 23 件。新規は #285（kues の後始末）・#286（Ruby 4.0.9 を rbenv に）。⚠ 作業ツリーに別セッションの変更（`config/node/*.yaml` 8 本）があるので触っていない
- その他（Dependabot 0・Codex の取りこぼし 0・Sentry のコメント 0 は 0・ピン・Annict）は 1 回目と同じ
- -J（count=168）の増分は他者サーバー（`server_name=mulukhiya`・5.37.1）の Redis 接続拒否（10-19 / 10-21）。族の判断（09-02）は据え置き

### 2026-10-20 セッション同期の記録

**本番には触っていない。**急ぎの件の確認に絞った簡易同期（辞書台帳・Annict・chubo2 の棚卸しは省略。harness の upstream は `last_checked` から 2 日でスキップ）。

- **ブランチ**: `develop` は `origin/develop` と同一（`db026e8b`）
- **Dependabot**: open アラート **0 件**
- **Mastodon 5.0**: 上流はタグなし（main は `5.0.0-alpha.1`、beta は 10-20 以降・stable は「数週間後」）。pooza/mastodon はマイルストーン 5.0.0 で新 UI への移植を始めている。
  モロヘイヤ側は **#4850**（harness で beta → RC → stable を検証）と **#4851**（フォークが呼ぶ面の形を保ち、移植後にステージングで通しで確認・DM がタイムラインから外れる影響）を起票し 5.44.0 へ。
  5.0 にこちらから取りに行く新機能はほぼ無い（ハッシュタグフィードは 5.1〜5.2 予定・中身が見えたら検討）
- **open PR**: **#4849（#4845）は CI 緑・Codex 👍（指摘なし）＝マージ待ち**
- **Codex**: #4840〜#4844 は全件返信・リアクション済み。#4849 は指摘なし
- **Sentry**: unresolved **35 件**。コメント 0 は 1 件 → 判断を書いて 0 件（2026-10-20 時点）。
  **-38（新規・count=6）**: 他者サーバー `instance-20220704-2044`（5.42.0）の Sidekiq で 10-19 15:55Z の 1 秒間だけ Redis 接続拒否。先方の Redis 再起動と見られる一過性
- **ginseng-\* のピン**: ginseng-core v2.4.2 → v4.0.0 のずれのみ（#4848・5.44.0 で取り込み済みの判断どおり）
- **chubo2**: open 21 件（前回 18）。新規 #279〜#283 はいずれもモロヘイヤの急ぎではない
  （#283 は 10-17 の `pkg upgrade` で lmdb0 が消えた件＝PowerDNS / Samba 側）

### 2026-10-18 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。日曜 13:30 JST・ニチアサ明けに実施。
chubo2 の Issue 棚卸し（10-02・16 日）はスキップ。

- **ブランチ**: 作業は `feature/4566-pleroma-controller`（PR #4844）。`develop` は `origin/develop` と同一（`e2873ff5`）・CI `success`
- **Dependabot**: open アラート **0 件**
- **open PR**: #4842（#4677）/ #4844（#4566）
- **Codex / 申し送り**: #4840 / #4841 / #4843 は完了（#4841 / #4843 は指摘なし）。#4842 は 4 件とも返信・リアクション済み
  （10-15 の `@codex review` の後、新しい指摘は来ていない）。
  ⚠ **#4844 に 10-16 00:32Z の指摘 2 件が未返信だった**:
  - P1 `Pleroma::HashTag` に `values` が無く、`HashTagMethods#to_h` が落ちる（`/feed/list`・`Pleroma::Status#to_h` が 500）。
    v4 では `to_h` を上書きしていたのが、戻したときに落ちていた。→ 空の `values` を足して直した（`3c442f23`・テストは修正前に落ちることを確認）。返信・リアクション・`@codex review` 済み
  - P2 README は `pleroma/` に `local.yaml` があると書いているが、`config/.gitignore` の `local.*` で**未追跡**（mastodon / misskey は強制追加されている）。
    手元には在る。⚠ `git add -f` はオートモードに止められたので、ユーザー判断待ち
- **5.43.0**: open 6 件 / closed 2 件（#4685 / #4233）。⚠ **#4722 は PR #4843 で済んだが open のまま**（develop へのマージでは閉じない）。
  #4375 / #4323 は vulcan の 24 時間観測（〜10-17 06:30）が明けた＝クローズ待ち
- **ginseng-\* のピン**: ⚠ **ginseng-core が v2.4.2 → v3.0.0（10-15・major・security 4 件）**。モロヘイヤが触る面（`HTTP` / `Logger`）に当たる:
  `guard_redirects!` で資格情報つきと見なす要求が増える（`follow_redirects:` を明示している呼び出しは従来どおり）、ログのマスク範囲の拡大。
  `CommandLine#secrets=` に Hash を渡す箇所・外された定数の参照はモロヘイヤに無い。同日 v4.0.0 も出た。
  → **② 次の版で取り込む**（緊急性なし・ユーザー判断）。取り込むときの最新 major を入れる（#4848・5.44.0）
- **chubo2**: open 18 件（前回 25）。#269 / #270 / #273 / #274 / #275 / #276 / #277 / #278 が close。
  🔴 **#277: 10-17 朝、gomander の `pkg upgrade` で ports の openssl が 3.0 → 3.5 に上がり、rbenv の Ruby が起動しなくなった**
  （Mastodon / モロヘイヤ / cure-api）。10-18 に FreeBSD 全台の Ruby を base の OpenSSL へ作り直した（gomander は 09:20・ニチアサ明け）
- **Annict の API**: ⚠ `rails/app/graphql` に **2026-10-17「Rails版の表示から非公開・削除済みの人物を除く」**（`beta/annict_schema.rb` +3）。
  キャスト・スタッフから非公開の人物を除くもので、モロヘイヤが使う面（作品・エピソード・記録）には当たらない。#3157 も動かない。公式アカウントは 10-06 のまま
- **辞書台帳**: **🔴 の行に差分なし・🔴 死亡 0**。🟡 は前回の gomander の 4 行が 🟢 に戻り、別の 4 行が 1〜3/144（#4659 の型）。再生成を chubo2 へ（`cab7951`）
- **harness upstream**: 新しい版なし（Mastodon v4.7.3 / Misskey 2026.10.0 のまま）。`last_checked` を 10-18 に

#### Sentry

- unresolved **34 件**（前回 33）。**コメント 0 は 1 件 → 判断を書いて 0 件**（2026-10-18 時点）
- **-37（新規・count=1）**: gomander・`POST /api/:version/statuses/:id/favourite` で本体が 404。消えた投稿へのお気に入りと見られる。一過性・様子見
- **-1X（count=110）**: 増分 7 は zugoga（10-18 07:57〜08:12 JST）と gomander（09:05〜09:15 JST）。#277 の再ビルド中にカスタムフィードが作りかけの Ruby で落ちたもの。再起動後は無し
- **-34 / -2F**: 10-17 09:25〜09:27 JST に zugoga → shallu → gomander の順で Redis 接続拒否。10-17 朝の更新作業で Redis が先に再起動されたと推定。以後なし
- -2X / -2Y の増分は他者サーバー（`instance-20220704-2044`・5.37.1）の Annict タイムアウト。判断は据え置き

### 2026-10-16 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。金曜に実施。
chubo2 の Issue 棚卸し（10-02・14 日）と harness upstream（`last_checked` 10-14・2 日）はスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`e2135bce`）・未コミット無し。CI は `e2135bce` で `success`
- **Dependabot**: open アラート **0 件**
- **open PR**: 0 本
- **Codex / 申し送り**: 直近マージ 5 本（#4835 / #4836 / #4837 / #4839 / #4840）。#4836 / #4837 は返信・リアクションとも済み、#4835 / #4839 は指摘なし。
  ⚠ **リリース PR #4840 に、マージ後（10-14 07:54 JST）に届いた P2 が 1 件・未返信**:
  `Pgbouncer#warning`（`app/lib/mulukhiya/dbms/pgbouncer.rb`）は `clients_ratio` を `Numeric` かどうかしか見ていないので、
  `1.1` のような範囲外の値だと割合が超えられず、**上限に達するまで WARN が出ない**（スキーマの検査は既定で非 strict なので起動は通る）。
  指摘は正しい（0 以下は常に WARN になるので見える側に倒れるが、1 超は黙って無効になる）。→ **同日ユーザー判断で直した（PR #4841）・返信とリアクション済み**
- **5.43.0**: open 8 件 / closed 0 件（docs の記載と一致）。マイルストーンの無い open Issue は on-hold の 10 件だけ
- **ginseng-\* のピン**: ずれなし（8 本とも最新タグ）
- **chubo2**: `origin/main` と同一。open 25 件（前回 27）。#270 / #275 / #276 が close
- **Annict の API**: 基準（2026-10-06）と同じ。公式アカウントの最新も 10-06 のまま
- **辞書台帳**: **🔴 の行に差分なし・🔴 死亡 0**。🟡 間欠が増えた（gomander の `precure.ml/api/dic/v1/dic.json` が 2 → 22/144、
  ほか 6 行が 🟢 → 🟡 2〜5/144・探査で `precure.json` が 404 text/html）。#4659 の GAS の間欠 404 の型。再生成を chubo2 へコミット済み（`41def63`）

#### Sentry

- unresolved **33 件**（前回 33・新規なし）。**コメント 0 は 0 件**（2026-10-16 時点）。最終発生は `-34` / `-2F` の 10-12（計画停止・判断済み）が最新

### 2026-10-14 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。水曜の 06:30 JST ごろに実施。
chubo2 の Issue 棚卸し（10-02・12 日）はスキップ。harness upstream は `last_checked` 10-10 から 4 日なので実施。

- **ブランチ**: `develop` は `origin/develop` と同一（`f2c133ca`）・未コミット無し。CI は `f2c133ca` で `success`
- **Dependabot**: open アラート **0 件**
- **open PR**: 0 本
- **Codex / 申し送り**: 直近マージ 5 本（#4829 / #4830 / #4831 / #4833 / #4834）。#4829〜#4833 は返信・リアクションとも済み。
  ⚠ **リリース PR #4834 に、マージ後（10-12 17:04 JST）に届いた P2 が 1 件・未返信**:
  `AnnictEpisodeDictionary#fetch` の「作品はあるのに回が空ならキャッシュを残す」が、**見る作品（`/service/annict/works`）を入れ替えた直後**にも効き、
  新しい作品にまだ題のついた回が無い間（最長でキャッシュの寿命 7 日）、前の作品の回がタグ辞書に残る。
  指摘は正しい（キャッシュに作品の ID を持っていない）。当たるのは作品を入れ替えた直後だけ。**直すかはユーザー判断待ち**
- **5.42.0**: open 3 件（#4323 / #4375 / #4695）/ closed 1 件。5.43.0 は open 5 件。マイルストーンの無い open Issue は on-hold の 10 件だけ
- **ginseng-\* のピン**: ずれなし（8 本とも最新タグ）。こちらが送った pooza/ginseng-core#684 / #685 / #686 / #688 はどれも close 済み・取り込み済み
- **chubo2**: `origin/main` と同一。open 27 件（前回 24）。前回の同期のあとに立った #272（index を揃えるか）/ #273（15.1 化の戻り先の片付け）/
  #274（monit の mastodon-puma の検知がモロヘイヤの puma にも当たる）/ #275（chubo-core の修正は必要とした側が PR を出す）
- **Annict の API**: 基準（2026-10-06）と同じ。公式アカウントの最新も 10-06 のまま
- **辞書台帳**: **🔴 の行に差分なし・🔴 死亡 0**。🟡 間欠は gomander の `precure.ml/api/dic/v1/dic.json`（2/144）だけに戻った
  （前回の 7 本は 10-11 深夜の名前解決の失敗のぶん）。再生成を chubo2 へコミット済み
  - ⚠ ログ上の取得回数で `precure.ml` の `series.json` / `singer.json` だけモロヘイヤ 567 → 400 前後（ほかは 550 前後）。
    dev25 がこの 2 本に `interval: 3600` を入れているのと数が合う（未確認・異常ではない）
- **harness upstream**: 新しい stable / RC は無い（Mastodon v4.7.3・Misskey 2026.10.0 のまま。Misskey 2026.10.1-alpha.0 は対象外）。`last_checked` を 10-14 に

#### Sentry

- unresolved **33 件**（前回 33・新規なし）。**コメント 0 は 0 件**
- `-34`（count 6 → 9）と `-2F`（count=48）に、**10-12T05:15:22Z（14:15 JST）の shallu・5.40.0・3 イベントずつ**が足された。
  shallu の 15.1 化（pooza/chubo2#240）でクローン取得のために止めた 1 回目の停止（14:13:41 → 14:21:09 JST）の中＝計画停止。判断をコメントに書いた
- `-35` / `-36`（名前解決）は 10-11 から増えていない。`-2X` / `-2Y`（Annict のタイムアウト）も 10-10 が最後

### 2026-10-12 セッション同期の記録

**本番には触っていない**（辞書台帳の生成と Sentry `-35` / `-36` の裏取りで本番 4 台へ SSH した読み取りのみ）。月曜の 06:30 JST ごろに実施。
chubo2 の Issue 棚卸し（10-02）と harness upstream（`last_checked` 10-10・2 日）はスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。CI は `0dcfd23d` で `success`
- **Dependabot**: open アラート **0 件**
- **open PR**: #4819（掃除 8 件）だけ。CI 両系 SUCCESS・`MERGEABLE` / `CLEAN`。✅ **同日にマージ（ユーザー承認・`6010f8e6`）**。open PR は 0 本
- **Codex / 申し送り**: 直近マージ 5 本（#4812 / #4814 / #4815 / #4816 / #4818）と open 1 本の行コメント・PR 本体コメントとも**未消化ゼロ**
- **5.41.0**: open 9 件（Issue 8 ＋ PR #4819）/ closed 0 件。マイルストーンの無い open Issue は on-hold の 8 件だけ
- **ginseng-\* のピン**: 🆕 **前回の同期のあと（10-11 05:00〜06:00 JST）にタグが 4 本切られた**。こちらの Issue は立っていない
  - **core v2.4.0 → v2.4.2**（v2.4.1 / v2.4.2・security）: 署名付き URL のクエリ（`signature` / `sig` / `x-amz-signature` / `hm` / `jwt` など）を
    既定でマスクする＝**いまはログに平文で残っている**。`TooLargeError` の文言から URL が外れた（こちらのたたき台 pooza/ginseng-core#686 の着地）。
    ⚠ `guard_redirects!` を挿した HTTP は、上の名前をクエリに持つ要求の 3xx を追わなくなる（モロヘイヤの `app/` に `guard_redirects` は 0 件）
  - **fediverse v5.0.0 → v6.0.0**（v5.0.1 / v6.0.0・破壊的）: `Service#upload_remote_resource` が取得先のホストを検証する。
    ⚠ **モロヘイヤは `upload_remote_resource` を上書きしている**（`sns_service_methods.rb`・取得は `MediaFile.download`）ので、この変更は届かない
    （リリースノートにも同じ記載）。gemspec の core の床は変わっていない
  - **判断: ② 5.41.0 で取り込む**（core と fediverse を 1 本で・harness 両系とステージングを通す）。✅ **#4820 として起票し、5.41.0 に載せた**（ユーザー承認）
  - 既知のまま: youtube v3.0.2（③ 見送り）/ style `ed862dcf` → v1.1.14（5.41.0 で単独で）
- **chubo2**: `origin/main` と同一。`infra-note.md` の変更なし。open 24 件（前回 24・新規なし）
- **Annict の API**: 基準（2026-10-06）と同じ。公式アカウントの最新も 10-06 のまま
- **辞書台帳**: **🔴 は前回と同じ 3 件**（直書き 1 / 台帳に無い 2）・**🔴 死亡 0**。🟡 間欠が gomander の `precure.ml/api/dic/v1/*` 7 本に出た
  （1〜9/141）のは、下の名前解決の失敗の時間帯のぶん。再生成を chubo2 へコミット済み（`0290d5f`）

#### Sentry

- unresolved **33 件**（前回 31）。**コメント 0 が 2 件**あったので、裏を取って判断を書いた（コメント 0 は 0 件に戻した）
  - `-35`（count=3・10-11T15:04Z〜15:47Z・gomander・5.40.0・`AnnouncementWorker`）と
    `-36`（count=2・10-11T15:18Z〜15:33Z・同・`StartupNotificationWorker`）: **自ドメイン `precure.ml` の名前解決が
    10-11 23:57〜10-12 01:16 JST に間欠的に失敗した**（`getaddrinfo(3): Name does not resolve`・syslog に 336 行）
  - **失敗した名前は `precure.ml` だけ**（同じ窓で宛先 895 本のうち 311 本が失敗。`api.annict.com` 654 本などは引けている）。
    外形監視 `-1W`（Downtime detected）も 23:56 JST に出ている＝外からも引けていない。
    同じ並びのリゾルバを使う shallu / zugoga は 0 行なので、**リゾルバ（1.1.1.1 など）全体の障害ではない**（ユーザーの問いへの答え）。
    権威 DNS が同じ兄弟ドメインは無事なので `.ml` の TLD 側が疑わしいが、事後で未特定
    （ユーザー: `.ml` の権威サーバーは大昔に不安定だったことがある・最近は無かった）
  - ⚠⚠ **副作用: monit がモロヘイヤを 4 回再起動した**（00:12 / 00:26 / 00:28 / 00:37 JST）。`/mulukhiya/api/health` が
    `https://precure.ml/api/v1/streaming/health` を**公開名で**引くので、名前が引けないと 503 になる。**再起動しても直らない失敗で再起動が走る。**
    `-36` はその再起動のたびに起動通知が同じ失敗で落ちたもの。✅ **#4821 として起票し、5.41.0 に載せた**（ユーザー「起票してください」）
  - 経緯は chubo2 `infra-history.md` に書いた
  - ⚠ 2 件目のコメントを書くとき、一時ファイルの上書きが zsh の noclobber で失敗し、`-36` に `-35` の文面が入った。消して書き直した
- `-2X` は count=581・`-2Y` は count=34 で前回から変化なし。ほかも変化なし

### 2026-10-11 セッション同期の記録

**本番には触っていない**（辞書台帳の生成・Sentry `-34` の裏取り・#4813 の前提確認で本番 4 台へ SSH した読み取りのみ）。
日曜の 04:30 JST ごろに実施（ニチアサの窓の前）。chubo2 の Issue 棚卸し（10-02）と harness upstream（`last_checked` 10-10）はスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。CI は `fee13bf6` で `success`
- **Dependabot**: open アラート **0 件**
- **open PR**: #4798（5.40.0 のリリース PR）だけ
- **Codex / 申し送り**: 直近マージ 8 本（#4807〜#4815）と open 1 本の行コメント・PR 本体コメントとも**未消化ゼロ**
  （Codex の指摘 8 件はすべて返信 ＋ 👍 済み）。⚠ #4815 の再レビュー（`d7d3d177`）は利用上限で走っていないまま
- **5.40.0**: open 3 件（#4801 / #4793 ＝出荷で閉じる・#4798 ＝リリース PR）/ closed 16 件
- 🔴 **#4813 がマイルストーン無し・on-hold でもない**（10-10 に `ginseng-*` の当番が起票・10-10 16:11 JST に追記）。
  **ピンのずれ 3 本はこの Issue と同じもの**: core v2.2.0 → **v2.4.0** / fediverse v4.0.0 → **v5.0.0** / piefed v0.3.0 → **v0.4.0**。
  - **fediverse 5.0.0（security）**: クリップのコマンドに `http://127.0.0.1:<port>/@a/1` のような URL を書くと、
    ローカルのサーバーへ要求が届いていた（pooza/ginseng-fediverse#306）。⚠ **piefed 0.4.0 と同時に上げる**
  - **core 2.4.0**: 締切つきの `exec` が締切で子を止める（こちらが報告した pooza/ginseng-core#684）。
    上げたら `Mulukhiya::CommandLine#exec` の上書き（#4811）を外せる。
    ⚠⚠ **当番の指摘: #4811 の上書き（＝たたき台 #685 の写し）には、gem 側のレビューで直した 3 点が残っているはず**
    （止められない子がいると締切後も戻らない／ゾンビを「まだ居る」と数えて最大 2 秒余計に待つ／
    回収済みの番号へ TERM・KILL を送る窓＝番号が再利用されていると無関係なプロセスグループに届く）。
    ⚠ 向こうは実行しておらず、#685 の時点のコードからの推論。**5.40.0 は未出荷なので、この上書きはまだ本番に出ていない**
  - ⚠ core 2.4.0 の番人（`/bin/sh`）は **FreeBSD の `sh` で未実測**（pooza/ginseng-core#688）。上げるなら dev26 で 1 回試す
  - **前提の確認（読み取り）**: 本番 4 台とも `/etc/hosts` に自ドメインの上書きは無く、プロキシの環境変数も無い。
    `precure.ml` / `mstdn.b-shock.org` / `mstdn.delmulin.com` は公開アドレスに解決される（開発機から `dig`）。
    ⚠ ダイスキー（vulcan）のドメインと、各箱のリゾルバから見た答えは未確認
  - 📌 **どのマイルストーンに載せるかはユーザーの判断待ち**（5.40.0 に入れるか、出荷後の版へ送るか）
- **ginseng-\* のピン（ほか）**: style `ed862dcf` → v1.1.14 は 10-10 に「② 5.40.0 のどこかで」とした**まま未着手**。youtube v3.0.2 は ③ 見送りのまま
- **chubo2**: 1 コミット遅れていたので早送りで取り込んだ（`00d34a1`・`docs/infra-servers.md` の capsicum-relay の APNs の鍵の記述・
  `infra-note.md` の変更なし）。open 24 件（前回 24・🆕 #270 Kuma に tomato-shrieker のモニター 3 件 / #271 kues の sdb の読み取りエラー、
  10-09 に #263 が閉じた）。どちらもモロヘイヤには当たらない
- **Annict の API**: 基準（2026-10-06）と同じ。公式アカウントの最新も 10-06 のまま
- **辞書台帳**: **🔴 は前回と同じ 3 件**（直書き 1 / 台帳に無い 2）・**🔴 死亡 0**。🟡 間欠は gomander の `precure.ml/common.json` 1/144 と
  zugoga の `annict/episodes` 1/144 だけ（前回は gomander で 6 本）。再生成を chubo2 へコミット済み

#### Sentry

- unresolved **31 件**（前回 30）。**コメント 0 が 1 件**あったので、裏を取って判断を書いた（コメント 0 は 0 件に戻した）
  - `-34`（count=6・firstSeen = lastSeen = 10-10T03:51:37Z・vulcan・5.39.0）: Sidekiq が Redis に接続拒否。
    **10-10 12:51:35 JST に vulcan で `misskey` ユーザーが手で `apt upgrade` を実行し、`redis-server` が
    `5:8.0.5-1` → `5:8.0.5-1ubuntu0.1` に上がって約 1 秒再起動した**（`/var/log/apt/history.log` と journal で確認）。
    モロヘイヤの 3 サービスは再起動しておらず、以後の発生なし。一過性・対応不要
- `-2X` は count=581（前回 579）・`-2Y` は count=34（前回 33）。10-10 に zugoga（5.39.0）で 3 件だけ＝平常の範囲。ほかは変化なし

### 2026-10-10 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。土曜に実施。
chubo2 の Issue 棚卸しは 10-02 実施なのでスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。CI は `7019d715` で `success`（両系）
- **Dependabot**: open アラート **0 件**
- **open PR**: #4798（5.40.0 のリリース PR・draft）だけ
- **Codex / 申し送り**: 直近マージ 5 本（#4797 / #4799 / #4800 / #4802 / #4803）と open 1 本の行コメント・PR 本体コメントとも**未消化ゼロ**
- **5.40.0**: open 14 件 / closed 7 件（10-06 に #4743 / #4737 / #4792 が閉じたぶんだけ動いた）。マイルストーンの無い open Issue は on-hold の 8 件だけ
- **chubo2**: `origin/main` と同一。`infra-note.md` の変更なし。open 24 件（前回 25・10-07 に #267 / #268 / #269 が閉じた・新規なし）
- **ginseng-\* のピン**: 🆕 **新しいタグが 2 本**。
  - **core v2.2.0**（10-07）: こちらが依頼した 2 件が入った。**pooza/ginseng-core#672**（`http.head(uri, quiet_statuses: [403, 405])`
    ＝ #4793 の待ち先）と **pooza/ginseng-core#673 の 1**（`stop` が身元を見る・たたき台 #674 は 10-07 にマージ）。
    **#4784 の宛先は v2.1.0 → v2.2.0 に変わる**（② 5.40.0 で取り込む・#4784 にコメント済み）。
    ⚠ **上げたら `DaemonIdentityMethods` の `run_stop` の上書きを外す**／**#4793 は #4784 の後に着手できる**（`waiting:pr` の待ちは解けた）
  - **style v1.1.14**（rubocop-minitest 0.41.0）。固定中は v1.1.12 の SHA。② 5.40.0 のどこかで上げる（lint の指摘が増えうるので単独で）
  - 既知のまま: fediverse v4.0.0 ＝ #4748 / piefed v0.3.0 ＝ #4784 の後 / youtube v3.0.2（③ 見送り）
- **harness upstream**: `last_checked` 10-06 から 4 日。Mastodon **v4.7.3** / Misskey **2026.10.0** とも verified と同じで、新しい RC も無い。`last_checked` だけ更新した
- **Annict の API**: 基準（2026-10-06）と同じ。`rails/app/graphql` の直近は 2026-01-28、Go 側に API らしきディレクトリなし
- **辞書台帳**: **🔴 は前回と同じ 3 件**（直書き 1 / 台帳に無い 2）・**🔴 死亡 0**。
  🟢 **`annict/episodes` は 3 機とも 0/144 に戻った**（前回 gomander 26 / zugoga 29 / vulcan 39）。
  gomander の `precure.json` が 2 → 8/144（#4659 の既知の間欠の範囲）

#### Sentry

- unresolved **30 件**（前回 28）。**コメント 0 が 2 件**あったので、最新イベントを開いて判断を書いた（コメント 0 は 0 件に戻した）
  - `-32`（count=1・10-06T04:29:41Z・gomander・5.39.0）: 番組表の「話数 ＋」で Annict が ReadTimeout。画面は `failed` の警告で +1 は進む（#4765 の仕様どおり）
  - `-33`（count=1・10-06T04:29:54Z・gomander・5.39.0）: その 13 秒後、`GET /program/works/:id/episodes` で同じ ReadTimeout。
    どちらも `-2X` と同じ Annict の応答遅延で、入口の行が違うので割れただけ
- 🟢 **`-2X` は count=579 / lastSeen 10-09T21:19Z（前回 447 → +132）だが、密度は 10-06 のうちに平常へ戻った。**
  日別は 10-05 180 → 10-06 108 → **10-07 1 → 10-08 0 → 10-09 1**。`-2Y` も count=33（前回 27）で 10-07 以降 0 件
  - ⚠⚠ **本番は 5.39.0 のまま（PR #4803 は未出荷）なので、この減少は Annict 側の回復であって #4801 の修正の効果ではない。**
    #4801 を閉じる条件に置いた「本番に出てから件数が下がることを確かめる」は、**下がった状態から始まるので判定に使えない。**
    次に Annict が遅くなったときに鳴らないことで確かめる（閉じ方はユーザーに確認する）。判断は `-2X` / `-2Y` にコメント済み
- `-1X` / `-30` / `-31` は変化なし

- 🆕 **10-04〜06 のタイムアウトの原因は、Annict への海外からの大量リクエストだった**（同日・ユーザーが公式アカウントの投稿で確認）。
  [`@annict@mastodon.social` の 2026-10-06 19:21 JST の投稿](https://mastodon.social/@annict/117393463446972710):
  「海外からのリクエストが大量に来ていた影響で、しばらく Annict に繋がりにくい状態になっていました。妙なリクエストを拒否するなどの対応をした」。
  `-2X` の密度が 10-06 のうちに戻ったのと時刻が合う
  - **#4801 は再発を待たない**（ユーザー「中断でも良いかも」）。修正（PR #4803）は入っているので、5.40.0 の出荷で閉じる
  - **同期手順 §6-4 に公式アカウントの確認を足した**（ユーザー提案）。`annict_api_watch.rb` が直近 5 件を出す

### 2026-10-06 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りと、公開エンドポイントへの GET のみ）。火曜 05 時台 JST に実施。
chubo2 の Issue 棚卸しは 10-02 実施なのでスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。CI は `194af6d1` で `success`
- **Dependabot**: open アラート **0 件**
- **open PR**: 3 本。**#4799（#4743）/ #4800（#4737・v4 向け）はマージ待ちのまま**（どちらも `MERGEABLE` / `CLEAN`・CI SUCCESS・Codex 👍）。
  #4798 は 5.40.0 のリリース PR（draft）
- **Codex / 申し送り**: 直近マージ 15 本（#4776〜#4797）と open 3 本の行コメント・PR 本体コメントとも**未消化ゼロ**
- **5.40.0**: open 15 件（前回から増減なし）。マイルストーンの無い open Issue は on-hold の 8 件だけ
- **chubo2**: `origin/main` と同一。`infra-note.md` の変更なし。open 25 件（前回と同じ・新規なし）
- **ginseng-\* のピン**: **前回から新しいタグは無い。**ずれは既知の 5 本のまま
  （core v2.1.0 ＝ #4784 / fediverse v4.0.0 ＝ #4748 / piefed v0.3.0 ＝ #4784 の後 / youtube v3.0.2 / style v1.1.13）
- **pooza/ginseng-core#672**（#4793 の待ち先）: open のまま・PR なし（最終更新 10-04）
- **harness upstream**: `last_checked` 10-02 から 4 日。Mastodon **v4.7.3** / Misskey **2026.10.0** とも verified と同じで、新しい RC も無い。`last_checked` だけ更新した
- **辞書台帳**（chubo2 `5738935`）: **🔴 は前回と同じ 3 件**（直書き 1 / 台帳に無い 2）・**🔴 死亡 0**。
  🟡 **`annict/episodes` がさらに増えた**（gomander 18 → 26/144・zugoga 25 → 29/144・vulcan 30 → 39/144）＝下の Sentry `-2X`

#### Sentry

- unresolved **28 件**（前回と同じ・新種なし）。コメント 0 は **0 件**
- 🟡 **`-2X` が count=447 / lastSeen 10-05T20:45Z（前回 339 → +108）。密度は戻っていない。**
  日別は 10-03 17 → 10-04 112 → 10-05 158（20 時 UTC まで）。1 時間 4〜15 件が約 44 時間続いている
  （zugoga 252 / gomander 167 / 他者サーバー 28）。入口は変わらず `GET /tagging/dic/annict/episodes` → `AnnictService#works`（5 秒でタイムアウト）
  - ⚠ **05:48 JST に本番 2 台の同エンドポイントを 3 回ずつ叩くと、6 回中 4 回が 5 秒で 502。**成功した 2 回も 2.4 / 3.2 秒
    （前回 10-05 17:20 JST は 3 回とも 1.4〜2.2 秒で 200）
  - `-2Y` は count=27（前回 20 → +7・他者サーバー 18 / zugoga 7 / gomander 2）
  - ⚠ 退行とは見ていない（5.37.1 のままの他者サーバーでも増えている）が、**Annict 側の応答時間そのものは未計測のまま。**
    前回の「数日たっても密度が戻らなければ見直す」に近づいたので、扱いをユーザーに確認する。判断は `-2X` / `-2Y` にコメント済み
  - ✅ **同日に #4801 として起票した（5.40.0）。**アラートは Sentry とメール / Slack / LINE を同じ 1 回で出すので、
    ユーザーに届いている「HTTP タイムアウトのメール」は、モロヘイヤ発のものに限ればこの件
- `-1X` は count=103 / lastSeen 10-02T05:18Z で変化なし。`-30` / `-31` も count=1 のまま

- 🆕 **同期手順に §6-4「Annict の API の動きを見る」を足した**（同日・ユーザー承認）。Annict は Rails → Go の書き直し中
  （annict/annict・2026 年は 9 月末までに 963 コミット）で、GraphQL は後回し。基準は `rails/app/graphql` の直近が
  2026-01-28、Go 側に API らしきディレクトリなし。#3157 に 2018 年の記録テーブルの作り替えの経緯を追記した（保留のまま）。
  ⚠ **向こうへ要望・報告を出すことは提案しない**（ユーザー判断）

### 2026-10-05 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りと、公開エンドポイントへの GET のみ）。月曜 17 時台 JST に実施。
harness upstream は `last_checked` 10-02 から 3 日、chubo2 の Issue 棚卸しは 10-02 実施なので、どちらもスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。CI は `a4973926` で `success`
- **Dependabot**: open アラート **0 件**
- **open PR**: なし
- **Codex / 申し送り**: 直近マージ 5 本（#4785〜#4788 / #4795）の行コメント・PR 本体コメントとも**未消化ゼロ**
- **5.40.0**: open 14 件。🆕 **マイルストーンの無い Issue が 2 件**（どちらも 10-03 に `ginseng-*` の当番が起票・on-hold ではない）:
  **#4791**（ginseng-fediverse v2.0.5・security: 他サーバーの連合なしの投稿が「公開」として本文つきでクリップされる）/
  **#4790**（`RemoteHost` の予約レンジの漏れ: 文書用レンジ・6to4 / Teredo・site-local）。版はユーザーに確認する
- **chubo2**: `origin/main` から 1 本取り込んだ（`09d32e5`・capsicum-relay の手順書から行頭 `cd` を外す）。`infra-note.md` の変更なし。
  open 25 件（前回 26）。🆕 **#267**（手順書の行頭 `cd` が capsicum 側のフックで貼れない）。モロヘイヤの実装には非関係
- **ginseng-\* のピン**: 🆕 **新しいタグが 4 本**。
  - **fediverse v2.0.5**（2.0.x の security・差分は `public?` の 1 件だけ・core 1.25.1 のままで動く）＝ #4791。最新は **v4.0.0**（core 2.x が必須）なので、**#4748 の宛先は v3.1.0 → v4.0.0 に変わる**
  - **web v3.0.4**（security: `PublicHost` を core 2.1.0 と同じ規則に・`resolv >= 0.7.2` の床。core 1.25.1 のままで動く）＝ #4790 のコメント
  - **core v2.1.0**（`Ginseng::PublicHost` の新設・`resolv` の床）。**#4784 の宛先は v2.0.0 → v2.1.0 に変わる**
  - **piefed v0.3.0**（security: PieFed 宛の要求がリダイレクトを追わない）。⚠ **core >= 2.0.0 が必須**なので #4784 の後
  - 既知のまま: youtube v3.0.2 / style v1.1.13
  - ⚠ `ginseng_pin_drift.rb` は最新タグしか出さないので、**2.0.x のバックポート（v2.0.5）はスクリプトの出力からは読めない**（Issue で知った）
  - 判断はユーザーに確認する（案: core を上げずに済む fediverse v2.0.5 と web v3.0.4 を先に取り込み、残りは #4784 の後）
  - ✅ **同日に 2 本を取り込んだ**（ユーザー承認）: **PR #4796**（fediverse v2.0.5・`db27f3a6`・#4791 をクローズ）/ **PR #4797**（web v3.0.4・`ad053703`）。
    どちらも gem 単位で上げ、`rake lint` 無指摘・`rake test` 1548 tests / 0 failures / 0 errors。CI 両系 SUCCESS・Codex 指摘なし（👍）
  - ⚠ **web v3.0.4 の予約レンジの修正はモロヘイヤに届かない。**`RSS20FeedRenderer#fetch_image` は gem の実装を上書きして
    `RemoteHost.unpinned_validator` を渡す（#4749）ので、gem の `PublicHost` を通る経路が無い。**#4790 は open のまま**
    （5.40.0・#4784 の後で扱う＝ユーザー判断）
  - #4790 / #4791 は 5.40.0 に割り当てた
- **pooza/ginseng-core#672**（#4793 の待ち先）: open のまま・PR なし
- **辞書台帳**（chubo2 `08005c0`）: **🔴 は前回と同じ 3 件**（直書き 1 / 台帳に無い 2）・**🔴 死亡 0**。
  🟡 **`annict/episodes` が 3 機とも増えた**（gomander 18/144・zugoga 25/144・vulcan 30/144。前回は 0〜1/144）＝下の Sentry `-2X` と同じ事象。
  gomander の `dic.json` は 33/144 → 3/144 に下がった。
  ⚠ 1 回目の生成では `mstdn.b-shock.org/api/dic/v1/common.json` の探査が 404（text/html）だった。直後に 3 回叩いて 3 回とも 200 / JSON だったので生成し直した（GAS の一過性）

#### Sentry

- unresolved **28 件**（前回 25）。**コメント 0 が 3 件**あったので、最新イベントを開いて判断を書いた（コメント 0 は 0 件に戻した）
  - `-2Z`（count=1・10-03T22:15Z・shallu・5.38.1）: 10-04 朝の OS 再起動の最中に Redis へ繋げなかった 1 件。同じ分に `-2F` / `-2Q` も 1 件ずつ。一過性
  - `-30`（count=1・10-04T11:02Z・gomander・5.39.0）: Annict のタイムアウト。入口の行が違うので `-2X` から割れただけ
  - `-31`（count=1・10-04T22:48Z・shallu・5.39.0）: webhook の POST で上流（Mastodon）が 422。`GatewayError` になるので `throttled_alert` で Sentry へ出る。
    5.38.0 のレビューで記録のみとした既知の形（#4764）。単発のあいだは対応しない
- 🟡 **`-2X` が count=339 / lastSeen 10-05T08:15Z（前回 162 → +177）。**10-03 までは 1 時間 0〜2 件、**10-04 01 時台 UTC から 1 時間 2〜11 件が 31 時間続いている**
  （zugoga 108 / gomander 68 / 他者サーバー 3）。入口は全件 `GET /tagging/dic/annict/episodes` → `AnnictService#works`（5 秒でタイムアウト）。
  `-2Y` も count=20（前回 7 → +13・他者サーバー 8 / zugoga 5）
  - ⚠ **5.39.0 の本番デプロイ（10-04 01:07〜01:16 UTC）と時期が重なるが、退行とは見ていない。**① 5.37.1 のままの他者サーバーも同じ期間に 11 件出ている
    （それ以前は `-2Y` 全体で 7 件）② 件数が段差でなく波（10〜11 時台に 11 件・13 時台に 1 件）③ 5.38.1 → 5.39.0 でこの経路のコードとタイムアウト設定は変わっていない
    （ginseng-core v1.23.7 → v1.25.1 の HTTP の変更は 429 の待ち時間だけ）
  - 17:20 JST ごろに本番 2 台の同エンドポイントを 3 回ずつ叩くと 1.4〜2.2 秒で 200
  - ⚠ **Annict 側の応答時間そのものは測っていないので「外部要因」は推定。**数日たっても密度が戻らなければ見直す。判断は `-2X` / `-2Y` にコメント済み
- `-1X` は count=103 / lastSeen 10-02T05:18Z で変化なし

### 2026-10-03 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。土曜 18:54 JST に実施。harness upstream は `last_checked` 10-02 から 1 日なのでスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。**CI は直近とも `success`**
- **Dependabot**: open アラート **0 件**
- **open PR**: リリース PR #4788（draft・`MERGEABLE` / `CLEAN`・CI 両系 SUCCESS）のみ
- **Codex / 申し送り**: 前回以降のマージは **0 本**。直近マージ 13 本＋ #4788 の行コメント・PR 本体コメントとも**未消化ゼロ**
- **5.39.0**: open は前回と同じ 7 件（モンキーテスト待ち 6 件＝ #4725 / #4747 / #4749 / #4769 / #4771 / #4775 ＋ #4352）。新しい Issue なし。
  📌 **#4352 の残りは 10-04（日）のニチアサ明けの見直し**。5.40.0 は 3 件（#4748 / #4784 / #4789）
- **chubo2**: `origin/main` と差分なし。open **26 件**（前回 27）。🆕 **#265**（kues を Ubuntu 26.04 へ上げるか・前回の棚卸しで #211 から切り出した分）。
  モロヘイヤの実装には非関係。Issue 棚卸しは 10-02 実施済み
- **ginseng-\* のピン**: 新しいタグなし。ずれは既知の 4 本のみ（core v2.0.0 ＝ #4784 / fediverse v3.1.4 ＝ #4748 / youtube v3.0.2 / style v1.1.13）
- **辞書台帳**（chubo2 `d3492b4`）: **🔴 は前回と同じ 3 件**（直書き 1 / 台帳に無い 2）・**🔴 死亡 0**。
  🟡 `annict/episodes` は 3 機とも 18〜19/144 → **0〜1/144 に下がった**。一方 gomander の `precure.ml/api/dic/v1/dic.json` が **8/144 → 33/144**
  （09-28 の 30/144 と同水準・#4659 の間欠の範囲と読む）。
  ⚠ 1 回目の実行は `timeout 240` で書き込み前に切れた（出力が `resolve` の行だけ・差分なし）。**`wrote …` の行が出たかを見る**

#### on-hold 以外の Issue をすべてマイルストーンへ割り当てた（同日・ユーザー指示）

「残っている issue で on-hold 外は、ぜんぶマイルストーンを設定したい」。未設定は 25 件・重み 82（L×5 / M×12 / S×6）で、
**テーマ別に 4 回へ分けた**（ユーザー選択）。5.41.0〜5.43.0 は新設。★ は機能が前へ進む枠。

| マイルストーン | 足した Issue | 重み |
| --- | --- | ---: |
| **5.40.0**（既存: #4748 / #4784 / ★ #4789） | S: #4612 / #4742 / #4699 / #4737 / #4734 / #4743、M: #4600 / #4726 | 既存と合わせて約 19 |
| **5.41.0** タグ辞書 | L: ★ #4465、M: #4756 / #4690 / #4628 / #4678 / #4700 | 23 |
| **5.42.0** media_catalog の残り | L: ★ #4375 / #4323、M: #4353 / #4695 | 22 |
| **5.43.0** Akkoma と大物 | L: ★ #4566 / #4233、M: #4685 / #4722 / #4677 | 25 |

- 未設定で残るのは on-hold の 8 件だけ（#3157 / #3877 / #4195 / #4196 / #4197 / #4229 / #4298 / #4301）
- 🎯 **狙いは「大玉がいつまでも残る構造」の対策**（ユーザー）。未設定の棚から古い順・size:L を避けて選ぶ回が続くと、L は毎回残る。
  行き先の版が決まっていれば順番が来る
- ⚠ **今後、新しく起票する Issue にも起票の時点で版を付ける**（同日ユーザー承認）。どの版かは案を添えて確認する。on-hold で起票するものは対象外。
  同期（§7）で on-hold でないのに版が無い Issue を見つけたら報告する
- ⚠ 5.40.0 の既存 3 件のうち #4748 / #4784 / #4789 はサイズラベルが無い（重みは概算）
- ⚠ #4353 は B 案が index 非依存で決着したので前提が変わっている。#4323（メタ）とあわせて 5.42.0 の着手時に実体を確かめる

#### Sentry

- unresolved **25 件**（前回と同じ）・**コメント 0 は 0 件**
- `-2X` は **count=162 / lastSeen 10-03T07:42Z**（前回 146 → +16）。zugoga / gomander のみ。10-02 の 09〜17 時台 UTC に 13 件が寄り、
  10-03 は 2 件＝再び平常の密度。判断は据え置き＝ Annict 側の遅延による外部ノイズ。コメント済み。`-2Y` は count=7 で変化なし（足して 169）
- `-1X` は **count=103 / lastSeen 10-02T05:18Z**（前回 102 → +1）。増えた 1 件は `server_name=mulukhiya` ＝他者サーバー（5.37.1）。
  本番側の最新は 09-19 の zugoga（#4728・5.38.0 で修正済み）のまま。コメント済み

### 2026-10-02 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し
- **Dependabot**: open アラート **0 件**
- **open PR**: リリース PR #4788（draft）のみ
- **Codex / 申し送り**: 前回以降のマージは **0 本**。直近マージ分の Codex 指摘は全件「返信＋ +1」済み。PR 本体への申し送りも無し
- **5.39.0**: open は前回の振り分けどおり 6 件＋ #4352。**#4352 の 24 時間観測は両台とも問題なし**（上の #4352 の項）。
  🆕 **#4789（media_catalog の既定を true に戻す）を 5.40.0 に起票済み**（10-01・前回同期の後）
- **chubo2**: `origin/main` と差分なし。🆕 **#262**（ボットアカウント作成〜 webhook URL 発行の引き受け）・**#263**（UTM が RustDesk を遮断している疑い）。
  どちらもモロヘイヤの実装には非関係。open 27 件。
  ⚠ **Issue 棚卸しは最終 08-31 から 32 日＝期限切れ**（§6-2）
- **ginseng-\* のピン**: 新しいタグなし。ずれは既知の 4 本のみ（core v2.0.0 ＝ #4784 / fediverse v3.1.4 ＝ #4748 / youtube v3.0.2 / style v1.1.13）
- **辞書台帳**（chubo2 `ade4a21`）: **🔴 は前回と同じ 3 件**（直書き 1 / 台帳に無い 2）・**🔴 死亡 0**。
  🟡 `annict/episodes` が 3 機とも 18〜19/144 にやや増えた（下の Annict 遅延と同時期）。gomander `precure.json` の 23/144 は消えた
- **harness upstream**（`last_checked` 09-28 から 4 日）: 🔴 **新しい版が 2 つ**。
  **Mastodon v4.7.3**（10-01・Security: 依存更新・アセット再コンパイル要・verified は v4.7.2）と
  **Misskey 2026.10.0**（10-01・「セキュリティに関する修正」・HTTP Signatures の `(request-target)` にクエリ文字列を含める修正・verified は 2026.9.1）。
  どちらもセキュリティを含むリリースなので harness 検証を促した
  - ✅ **Mastodon v4.7.3 を同日中に実走して `verified` へ昇格した**（develop `6fb5092a`・1613 tests・0 failures / 0 errors・159 omissions ＝ v4.7.2 と同数。
    chubo2 `2f6b45a`・実走後に teardown 済み）
  - ✅ **Misskey 2026.10.0 も実走して `verified` へ昇格した**（pooza/misskey #457 でマージ済み・本番デプロイ前。develop `f490b091`・1616 tests・0 failures / 0 errors・145 omissions ＝ 2026.9.1 と同数。
    chubo2 `2bdbc8a`）。⚠ harness は upstream イメージなので fork 固有の差分は検証範囲外

#### chubo2 の Issue 棚卸し（§6-2・同日に実施・chubo2 `200e217`）

- open 27 件を本文・コメント・chubo2 / chubo-core の main・実機（読み取りのみ）と突き合わせた。**完全に終わっている／対象が消滅しているものは 0 件**
- 判断をユーザーに残したもの 2 件:
  **#211**（kues の構成記述）は本題が済み、残りは「26.04 への in-place upgrade の検討」だけ（kues は 24.04.5・サポートは 2029-04 まで）→ 残りを切り出して閉じる候補。
  **#121**（全ノードのドリフト棚卸し）は完了条件をほぼ満たすが、未分類 133 件の受け皿を兼ねる → 閉じるか残すか
- 残り 25 件は生きている（#261 のリモート投稿削除は進行中・shallu 10/2・gomander 10/5 の予定 など）

#### Sentry

- unresolved **25 件**（前回と同じ）・**コメント 0 は 0 件**
- `-2X` は **count=146 / lastSeen 10-01T19:32Z**（前回 126 → +20）。うち 14 件は 10-01 00 時台 UTC（前回記録の集中の続き）、
  03 時台以降は 1 時間に 0〜1 件で**平常の密度へ戻った**。判断は据え置き＝ Annict 側の遅延による外部ノイズ。コメント済み。`-2Y` は count=7 で変化なし

### 2026-10-01 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。harness upstream は `last_checked` 09-28 から 3 日なのでスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。**CI は直近とも `success`**
- **Dependabot**: open アラート **0 件**
- **open PR**: 前回の記録どおり＋ 🆕 **#4787（dependabot・icalendar 2.12.4 → 2.12.5・MERGEABLE）**
- **Codex / 申し送り**: 前回以降のマージは **0 本**。PR #4782 の P2 は返信＋ +1 で完了。
  🆕 **PR #4786 に Codex の P2 が 1 件、未返信**（09-29T10:59Z）: `/release` が必須の `/release-review` を呼べない
  （`disable-model-invocation: true` なので Skill ツールから起動できず、手順が止まるかレビューを飛ばす）。
  → **「明示的に止める」で対処（ユーザー判断・`9145f121`）**。`/release` の手順 2 で必ず止まり、ユーザーに `/release-review` を頼む。返信＋ +1 済み
- **chubo2**: `origin/main` と差分なし。🆕 **#261（Mastodon 3 台で古いリモート投稿を削除し、ハッシュタグリレーを戻す）**。
  モロヘイヤの実装には非関係（`tootctl` の改修は pooza/mastodon#977）
- **ginseng-\* のピン**: 前回から**新しいタグなし**（core v2.0.0 / fediverse v3.1.4 / piefed v0.2.0 / redis v2.0.8 / web v3.0.3 /
  youtube v3.0.2 / style v1.1.13）。各 PR・Issue の宛先は前回の判断どおり
- **辞書台帳**（chubo2 `ee61bd7`）: **🔴 は前回と同じ 3 件**（直書き 1 / 台帳に無い 2）・**🔴 死亡 0**。
  🟡 が広がった（gomander `precure.json` 23/144・`annict/episodes` 16/144、vulcan `annict/episodes` 14/144・`service.json` 11/144）。
  `annict/episodes` は下の Annict 遅延と同時期
- **#4352 の 24 時間観測は 10-01 11:45（shallu）/ 11:53（gomander）まで**。同期時点（09:11）では未了。日曜（10-04）明けに見直す予定は据え置き

#### ✅ 同日中に着地: open PR 13 本をマージ（`87eaa900`）

- #4768 / #4776 / #4782 / #4785 / #4783 / #4774 / #4778 / #4779 / #4781 / #4787 / #4786 / #4777 / #4780。**open PR は 0**
- **#4777 は #4768 と衝突**（#4768 が `handle_gateway_error` を `ControllerErrorMethods` へ移していた）→ `relay_upstream_headers` の呼び出しを移動先へ、
  `upstream_error_code` は `UpstreamErrorMethods` の 1 本に寄せた（`16f31bb6`）。**#4780 は Gemfile が衝突** → redis v2.0.8 を採り web だけ v3.0.3 で lock を作り直した（`6dca27ec`）
- develop: `rake lint` 無指摘・`rake test` **1541 tests・0 failures・0 errors**・CI `success`
- **ステージング 4 台を develop（`87eaa900`）へ戻した**: Ruby 4.0.7 で `bundle install` → sidekiq → puma → listener。4 台とも version 5.39.0 / health 200
- **Issue の振り分け（モンキーテスト可否）**: クローズ 10 件＝ #4750 / #4746 / #4745 / #4731 / #4724 / #4723 / #4721 / #4698 / #4697 / #4635（理由はクローズコメント）。📌 **open に残してテスト観点メモを付けた 6 件**＝ #4775（dev26 で 429）/ #4771（dev25 の「話数 ＋」）/ #4769（dev24 の artwork_url）/ #4749（dev26 のフィード）/ #4747（サービスの stop / start / restart）/ #4725（404 の Content-Type）。5.39.0 の残りはこの 6 件＋ #4352（観測中）

#### Sentry

- unresolved **25 件**（前回 26）・**コメント 0 は 0 件**
- 🔴 **`-2X` が count=126 / lastSeen 10-01T00:10:29Z**（前回 61 → +65）。**JST 10-01 06:00〜09:00 の 3 時間で 44 件**に集中。
  zugoga / gomander / 他者（instance-20220704-2044・5.37.1）の 3 機で同時に、全件 `AnnictService#query` の ReadTimeout。
  **他者の機体でも同時刻に増えているので Annict 側の応答遅延**と読む。判断は据え置き＝外部ノイズ。`-2Y`（count=7・他者 +2）も同じ。
  両方にコメント済み。📌 **次の同期で密度が平常（1 日数件）へ戻ったかを見る**

### 2026-09-29 セッション同期の記録

**本番には触っていない**（vulcan のログを読んだだけ）。辞書台帳・harness upstream は前回（09-28）から 1 日なので回していない。

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。**CI は直近とも `success`**
- **Dependabot**: open アラート **0 件**
- **open PR**: #4768 / #4774 / #4776〜#4782（前回の記録どおり）＋ 🆕 **#4783（Ruby 4.0.7 へ追従・pooza/ginseng-style#114 の配布分）**。
  `.ruby-version` だけの変更で CI 緑。サーバー側には 4.0.7 を追加済み（pooza/chubo2#259）。デプロイ時に `bundle install` が要る
- **Codex / 申し送り**: 前回以降のマージは **0 本**。⚠ **PR #4782 に Codex の P2 が 1 件、未対処**
  （Spotify の画像で `width` が null のものがフォールバックで落ちる）。09-28 の記録を書いた直後に付いた
- **chubo2**: `origin/main` と差分なし。新 Issue なし
- **vulcan は 09-29 05:45 JST に再起動している**（`uptime` 5:09）。モロヘイヤへの影響はログ上は見ていない

#### ginseng-\* の新しいタグ（2026-09-29 の同期）

⚠ **判断はユーザー待ち。宛先はまだ差し替えていない:**

- **core v2.0.0**（09-28 21:51Z・**破壊的変更**）: Slack / LINE がリダイレクトを追わない・`host_validator` 付きが
  `follow_redirects: false` を尊重・`Daemon#save_config` が `tmp/cache` の symlink / 不在で `ConfigError`。
  #4747（PR #4778）の宛先は v1.25.1 のまま
- **piefed v0.2.0**（09-28 21:33Z）: `Service#clip` が非公開で `RequestError` を上げず `nil` を返す（pooza/ginseng-piefed#18 の着地）。
  **PR #4781 の「後半」の前提がこれ**（`PiefedClippingWorker` は戻り値の `nil` を「弾かれた」と扱う必要がある）

#### Sentry

- unresolved **26 件**。**`-2X` は count=61 / lastSeen 09-29T01:00:29Z**（前回 49 → +12）。内訳は zugoga / gomander / 他者で、
  **vulcan は 0**。判断は据え置き＝外部ノイズ

#### 📣 ダイスキーの「モロヘイヤ重い」（2026-09-28 22:36 JST・misskey.delmulin.com/notes/arouuogqya）

**モロヘイヤ側の処理は全部速かった。**vulcan の mulukhiya-toot-proxy.log と nginx のアクセスログで、この人の IP を追った:

| 時刻（JST） | 操作 | モロヘイヤ内の所要 |
|---|---|---|
| 22:29:52 | `/mulukhiya/app/status/aroul0c8xl`（タグづけ画面）を開く | 約 0.03 秒 |
| 22:30:20 / :30 / :41 | Misskey のクライアントが丸ごと読み直される（`sw.js`・同じ画像群を 3 回） | ―（モロヘイヤを通らない） |
| 22:30:29 | `notes/delete`（元ノート）＝**削除して編集** | ―（モロヘイヤを通らない） |
| 22:30:51 | `notes/drafts/create`（`scheduledAt` = 22:31:00・`isActuallyScheduled`） | 約 0.23 秒（Misskey 0.023 秒） |
| 22:31:00 | リプ元 `arounzp3wq` を **Misskey のキュー（`PostScheduledNoteProcessorService`）が投稿** | ―（HTTP を経ない） |
| 22:33:12 / 22:36:11 | 返信 2 本の `notes/create` | 約 0.27 秒ずつ |

- リプ元の本文は **22:30:51 の `drafts/create` でモロヘイヤを通っている**（pre_toot はここで掛かる）。
  22:31:00 の実投稿は Misskey 内部の予約投稿ジョブなので、**モロヘイヤのログに `notes/create` が無いのは正常**
- 同時間帯の 1 秒超はタグ辞書・読み辞書の更新（sidekiq・10 分おき）だけで、投稿の経路ではない。puma の遅延・エラーなし
- **体感の重さの候補**: タグづけ画面（`/mulukhiya/app/...`）は Misskey の SPA の外なので、**行って戻ると Misskey のクライアントが
  丸ごと読み直される**（22:30 台に 3 回）。サーバー側の遅さではない
- **Misskey 側も追ったが原因なし → 一時的なものとして打ち切り**（ユーザー判断）。misskey.log の 22:29〜22:31 に遅延・タイムアウトなし、
  ERR は定常のもの（削除済みアクターの Delete・削除直後の `aroul0c8xl` への Announce）だけ
- 📌 **手がかりとして残す（因果は不明）**: 22:30:52〜57 に `/proxy/preview.webp` が 4 回 403。
  `Refusing to proxy a request from another proxy` で、**プロキシ済みのアバター URL（`/proxy/avatar.webp?url=...`）を
  さらにプレビュー用プロキシへ渡していた**＝Misskey の仕様どおりの拒否。下書き保存の直後に出ている。
  `files/null/` はオブジェクトストレージの既定のパスで、直接の取得は当日 13 件とも 200

### 2026-09-28 セッション同期の記録

**本番には触っていない**（辞書台帳の生成と、shallu の Redis の uptime・ログを読んだだけ）。

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。**CI は直近 6 本とも `success`**
- **Dependabot**: open アラート **0 件**
- **open PR**: #4774（main → develop の戻し・5.38.1 の `resolv`）と #4768（レビュー残件）。**どちらも MERGEABLE でマージ待ち**
- **Codex / 申し送り**: 前回以降のマージは PR #4759 / #4767 / #4770 / #4773。
  修正コミットを確かめて **+1 を 3 件付けた**（#4768 の P2 ×2＝`20683748` / `22b44fda`、#4770 の P1＝`289609a6`）。
  ⚠ **#4770 の P2「MFM のメンション境界を Misskey だけに絞る」は返信で「後退ではない・別途判断」とした未修正のまま**
  （Mastodon のナウプレで `ラブ@pooza` が `ラブ@ pooza` になる。5.37.1 以前はもっと広く区切っていた）。→ **単独では直さず、#4748（v3.1.4 の取り込み）で実測して判断する**（09-28 ユーザー合意・#4748 にコメント済み）
- **chubo2**: `origin/main` と差分なし。§6-2 は 08-31（28 日）でスキップ。新 Issue は #258 / #259 / #260（いずれもモロヘイヤの実装に非関係）
- **harness upstream**: Mastodon v4.7.2 / Misskey 2026.9.1 とも verified と同版。`last_checked` を 09-28 に更新
- **辞書台帳**（chubo2 `4dfae45`）: **🔴 は前回と同じ 3 件**（直書き 1 / 台帳に無い 2）・**🔴 死亡 0**。
  🟡 の最大は gomander の `precure.ml/api/dic/v1/dic.json` **30/144**（前回 16/144）。#4659 の間欠の範囲と読む

#### 📥 pooza/makoto2 からの依頼 2 件（#4775 / #4747）

- **#4747**: 宛先を **v1.25.0 → v1.25.1** に差し替え、タイトルも直した。差は pooza/ginseng-core#657 の 1 commit・3 ファイル
  （タグで確認）。**読んだ効き方**: 429 に `Retry-After` が無ければ `X-RateLimit-Reset` を使うが、
  **`/http/retry/max_seconds`（60 秒）を超える待ちは叩き直さず即座に上げる**。→ 投稿の 3 時間窓では 1 回で諦めて 429 を透過する。
  ⚠ 窓が 60 秒以内なら puma のスレッドを持ったまま最大 60 秒眠るので、#4775 と合わせて 429 を実際に起こして確かめる
- **#4775**: `handle_gateway_error`（`controller.rb`）が上流の 429 のステータスと本文は透過するが、
  `Retry-After` / `X-RateLimit-*` を中継していない。**コードで確認した**（ヘッダを付けているのは `ConflictError` の `Retry-After` だけ）。
  size:S・マイルストーン未割り当て

#### ginseng-\* のピン判断（2026-09-28 の同期）

09-26 に各 gem で新しいタグが出ていた。**判断は宛先の差し替えだけで、マイルストーンは動かさない**:

- **core v1.25.1** → #4747（上）
- **redis v2.0.7 → v2.0.8**（`key?` を EXISTS で引き、キーをパターンとして読まない）→ #4746 の宛先を v2.0.8 に。
  ⚠ モロヘイヤは `metadata_storage.key?(uri)` 等で **`?` を含みうる URI をキーにしている**ので、効く側の修正
- **web v3.0.1 → v3.0.3**（`fetch_image` を既定で公開アドレスだけに・SlimRenderer）→ #4749 の宛先を v3.0.3 に。
  `Rss20FeedRenderer#fetch_image` は上書きしているので、既定の変更がそのまま効くかは取り込み時に確かめる
- **fediverse v3.1.0 → v3.1.4**（`escape_sigils` の境界 3 本・`TagContainer#member?`）→ #4748（5.40.0）の宛先を v3.1.4 に。
  固定中は v2.0.4（PR #4770）
- **youtube v3.0.1 → v3.0.2**（`search_channels` の失敗を GatewayError に）→ ③ 見送り。モロヘイヤは `search_channels` を使っていない

#### Sentry

- unresolved **26 件**・**コメント 0 は 0 件**
- 🆕 **`-2F`（Redis 接続拒否）count=29 と `-C`（`LOADING`）count=38 に、shallu で 09-26T03:02:50Z（JST 12:02）の新イベント。**
  Redis の uptime から再起動は同時刻。**同じ時間帯に pooza/chubo2#251（`4400d01`・12:10）で shallu に `redis` レシピを当てている**ので、
  その適用による再起動と読む。**判断は計画作業の一過性**。両方にコメントを残した
- **`-2X` は count=49 / lastSeen 09-26T06:40:07Z**（前回 48 → +1）。判断は据え置き＝外部ノイズ

### 2026-09-26 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。**CI は直近 6 本とも `success`**
- **Dependabot**: open アラート **0 件**
- **Codex / 申し送り**: 前回以降のマージは **PR #4753 / #4754 / #4757 / #4758 の 4 本**。行コメント・PR 本体コメントとも
  **Codex の指摘なし**。open PR は #4739（draft・`CONFLICTING` ＝上の赤 1 の version 1 行）だけで、新しいコメントなし
- **PR #4752（dependabot の ginseng グループ）は 09-24 にクローズ済み**（宛先ずれの理由をコメント済み）。#4702 もクローズ
- **マイルストーン**: 5.38.0 は **open 2**（#4352 / #4728）＋ draft PR #4739。**#4463 / #4579 は 09-25 に消化済み**で上の表どおり。
  🔴 **次の入口は変わらず「赤 2 件」**（develop へ main を merge ／ fediverse v2.0.1 の無毒化後退はユーザー判断待ち）
- **chubo2**: `origin/main` と差分なし・作業ツリーもクリーン。§6-2 は 08-31（26 日経過）でスキップ、§6-3 は 09-08 実施済み。
  新しい Issue は **chubo2#254**（writersbase-tools v1.7.1 反映）の 1 件でモロヘイヤ非関係。
  ✅ **前回の宿題「`fedi-test-harness/misskey` の着地確認」は `2acc483` で着地済み**（実走・昇格は 09-24 に消化済み）
- **harness upstream**: `last_checked` 09-24（2 日）でスキップ。Mastodon v4.7.2 / Misskey 2026.9.1 とも verified と同版
- **ginseng-\* のピン**: 09-23 の判断から変化なし（新しいタグなし。core v1.25.0 / fediverse v3.1.0 / piefed v0.1.2 /
  redis v2.0.7 / web v3.0.1 / style v1.1.13 がずれとして既知）

#### Sentry

- unresolved **26 件**・**コメント 0 は 0 件**
- **`-2X` は count=48 / lastSeen 09-25T15:10:07Z**（前回 41 → +7）。全件 `AnnictService#query` の ReadTimeout・5.37.1、
  内訳は zugoga / gomander / 他者（`instance-20220704-2044`）。**判断は据え置き＝外部ノイズ**。count の時点つきでコメントを残した
- **`-2Y` は count=5 のまま**（新規なし）、**`-1X` も新規なし**（最新は 09-22T22:38Z）

#### 辞書台帳

- **🔴 は前回と同じ 3 件**（直書き 1 / 台帳に無い 2）。**🔴 死亡は 0**（chubo2 `a9db002`）
- 🟡 の最大は **gomander の `precure.ml/api/dic/v1/dic.json` 16/144** と **zugoga の `mstdn.delmulin.com/api/dic/v1/common.json` 12/144**。
  ⚠ 前回 5/145 まで下がった vulcan の同ソースは 🟢 になったが、**同じ URL が zugoga で上がっている**＝ #4659 の間欠が機を変えて出ているだけと読む
- 実探査で 404 text/html が 4 件・応答なし 1 件（`pronruby.json`）。⚠ **判定はログ主・探査は注記**（#249 以降のツールの設計）で、
  該当ソースのログ上の判定は 🟢 / 🟡 のまま。#4659 の間欠 404 をたまたま踏んだものとして異常と読まない

#### 🔧 ローカル環境: システムの redis-server が 09-23 から落ちている

`Can't open the log file: Permission denied` で起動に失敗し、`disabled`。**`rake test` が 77 errors になる**（Redis 接続拒否）。
このセッションでは scratchpad にユーザー権限の `redis-server` を上げてテストした。⚠ **恒久対処（ログファイルの権限）は sudo が要る**

#### 赤 1 の対処: PR で main を develop へ戻した

ブランチ `fix/merge-main-5.37.1` で `git merge origin/main`。衝突は予告どおり `config/application.yaml` の version 1 行だけで 5.38.0 を採った。
`rake lint` 無指摘 / `rake test` **1441 tests・0 failures・0 errors**。`vips_block` / `blocked_upload_type` の 2 本は
**読み込まれて実行されている**（omit 一覧に出ない）ことを確認した。あわせてホットフィックス手順に 9「develop へ戻す」を足した

### 2026-09-24 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。**CI は直近 6 本とも `success`**
- **Dependabot**: open アラート **0 件**
- **Codex / 申し送り**: 前回以降のマージは **PR #4751 の 1 本**。Codex は「指摘なし」。open PR #4739 / #4752 にも
  新しいコメントは無く、**未消化ゼロ**
- **chubo2**: `origin/main` と差分なし。§6-2 は 08-31（24 日経過）でスキップ、§6-3 は 09-08 実施済み。
  新しいコミットは `3f543e7`（**ダイスキーを Misskey 2026.9.1 へ上げた**）。
  ⚠ 作業ツリーに `fedi-test-harness/misskey` の版を 2026.9.1 へ上げる**未コミット変更**がある＝**別セッションの作業**なので触っていない
- **マイルストーン**: 5.38.0 は **open 4**（#4352 / #4463 / #4579 / #4728）＋ draft PR #4739、5.39.0 に 6 件、5.40.0 に 1 件。前回から変化なし

#### 🆕 Dependabot の ginseng グループ PR #4752 — ⚠ そのままマージしない

`ginseng-core` v1.23.7 → **v1.24.0** / `ginseng-fediverse` v2.0.1 → **v3.0.0** / `ginseng-redis` v2.0.6 → v2.0.7 を
**1 本に束ねた** PR（CI は緑）。推移依存で `net-protocol` 0.3.0 → 0.4.0 / `bigdecimal` 4.1.2 → 4.1.3 も動く。

- ⚠⚠ **09-21 / 09-23 に決めた宛先と食い違う。**core は **v1.25.0（#4747）**、fediverse は **v3.1.0 を 5.40.0（#4748）**、
  redis は #4746（5.39.0）。**版も宛先もずれている**
- ⚠ **§6-1 の「`bundle update <gem>` と gem 単位で」に反する**（3 本まとめると赤が出たときに切り分けられない）
- ⚠ core は**pid ファイルの書き込み方が変わる**ので、ステージングで起動・停止・再起動を通してから出す判断が付いている
  （[[project_latent-landmine-fires-on-next-restart]]）。CI 緑は根拠にならない
- → **閉じるかどうかはユーザー判断**。取り込みは 5.39.0 で gem ごとに行う

#### 辞書台帳: 🔴 は 3 件で変化なし（chubo2 `f461102`）

- **🔴 は前回と同じ 3 件**（直書き 1 / 台帳に無い 2）。**🔴 死亡は 0**
- **vulcan の `mstdn.delmulin.com/api/dic/v1/common.json` は 🟡 33/144 → 5/145 に下がった。**
  ⚠ 前回「次の同期でも率を見る」とした件。**下がったことを「直った」とは読まない**（#4659 の既知の範囲で振れているだけ）
- 他の 🟡 もいずれも 1〜6/144 の範囲で入れ替わっているだけ

#### Sentry

- unresolved **26 件**・**コメント 0 は 0 件**（§5 のスクリプトで確認）
- **`-2X` は count=41 / lastSeen 09-24T10:46:16Z**（前回 37 → +4）、**`-2Y` は count=5 / lastSeen 09-23T17:16:18Z**（前回 4 → +1）。
  **足して 46**。1 日 2 件程度で 09-21〜23 と同じ密度。内訳は zugoga / gomander / 他者（`instance-20220704-2044`）。
  **判断は据え置き＝外部ノイズ**。両方に count の時点つきでコメントを残した
- **`-1X` は新規なし**（最新は 09-22T22:38Z の他者サーバー分のまま）

#### harness upstream

- 🔴 **Misskey 2026.9.1（09-23・stable）が出た。**セキュリティリリースで、**ダイスキーへは 09-24 00:45 に適用済み**
  （harness 未実走）。⚠ **検証は後追い**になる。台帳の `last_checked` を 09-24 に更新した
- 📌 **宿題（2026-09-24 ユーザー指示「終わったらこちらでもテストをしたい。次セッションでも構わない」）**:
  chubo2 側で harness の Misskey 版を 2026.9.1 へ上げる作業が進行中（同期時点で未コミット）。
  ⚠⚠ **次の同期では `cd ~/repos/chubo2 && git log origin/main -- fedi-test-harness/misskey` で着地を確かめ、
  着地していれば harness を 2026.9.1 で建てて `rake test` を実走し、`misskey.verified` を昇格する。**
  未着地なら持ち越し。使い終わったら基本は `stop.sh`（[[project_fedi-test-harness-usage]]）
  - ✅ **同日中に消化。**chubo2 側が 2026.9.1 の harness を建てた時点で実走し、**1488 tests・0 failures・0 errors・
    145 omissions**。`misskey.verified` を 2026.9.1 へ昇格した（詳細は台帳）
- Mastodon は v4.7.2 のまま・新しい RC なし

#### ginseng-* のピン: 09-23 の判断から変化なし

core v1.25.0（#4747・5.39.0）/ fediverse v3.1.0（#4748・5.40.0）/ piefed v0.1.2（#4750・5.39.0）/
redis v2.0.7（#4746・5.39.0）/ web v3.0.1（#4749・5.39.0）/ style v1.1.13（③ 見送り）。**新しいタグは出ていない**

### 2026-09-23 セッション同期の記録

**本番には触っていない**（辞書台帳の生成で本番 4 台へ SSH した読み取りのみ）。

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。**CI は直近 6 本とも `success`**
- **Dependabot**: open アラート **0 件**
- **Codex / 申し送り**: **前回の同期（09-21）以降、マージされた PR は 0 本。**直近マージ 8 本
  （#4744〜#4729）＋ open PR #4739 を再走査したが**新しいコメントは無く、未消化ゼロ**
- **chubo2**: `origin/main` と差分なし。§6-2 の Issue 棚卸しは **08-31（23 日経過・30 日未満）でスキップ**、
  §6-3 のドキュメント棚卸しは 09-08 実施済み
- **harness upstream**: `last_checked` が **09-20（3 日経過・4 日未満）なのでスキップ**
- **マイルストーン**: 5.38.0 は **open 4（Issue ベース）＋ draft PR #4739**（#4543 / #4570 を同日クローズ）、5.39.0 に **6 件**（#4749 / #4750 を同日に追加）、5.40.0 に 1 件

#### 辞書台帳: 🔴 は 3 件で変化なし（chubo2 `9e82981`）

09-21 に直した「直近 24 時間で判定する」形（pooza/chubo2#249）で 2 回目の生成。**母数は 4 台とも
144-145 にそろっており、回ごとに比べられる。**

- **🔴 は前回と同じ 3 件**（直書き 1 ＝ gomander の `script.google.com` 直引き / 台帳に無い 2）。**🔴 死亡は 0**
- ⚠ **前回まで全行に付いていた「(探査 404 text/html)」が今回は 1 つも出なかった。**
  生成時点の GAS がたまたま健常だっただけの**瞬間値**なので、**改善と読まない**（🟡 間欠は継続している）
- ⚠ **vulcan の `mstdn.delmulin.com/api/dic/v1/common.json` だけ 🟡 間欠 33/144（約 23%）。**
  前回 11/144 から上がっている。**同じソースを引く zugoga は 1/144** なので vulcan 側の事情。
  #4659 の既知の範囲だが、次の同期でも率を見る

#### Sentry

- 🔴 **`-2Y` を初回トリアージした。`-2X` と同一現象が別イシューに割れていたもの。**
  title（`Ginseng::GatewayError: Net::ReadTimeout`）も culprit（`Mulukhiya::AnnictService in query`）も同じで、
  count=4 / lastSeen 09-22T20:16:00Z。内訳は `instance-20220704-2044` 1（**他者サーバー**・GCP 既定のホスト名）/
  `zugoga` 1 / `gomander` 2。**判断は `-2X` と同じ＝ Annict 側の応答遅延によるノイズ。**
  ⚠⚠ **件数を見るときは `2X` と `2Y` を足して読む**（[[project_sentry-1x-zugoga-recurrence]] の逆パターン）
- **`-2X` は count=37 / lastSeen 09-22T15:10:01Z。⚠ 09-20 の密度上昇は続かなかった**
  （09-09: 2 → 09-20: 23 → 09-21: 34 → **09-23: 37 ＝ 2 日で 3 件**）。**判断は据え置き**（外部ノイズ・#4543）。
  ⚠ **「増えている」で起票しなかったのが正しかった**が、**減ったことも「解決」と書かない**
- **`-1X` の新規 2 件（09-22T22:30 / 22:38Z）は `server_name=mulukhiya` ＝ 他者サーバー。**
  ⚠ **その機体の release が 5.35.0 → 5.37.1 に上がっている。**本番側の最新は 09-19 の zugoga ＝ #4728 のまま
- **#4543 は群 2 が 8 件 → 7 件**（`2Y` を上の判断で片付けた）。残り 7 件は 07-29 以降の発生が無く、この 2 日も動いていない
- 3 件とも「いつの時点の count か」をコメントに残した（[[feedback_sentry-triage-needs-count-snapshot]]）

#### ginseng-* のピン判断（2026-09-23 の同期）

**09-21 に宛先を決めた 3 本のうち `ginseng-core` は版が進み、新たに 2 本がずれた。**

- 🔴 **`ginseng-core` は v1.24.0 → **v1.25.0** が出た。#4747 の宛先を差し替えた**（タイトルも変更）。
  差分は `pid ファイルを「同じ inode を書き換える」形から「作って rename」へ`（pooza/ginseng-core#643 / #650）と
  style 追随のみ。**同じ面（pid ファイル）の続きなので v1.24.0 で止める理由が無い。**
  ⚠ **注意点はむしろ強まる**（書き込み方そのものが変わる）。**ステージングで起動・停止・再起動を
  実際に通してから**出す（[[project_latent-landmine-fires-on-next-restart]]）
- 🆕 **`ginseng-web` v3.0.0 → v3.0.1 — ② #4749 として起票・5.39.0**（2026-09-23 ユーザー判断）。
  `fix: Package に http_class を足し、RSS20FeedRenderer の直書きをやめる`（pooza/ginseng-web#135 / #136）
- 🆕 **`ginseng-piefed` v0.1.1 → v0.1.2 — ② #4750 として起票・5.39.0**（同）。
  `fix: Service が http_class を無視して Ginseng::HTTP を直に作る`（pooza/ginseng-piefed#15 / #16）
- ⚠⚠ **上の 2 本は同じ型＝ [[feedback_fix-may-not-reach-through-ginseng]] の「gem がこちらの値を捨てる」。**
  モロヘイヤは `Package#http_class` で自前の `Mulukhiya::HTTP` を返しているのに、
  **gem 側が `Ginseng::HTTP` / `Ginseng::Web::HTTP` を直に作っていたので届いていなかった。**
  🔴 **「UA とロガーの差」で済む話ではない。**向こうがモロヘイヤで取った実測では、
  `Ginseng::HTTP#initialize` が `config_class` から設定を読むので、**フィード描画の HTTP だけ
  再送上限が 3 ではなく gem の既定 5 で回り、syslog の identity が `ginseng-core` になり、
  `Mulukhiya::Config` ではなく `Ginseng::Config` を見ていた**。
  ⚠⚠ **ログのマスク設定（`/logger/mask_fields` と #4511 の `mask_query_params`）も
  この経路には効いていなかった**ことになるので、**取り込み時に
  [[project_log-credential-exposure]] の走査対象にこの経路が入っていたかを確かめる**
- ⚠ **取り込むと再送上限が 5 → 3 に下がる**＝外部ソースの取得が今より早く諦める。
  辞書ソースの 🟡 間欠（#4659）と同じ面なので、**取り込み後に台帳の率を 1 回見る**
- **`ginseng-fediverse` v3.1.0（#4748 / 5.40.0）・`ginseng-redis` v2.0.7（#4746 / 5.39.0）は 09-21 の判断のまま。**
  `ginseng-style` v1.1.13 は ③ 見送りのまま（docs・rubocop 追随のみ）

#### ✅ 同日中に着地: #4543（Sentry の未トリアージ棚卸し）をクローズ

同期のあと「進めてください」で 5.38.0 の #4543 に着手し、**群 2 の 6 件を判定して閉じた。**

| Short ID | 判断 | 根拠 |
| --- | --- | --- |
| 9 | ✅ resolve | `AnnouncementWorker` が上流の 502 を受けたもの。07-29 を最後に 2 か月発生なし |
| E / S / W | ✅ resolve | Misskey のドラフト API が 400。**保持イベントが全部 `sweep`** |
| 29 | ✅ resolve | `MastodonController` の 404。`lbock` の単発 |
| 17 | ✅ resolve | **利用者起因**（下記） |

- ⚠⚠ **「機体が退役した」だけを根拠にしていない。**`E` / `S` / `W` の**コードは vulcan でも同じように
  動いている**。**08-22 のカットオーバーから 1 か月、同じシグネチャが 1 件も出ていない**ことを
  併せた上での判断で、**再発したら reopen してコードを疑う**旨を各コメントに残した
- 🔴 **`17` は #4543 本文の推測（SSRF allowlist が弾いた結果）が外れていた。**
  `ginseng-piefed` の `service.rb:92` の `uri.public?` は**ネットワーク的な到達性ではなく
  トゥートの公開範囲**（`TootURI#public?` ＝ `visibility == 'public'`）で、実体は
  **「公開でないトゥートを Piefed にクリップした」**。⚠ **動作は正しいのに例外にしているので、
  Sidekiq の再試行で 1 操作が 4 件に膨らむ**（count=20 ＝ 実際は 5 回程度の操作）。
  **gem 側で静かに諦める形にするのが本筋**なので、#4750 で piefed を触るときに上流へ提案する
- ⚠ **`28`（`7571753939`）は Sentry から消えていた**（`The requested resource does not exist`）。
  起票時の 16 件のうち 1 件は**追跡不能**
- ✅ **完了条件の最後の 1 項目（§5 の手順に「コメント 0 の滞留も見る」を足すか判断する）も片付けた。**
  **足した**うえで、**実行して 0 件であることを確かめる**形でスクリプトごと手順に置いた
  （実際に動かして確認済み。2026-09-23 時点は unresolved 26 件・コメント 0 は 0 件）

⚠ **監視を続けるものが 2 件残る**（どちらも障害ではなく外部依存のノイズ）:
**`2X` + `2Y`（Annict・足して読む）**と **`2Q`（辞書全滅・新規は他者サーバー分）**。

#### ✅ 同日中に着地: #4570（`Program` の編集系を `ProgramEditor` へ）

**PR #4751・`42507124`。**CI 緑・Codex 指摘なし。

- ⚠ **起票時から状況が進んでいた。**Issue は「**上限 200 行ちょうど**」と書いているが、
  **既に超えて抑止されていた**（2026-08-11 の `e4084d9e` で `rubocop:disable Metrics/ClassLength`）。
  [[feedback_milestone-items-may-be-already-done]] の逆で、**「まだ大丈夫」と書いてある側が陳腐化していた**
- 編集 5 メソッド＋`generate_key`、ロック・正規化・Annict 解決を移した。
  **`Program#save` は残してエディタへ委譲**（auto_update の pull と編集が**同じロックで
  直列化される** #4534 の性質を壊さないため）
- ⚠ **分けても壊れない根拠を先に取った**: `ProgramFetcher` はプロセス内に状態を持たず
  （キャッシュの実体は Redis・`cached_data` は毎回引く）、ロックの実体も Redis 側で key は 1 つ。
  **別インスタンスでも読み書きが食い違わないし、直列化も効く**
- ⚠ **ロックの正テストは移動先を追いかけた。**`Program#save` 越しのケースは残したので、
  **委譲がロックを素通りしたら赤になる**
- **disable を外した。`Program` 85 行 / `ProgramEditor` 182 行（上限 200）**。
  ⚠⚠ **エディタは上限まで 18 行しかない。**次は Annict の 6 メソッドが自然な切り口。
  **また行数合わせで無関係なメソッドを潰さないこと**（#4534 の `persist` がそれ）

⚠ **ローカルの赤 2 件は develop でも落ちる環境由来**（`'/program/auto_update' not found` と
Time の Redis 往復）。**stash して develop の内容で回し、同じ内訳であることを確かめてから出した**。
⚠ `ProgramTest` は `livecure?` が false だと丸ごと omit されるので、**検証の間だけ
`var/program.yaml` を置いて実走**させた（48 tests・後で削除）。

#### chubo2 側で動いたこと（こちらの作業ではない）

- **pooza/chubo2#184（シークレットを sops + age で暗号化して git に置く）が着地した**（`3a93278`）
- ⚠ **pooza/chubo2#253「既に露出した資格情報を再発行する」に、モロヘイヤの告知 webhook が入っている。**
  **ユーザー判断で低優先**（元々 private リポジトリに平文で置いていた経緯があり、深刻に扱わない）。
  差し替え後に `misskey_emoji_sync` を 1 回手で走らせる手順まで向こうに書いてある。**こちらから先回りしない**

### 2026-09-21 セッション同期の記録

**本番には触っていない。**

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。**CI は直近 5 本とも `success`**
- **Dependabot**: open アラート **0 件**
- **Codex / 申し送り**: 直近マージ 8 本（#4744〜#4729）＋ open PR #4739 を横断走査。**未消化ゼロ。**
  指摘は #4744 の P2 1 件のみで、`87fd7111` で消化・返信＋リアクション済み
- **chubo2**: `origin/main` と差分なし。§6-2 の Issue 棚卸しは 08-31（21 日経過）でスキップ、
  §6-3 は 09-08 実施済み
- ⚠ **辞書台帳: 再生成できず。**本番 4 台すべて SSH が `Connection timed out`（VPN 未起動と見る）。
  中身が空の台帳になったので**コミットせず破棄**した。次の同期で回し直す
  → ✅ **09-22 00:25 JST に回し直してコミット**（chubo2 `4f1bcac`）。🔴 は前回の 3 件に
  gomander の `precure.ml/api/dic/v1/dic.json`「死亡」が 1 件増えたが、**偽陽性**。
  0 時のログローテート直後で gomander / zugoga の母数が 2 回しかなく、その 2 回が両方 404 だった。
  前日分（.0.gz）は 144 回中 9 回が空（約 6%）＝ #4659 の 🟡 間欠と同水準。
  → ✅ **生成スクリプトを直近 24 時間で判定するよう直した**（pooza/chubo2#249 / #250、
  台帳は chubo2 `5fcfa97`）。母数は 4 台とも 144 前後にそろい、dic.json は 🟡 間欠 12/144 に戻った。
  **何時に回しても母数が揺れない**ので、🟡 の n/m は回ごとに比べられる。
  ローテート設定の不揃い（shallu は cookbook と実機がずれて zstd）は pooza/chubo2#251 で依頼済み
- **harness upstream**: `last_checked` が 09-20（1 日）なのでスキップ
- **マイルストーン**: 5.38.0 は **open 7**（前日と同じ）。5.39.0 に 1 件

#### Sentry

- ⚠ **`-2X`（Annict `Net::ReadTimeout`）の密度が上がっている。**count=34 / lastSeen 09-20T23:30:07Z。
  **前日 23 → 1 日で 11 件増**（前回は 10 日で 21 件）。zugoga と gomander が**ほぼ同時刻に揃って落ちる**ので
  Annict 側の応答遅延と読み、判断は前日どおり外部ノイズ（#4543）。**次の同期でも count を取り直す**
- **`-7`（Redis `ReadTimeoutError`）に vulcan / 5.37.1 の単発 1 件**（09-18T22:59Z・count=34）。
  07-22 以来の新イベント。単発なので 04-25 の判断を維持
- **`-2Q` の新規は全部 `server_name=mulukhiya`（他者）**。本番の発火ではない。
  ✅ **先方の管理人から相談を受け、原因は GAS のタイムアウトと確定した**（先方の syslog）。
  **既知の間欠（#4659 系）と同じ件**として扱い、受け皿は #4690 にコメントで寄せた
  - ⚠ **9/16 に出始めたのは先方の 5.35.0 → 5.37.x アップグレードと同時刻。**5.36.0 の #4659 ②
    （全滅は last-good で埋めても鳴らす）で**黙っていた回が見えるようになった**だけ。新しい故障と読まない
  - ソース数が少ないサーバーでは、1 本の間欠がそのまま「全ソースが空」になる。
    `Net::ReadTimeout` は #4689 で再送済み（30 秒 × 2 回）なので、**再送しても取れなかった回だけが鳴る**
  - ⚠ **先方の発火はこのまま続く（設計どおり）。**利用者影響は無い（ソース単位の last-good で埋まる）
- ⚠ **観測の穴: `StandardError#alert` は付帯情報を Sentry に渡していない**
  （[refines.rb](../../app/lib/mulukhiya/refines.rb) の `Sentry.capture_exception(self)` に `values` が無い）。
  syslog には出るが Sentry では空で、**-2Q の `sources` / `cached_entries` が見えず、他者サーバーの相談に
  Sentry だけでは答えられなかった**。全 alert 共通。**#4745 として起票した**（extra は `scrub_sentry_event` を素通りするので `LogScrubber` を通してから渡す）
- 3 件とも「いつの時点の count か」をコメントに残した

#### ginseng-\* のピン判断（2026-09-21 の同期）

**4 本が 09-20 に一斉に新版を出した。**どれも急ぎではないので、**宛先だけ決めた**（ユーザーと合意）:
**ginseng-redis → #4746 / ginseng-core → #4747（ともに 5.39.0）、ginseng-fediverse → #4748（5.40.0 を新設）**。
fediverse を分けたのは、タグの抽出結果が変わる変更をデーモン周りの変更と同じリリースに混ぜないため。

- **`ginseng-redis` v2.0.6 → v2.0.7 — ② 5.38.0 で取り込む候補（小さく、利が直接ある）。**
  `INCR` を曖昧な失敗（`ReadTimeoutError` 等）で撃ち直さなくした。コメントで
  **モロヘイヤのヒステリシスのカウンタが二重に進む＝早すぎる通知**を名指ししている。
  ⚠ **#4742（ロックの acquire/release がリトライに乗っていない）は直らない**（別経路・`redis.call` 直叩き）
- **`ginseng-core` v1.23.7 → v1.24.0 — ② ただしステージング実測が要る。**`Daemon` / `PidFile` の
  hardlink・symlink 対策、`restart` の終了コード、`CommandLine` ログの資格情報マスク。
  ⚠ **起動時だけ走る経路なので CI 緑を根拠にできない**（[[project_latent-landmine-fires-on-next-restart]]）。
  sidekiq の pid 問題（pooza/chubo-core#37）と同じ面に触る
- **`ginseng-fediverse` v2.0.1 → v3.1.0 — ② 破壊的・急がない。**v3.0.0 は**ハッシュタグ判定を
  Mastodon v4.7.2 へ写し直し**（`＃全角` が抽出される / `あ#タグ` `(#tag)` は抽出されなくなる）と、
  **資格情報付き要求でリダイレクトを追わない**（3xx を例外化）。タグの抽出結果が変わる＝
  **デフォルトタグ・辞書タグの出力が変わる**ので harness 実走が要る。v3.1.0 は `to_utf8` の外出し
  （pooza/ginseng-fediverse#276 / #277）
- **`ginseng-style` → v1.1.13 — ③ 見送り。**docs・プラグイン雛形・rubocop 1.91.0 追随のみ

### 2026-09-20 セッション同期の記録

⚠ **ニチアサ（08:30-09:00）通過後の 09:50 に実施**（[[project_nichiasa-window-is-the-product]]）。
**本番には触っていない。**

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。**CI は直近 4 本とも `success`**
- **Dependabot**: open アラート **0 件**
- **Codex / 申し送り**: 直近マージ 12 本＋ open PR を横断走査（レビューコメントと PR 本体コメントの両方）。
  **未消化ゼロ。**指摘のある 2 件（#4716 の P1 / #4715 の P2）はいずれも**返信＋リアクションが揃っている**
- **chubo2**: `origin/main` と差分なし。§6-2 の Issue 棚卸しは **08-31（20 日経過・30 日未満）でスキップ**、
  §6-3 のドキュメント棚卸しは 09-08 実施済み
- **辞書台帳**: 再生成してコミット。🔴 は**前回と同じ 3 件で変化なし**（直書き 1 / 台帳に無い 2）。
  ⚠ 🟡 間欠は**母数の窓が 69-71 → 57-59 に縮んだ**ので件数も減っているが、**率はほぼ同じ**。
  改善と読まない（#4659 の既知）
- **harness upstream**: `last_checked` が 09-16 で 4 日経過したので実施。**Mastodon v4.7.2 /
  Misskey 2026.9.0 とも verified と同一で、新しい stable も RC も無い。**⚠ 09-15 の 4.6.8 / 4.5.18 /
  4.4.25 は**古い系列のバックポート**なので対象外。`last_checked` のみ 09-20 に更新
- **マイルストーン**: 5.38.0 は **open 7 / closed 3**（Issue ベース）。5.39.0 に 1 件

#### ✅ 同日中に着地: `ginseng-fediverse` v2.0.1（#4740 / PR #4741）

保留を解く提案をユーザーが受けたので、**同じセッションで 5.38.0 へ取り込んだ**。
根拠と実測は上の「取り込み済み」節に書いた。⚠ **本番に届くのは 5.38.0 のリリース時。**

#### Sentry: 過去のトリアージを 1 件取り下げた

- 🔴 **`-2X`（`Net::ReadTimeout` / culprit `Mulukhiya::AnnictService in query`）を再トリアージした。**
  2026-09-09 に **count=2 のまま「一過性・対応不要」**と書いていたが、**今日 count=23 /
  lastSeen 09-18T15:00:07Z**。10 日で 21 件増えている。内訳は `zugoga` 13 / `gomander` 10 で、
  release は 5.36.0 → 5.37.0 → 5.37.1 をまたぐ＝**版に紐づかない**。
  ⚠ ユーザー影響は観測されていない（エピソード辞書は last-known-good が残る）ので
  **障害ではなく外部依存のノイズ**。受け皿は #4543 にコメントで寄せた
  - ⚠⚠ **教訓: `count` が小さいうちに「一過性」と書くと、増えても誰も見直さない。**
    今回気づけたのは**コメントに「いつの時点の count か」が書いてあった**から。この作法を続ける
  - ⚠ **#4577 の「Annict staleness が無音」とは別物。**あちらは `e.log` 止まりで Sentry に出ない経路、
    これは alert に出ている側
- **`-2Q`（辞書全滅）の最新は 09-19T19:35:11Z / `server_name=mulukhiya` ＝ 他者サーバー。**
  **本番 4 台の発火ではない**（`shallu` 本体は 09-05T19:09Z が最後のまま）。09-16 の見分け方がそのまま効いた
- **`-1X` の最新は 09-19T00:02:13Z / `zugoga`** ＝ #4728。**5.38.0 が出るまで鳴り続ける**（既知・方針どおり）

### 2026-09-16 セッション同期の記録（2 回目）

**午前の同期（`9f81add1`・05:47）の続き。**差分だけ書く。

- **ブランチ**: `develop` は `origin/develop` と同一・未コミット無し。**CI は直近 6 本とも緑**
- **Dependabot**: open アラート 0 件
- **Codex**: 直近 9 マージ PR（#4736〜#4717）＋ open PR #4732 を横断走査。**未消化なし**
  （指摘のあるコメントは 1 件も無く、`Didn't find any major issues` のみ）。
  ⚠ PR #4736 の `pooza` コメント（v4 の CI が死んでいる申し送り）は **#4737 で受け皿を起票済み**
- **harness upstream チェック**: `last_checked` が当日（09-16）なのでスキップ
- **chubo2**: `origin/main` と差分なし。§6-2 の Issue 棚卸しは 08-31、§6-3 のドキュメント棚卸しは
  09-08 実施済みなのでどちらもスキップ
- **辞書台帳**: 再生成してコミット（chubo2 `09796cd`）。🔴 は**前回と同じ 3 件で変化なし**。
  🟡 間欠は母数の窓が 22-23 → 69-71 に広がった分だけ件数が増えただけ（率は同程度・#4659 の既知）
- **ginseng-\* のピン**: **ずれは 2 本のみで、午前の判定から変化なし。**
  `ginseng-fediverse` v2.0.0 は **pooza/ginseng-fediverse#276 が open のまま**なので保留継続（v2.0.1 待ち）。
  `ginseng-web` v3.0.0 は **PR #4732 が open・CI 両系 SUCCESS で、マージ可能な状態**
- **マイルストーン**: 🧹 **5.37.0（#635）を close した**（open 0 / closed 14・09-10 に出荷済みなのに開いたままだった）

#### 🔴 Sentry: 今日の新規イベントは**全部他者サーバー**から出ている（→ #4543）

⚠⚠ **`server_name=mulukhiya` の機体の特定を、2026-08-28 から 3 週間「次の同期へ持ち越し」にしていた。**
**この持ち越しが間違いだった。**追って特定する話ではなく、**切り分けて除外する**話だった。

| Sentry | JST | server | release | 中身 |
| --- | --- | --- | --- | --- |
| `-1X` | 09-16 07:03 / 07:13 | **`mulukhiya`** | 5.35.0 | `FeedUpdateWorker`・シェルの null byte |
| `-J` | 09-16 09:43 ×3 | **`mulukhiya`** | 5.35.0 | Redis 接続拒否 6379/3（起動順の族） |
| `-2Q` | 09-16 09:54 / 10:04 | **`mulukhiya`** | **5.37.1** | 辞書が全滅 |
| `-2Q` | 09-16 10:24 / 10:34 / 10:44 | **`mulukhiya`** | **5.37.0** | 同上 |

⚠⚠ **本番 4 台からの新規は 1 件も無い。**

##### 🔴 見分け方が確定した: **FQDN を名乗らない `server_name` が他者**

`server_name` タグの内訳を取り直して確定した。⚠ **この DSN には他者のモロヘイヤが少なくとも 2 台流れ込んでいる。**

| `server_name` | 初出 | 最終 | |
| --- | --- | --- | --- |
| `mulukhiya` | 2026-06-23 | **2026-09-16** | ⚠ 他者 |
| `instance-20220704-2044` | 2026-06-23 | 2026-08-22 | ⚠ 他者（GCP 既定のホスト名） |
| `lbock.b-shock.co.jp` / `sweep.b-shock.co.jp` | | | ✅ 自分（**退役済みでも FQDN を名乗る**） |

- 🔴 **初出が 2 台とも 2026-06-23** で、**2026-05-31 に合意した姉妹サーバー管理人の DSN 合流**
  （[[project_cureskey-sister-server]] の案 A）と一致する
- ⚠ **`mulukhiya` の指紋**: kernel `PMX 7.0.14-14`（2026-08-22 ビルド）/ ruby 4.0.6 /
  `environment=production` / sidekiq。**今の pve（`7.0.2-6-pve`・CT 10 台とも同一）より新しい**ので
  この pve の上には無い。⚠ **これは「フリート表に無い自分の機体」ではなく
  「向こうが自分の Proxmox で動かしている」と読む。**版が 1 時間で 5.35.0 → 5.37.1 → 5.37.0 と
  動いていたのも、**向こうの管理人が今朝アップグレードしていた**と読める
- ⚠⚠ **一度 pooza/chubo2#241 として「未特定の機体」を起票したが、前提が違ったのでクローズした。**
  **インフラの課題ではない**（こちらから直せない）。受け皿は **#4543**（Sentry 棚卸し・5.38.0 在籍）にコメントで寄せた

##### 本番側の読み直し

- ⚠ **`-2Q` を「shallu の辞書がまた全滅した」と読まないこと** ——
  **shallu 本体での発火は 2026-09-05T19:09Z が最後で、以後 11 日間出ていない**
- ⚠ **`-1X` の本番側の最新は 09-14T00:24Z の zugoga**（`config validation` ＝ #4728）。
  **修正は develop にしか無いので 5.38.0 が出るまで鳴り続ける**（午前に記録した方針のとおり）
- 判定と訂正は Sentry の `-2Q` / `-1X` にコメントとして残した
