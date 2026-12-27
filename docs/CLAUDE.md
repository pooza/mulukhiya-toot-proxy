# mulukhiya-toot-proxy 開発ガイド

## プロジェクト概要

通称「モロヘイヤ」。各種ActivityPub対応インスタンスへの投稿に対して、内容の更新等を行うプロキシ。

- **技術スタック**: Ruby 4.0 / Sinatra 4.1 / Sidekiq 8.1 / Puma / Vue 3
- **DB**: PostgreSQL (Sequel ORM) / Redis
- **テンプレート**: Slim / SASS
- **ginseng-\*系gem**: 自作フレームワーク。必要に応じて全て更新してよい

## 主要ユースケース: プリキュア実況・感想投稿ワークフロー

開発者本人（pooza）は概ね毎晩プリキュアを視聴し、視聴直後に感想を書く活動を数年継続している。加えて、毎朝の挨拶投稿の末尾にその日の番組表まとめ（開始時刻 + 作品名 + 話数 + サブタイトル）を付ける運用も並走している。番組表・実況機能、capsicum のエピソードブラウザ、Annict 連携、エピソード感想投稿、番組表エディタのコピー機能などはすべてこのワークフローを支えるために作られており、プロダクト設計の中心的な駆動力。

設計判断時の評価軸:

- **毎晩のルーチンでどれだけ手数が減るか** を第一の評価軸にする
- ただし「pooza 専用」に作り込まず、**他ユーザーが同じフローに乗れる汎用性** も同等に意識する。capsicum 側 UI は最初から他ユーザー利用を想定した設計に寄せる（実装は pooza 専用で始めても、将来マルチユーザー化できる構造にしておく）
- モロヘイヤ側の管理画面（番組表エディタ等）は当面 pooza 専用で問題ない
- 新機能を提案するときは「毎晩のルーチンのどこが楽になるか」を具体的に述べる

関連: #4227（Annict 視聴記録・感想投稿 API、本ワークフローの最終ピース） / 番組表リニューアル系 #4234-#4237 / #3157（Annict records/:id 経過観察）。

## 設計方針: 本体改造の最小化

モロヘイヤの存在意義は「Mastodon / Misskey 本体への改造を減らす」こと。姉妹サーバーを含む本体側へのパッチを避けて、プロキシ層でふるまいを足す設計。

**理由**: 本体 upstream のバージョンアップや fork 切り替え時の摩擦を最小化するため。パッチが増えるほど upgrade 工数と衝突リスクが膨らむ。

**判断基準**:

- 設計・実装の判断基準として常に「これは本体に手を入れずに実現できるか？」を優先する
- 本体側 DB スキーマ変更（UNIQUE 制約追加、カラム追加等）は原則として行わない
- モロヘイヤが本体より厳しい制約を勝手にかける選択も避ける（upgrade 整合が崩れる）
- TOCTOU レース等、本体と同じ race を抱えている場合はむしろ「本体と揃っている」ことをもって受容する（例: Misskey `/api/sw/register` の SELECT-then-INSERT、5.19.0 R8 判断）
- 例外として PGroonga 採用（pooza/mastodon, pooza/misskey 双方に起票済み）は検討対象。緊急ではないため折を見て実施予定

## 設計方針: SNS の状態ストアには SELECT しかしない

モロヘイヤは Mastodon / Misskey の Postgres を Sequel で直読みするが、**書き込まない**。SNS の Redis に対しても同様。スキーマの所有者は SNS 側であり、SNS 自身のマイグレーションが与り知らない書き込みを外から入れると、アップグレード時の整合が壊れる。

**唯一の例外: Misskey の `sw_subscription`**（[misskey_service.rb](../app/lib/mulukhiya/service/misskey_service.rb)）。

- 行の `create` / `update` / `delete`（`for_update` + トランザクション）
- あわせて Misskey の Redis キャッシュ `kvcache:userSwSubscriptions:v2:<userId>`（2026.12.1 以降）と `kvcache:userSwSubscriptions:<userId>`（2026.12.0 まで）を `del`（行を書き換えたら飛ばさないと Misskey が古い値を読むため）

やむを得なかった理由は、Misskey の `/api/sw/register` が重複 subscription を溜め込むうえ、**それを修復する API が無い**こと。#4408 で導入し、#4420 で決定化・トランザクション化した。

### 二つの方針が衝突したら、本体改造を採る

「本体改造の最小化」（上節）と本節は衝突しうる。**本体を触らずに済ませる代償がモロヘイヤ側の非 SELECT なら、本体改造のほうを採る。** モロヘイヤは本体改造を減らすための仕組みだが、そのために SNS の状態ストアを外から書き換えるのでは目的と手段が逆転する。非 SELECT は「他に手が無いとき」の選択肢に留める。

**判断の前例（2026-08-01）**: ダイスキーのリモート `drive_file` 期限切れ（195 万行・うち 97.1% が誰もフォローしていない著者のもの）を、モロヘイヤの Sidekiq ワーカーでやるか Misskey 本体の fork でやるかを検討し、**fork を採った**。行削除と Object Storage の実体削除を伴い、非 SELECT を二重に踏むため。`CleanRemoteNotesProcessorService` の改造版（デフォルトタグ付き投稿を削除対象から除外）という前例が既に daisskey ブランチにあり、`CleanRemoteFilesProcessorService` を同じ形で拡張できる。詳細は pooza/chubo2#35。

## 姉妹サーバーとコミュニティ設計

モロヘイヤは複数の SNS サーバーで稼働しており、一部は「姉妹サーバー」の関係にある。

- **姉妹サーバー**: 同じデフォルトハッシュタグを持ち、同一リレーサーバー（`deas.b-shock.co.jp`）に接続しているサーバー同士
- **仕組み**: `DefaultTagHandler` が投稿にデフォルトハッシュタグを自動付与 → リレー経由で姉妹サーバーに伝播 → タグタイムラインが同期し、同じコミュニティとして機能
- **姉妹関係**: デルムリン丼 ↔ ダイスキー（同一管理者）、キュアスタ！ ↔ 外部管理のダイスキー（異なる管理者）

`DefaultTagHandler` は実装としてはシンプルだが、コミュニティ運用の基盤を支える重要なハンドラー。

### デフォルトハッシュタグは upstream で却下済み（再提案しない）

タグの**付与**はモロヘイヤ（`DefaultTagHandler`）が担うが、**読み取り経路**——ローカルタイムライン・streaming チャンネル・検索がそのタグでコミュニティを構成する部分——はプロキシの射程外で、`pooza/misskey` の `daisskey` ブランチ（および `pooza/mastodon`、[pooza/mastodon#925](https://github.com/pooza/mastodon/issues/925)）の fork が担っている。

**この機能は misskey-dev へ PR 済みで、却下されている。** 理由は 2 点:

1. **既存機能のふるまいを変えてはならず、完全な追加機能でなければならない** — 現行 fork は `local-timeline` の `note.userHost IS NULL` をタグ条件に置き換え、`SearchService` の `host: '.'` を同様に分岐させ、`NoteCreateService` の fanout でリモート投稿を `localTimeline` へ流している。いずれも既存の意味を変えている
2. **設定はファイルではなくコントロールパネルから行えなければならない** — 現行 fork は `.config/default.yml` の `defaultTag` を読む

**config ゲートで未設定時にバニラ挙動へ倒れる書き方になっているが、それはマージ衛生の話であって upstream の受け入れ基準とは別物。** 満たしていない。再提案するなら上記 2 点を満たす設計（既存エンドポイントに触れない新規タイムラインを、`meta` テーブル経由の設定で追加する等）から作り直しになる。**現状の形のまま出し直しても通らない。**

なお `CleanRemoteNotesProcessorService` の fork のうち、statement_timeout 耐性（upstream #17057 の回避策）にあたる部分は挙動も設定も変えないため、この 2 基準に抵触せず upstream 化の余地がある。fork の中で唯一 upstream の既存行を大きく書き換えている箇所（+78/−25）でもあり、マージ痛を減らす効果も大きい。

## カスタムフィードの残置（cure-api との切り分け）

cure-api 独立化（#4144）でカスタム API（`/api/custom`）は完全削除されたが、**カスタムフィード**（`/feed/custom`、`custom_feed.rb` + `command_line.rb`）はモロヘイヤ側に残置されている。利用者は2名。`Open3.capture3` を使うが Bundler 環境切替が無いため EPIPE 系の問題は起きていない。

cure-api 側を触るときに「カスタムフィードも一緒に整理」と思い込まないこと。両者は名前が似ているが完全に別系統。

## media_catalog の既定値（Mastodon・Misskey とも有効）

`media_catalog` 機能（`/mulukhiya/api/media`、`/feed/media`、`MediaCatalogUpdateWorker`、Mastodon WebUI のメディアフィード）の既定値は、
**Mastodon・Misskey とも `true`**（Mastodon は 5.41.0・#4789、Misskey は 5.43.0・#4838）。5.23.0〜5.40.x は両方 `false`（実験的扱い・#4343）、5.41.0〜5.42.x は Misskey だけ `false` だった。

**経緯**: 2026-05-19 に、底値 175 秒級の重い SQL が DB の接続プールを専有して全サーバーが投稿不可になり、5.23.0 で既定を無効にした。
決着は #4393 の **B 案（ローカルアカウント駆動の LATERAL merge・PR #4613）**で、🔴 **追加の index は要らない**。
⚠ **partial index（候補 A・`idx_mlkhy_statuses_local_catalog`）は不採用**（170 秒 → 約 10 秒止まり）。zugoga にだけ残っているが、
無い shallu / gomander でも 1 秒未満で成立している（2026-10-12 に本番 3 台で確認）。揃えるかは pooza のインフラだけの話で、受け皿は pooza/chubo2#272。

**現在の状態**:

- `/features` API で `media_catalog: bool` を露出（capsicum / モロヘイヤ WebUI の事前判定用）
- 無効のときの API は 503 + `{ "available": false, "items": [] }`（404 と区別し「機能未提供」ではなく「現在 OFF」を伝える）
- 重さは**ローカルアカウント数にほぼ比例**（温まった 1 クエリで 47 アカウントが数十 ms、384 が 0.5〜0.6 秒）。⚠ 384 超は未検証・冷えた初回は 384 で 12 秒
- Misskey の重さはローカルのノート数に比例（ダイスキーで 1 ページ目 69 ms・ワーカー 10.5 秒）。⚠ 桁で多いサーバーは未検証
- 戻し方は overlay に `/mastodon/data/media_catalog: false`（Misskey は `/misskey/data/media_catalog: false`）。見るものは `/mulukhiya/api/health` の `postgres.pool.waiting`
- ⚠ **他の運用者への責任は注意書きまで**（2026-10-01 の合意）。アカウント数を見て警告する等の自動の安全策は入れない。index の作成も案内しない
- ⚠ Misskey はきゅあすきー等の他者運用があり、5.43.0 へ上げただけで有効になる。リリースノートに戻し方と見るものを書く（#4838）

詳細は [media_catalog.md](media_catalog.md)。

## tomato-shrieker との連携

詳細は [tomato-shrieker-integration.md](tomato-shrieker-integration.md) を参照。Webhook digest の生成要素・連携フロー・インシデント履歴をまとめている。

## Ruby の版を上げる

1. **サーバーが先。**chubo2 で全台の rbenv に新しい版を入れ、YJIT まで確かめてから `.ruby-version` の PR を出す（逆にすると起動しない・#4853）
2. ⚠ **同じ PR で `Gemfile.lock` の `BUNDLED WITH` を、その Ruby の同梱の bundler へそろえる**（2026-10-24 ユーザー承認）。
   同梱の版は `RBENV_VERSION=<版> gem list bundler` の `default:` で見て、`bundle update --bundler=<その版>`。
   そろえておけば、サーバー側は `rbenv install` だけで済む
3. **Ruby を上げない回は `BUNDLED WITH` を動かさない。**動いていたら PR の差分で戻す

⚠ 以前は決まった段が無く、手元の bundler の版が書き込まれるだけで 4.0.6 → 4.0.18 と十数回動いていた。
5.43.0（Ruby 4.0.9・同梱 4.0.20・lock 4.0.18）ではステージングと本番の全台で `gem install bundler -v 4.0.18` が要った。
**5.44.0 の頭で 4.0.20 へそろえる。**Ruby の配布は ginseng-style（pooza/ginseng-style#131 の型）が全リポジトリへ回している。

## ブランチ戦略

| ブランチ | バージョン | 目的 |
| --- | --- | --- |
| `main` | 5.x (デフォルト) | リリース済み安定版。clone時にユーザーが得るブランチ |
| `develop` | 5.x | 開発ブランチ。日常の作業はここで行う |
| `v4` | 4.x | Pleroma/Meisskeyユーザーの継続サポート |

### リリースフロー

1. `develop` で開発・コミット
2. リリース時に `develop` → `main` へPRを作成しマージ
3. `main` でタグを打ちリリース

### 4.x系メンテナンス方針

#### 受け入れる変更

- 脆弱性対応（gem更新、コード修正）
- `bundle update`（定期的な依存更新）
- 小規模バグ修正（既存機能の不具合修正）
- 5.0からのバックポート（下記基準を満たすもの）

#### 受け入れない変更

- Pleroma/Meisskeyの新機能追加
- 大規模なリファクタリング
- 新しい外部サービスとの連携追加
- 破壊的な設定変更

#### バックポート判断基準

5.x（main）の変更を4.x（v4）にバックポートする場合、以下を全て満たすこと:

1. **影響範囲が小さい**: 変更ファイルが少なく、既存機能への副作用が限定的
2. **即効性がある**: セキュリティ修正、ユーザーに直接恩恵のあるバグ修正
3. **依存変更を伴わない**: 新しいgemの追加や、既存gemのメジャーバージョン変更を含まない
4. **4.xのSNS構成と互換**: Pleroma/Meisskey含む4タイプ構成で動作すること

v5-plan.md でP1に分類されたIssueがバックポート対象の目安。

#### メンテナンスのタイミング

Dependabotセキュリティアラートが発生したときに、セキュリティ対応と合わせて溜まった小修正のバックポートもまとめて行う。

### ブランチ命名規則

| 用途                      | パターン          | 例                                |
|---------------------------|-------------------|-----------------------------------|
| 4.xリリース作業           | `dev/{version}`   | `dev/4.35.7`                      |
| 5.xのIssue作業（必要時）  | `feature/{issue}` | `feature/4031-remove-meisskey`    |

- 通常は `develop` ブランチで作業する
- 大規模な変更や並行作業が必要な場合のみ feature ブランチを作成し、`develop` にマージする

### 4.x系の更新確認手順

```bash
# 1. v4ブランチで作業
git checkout v4

# 2. bundle update
bundle update

# 3. lint実行
bundle exec rake lint

# 4. 差分確認
git diff Gemfile.lock

# 5. 問題なければコミット
```

## 開発中: 5.52.0

**5.52.0**（[マイルストーン](https://github.com/pooza/mulukhiya-toot-proxy/milestones)・2026-12-14 に新設・`config/application.yaml` の版は同日 `f387f9d2` で 5.52.0 へ）:

- #4976（ginseng-\* を最新へ）: 同期でピンが 5 本ずれていた。新しいマイルストーンの着手前なので、まとめて取り込む（ユーザー判断）。core v7.3.0・fediverse v10.0.2・piefed v0.8.0・web v5.0.0・style v1.1.16（rubocop 1.93）。gem ごとにコミットを分けた
  - ⚠ 挙動が変わる: 末尾に全角「＃」のタグだけの行がある投稿を「タグを付け直す」と、その語がタグになる（fediverse v10.0.1）。`/piefed/communities` で PieFed の障害が 403 → 502（piefed v0.8.0）
  - fediverse v10.0.0 の `upload_remote_resource` の受信上限は、こちらが丸ごと上書きしているので届かない。web v5.0.0 の `Ginseng::Web::PublicHost` は使っていない（`Ginseng::PublicHost` を直に使う）
  - 2026-12-24 に 4 本を足した（ユーザー判断）: core v7.5.1・fediverse v10.0.5・piefed v0.9.0・redis v3.0.0。core は、ログに URI や設定のオブジェクトを渡すと資格情報が平文で出る不具合の修正（こちらの呼び出しに該当は見当たらない）
  - ⚠ 挙動が変わる: 確認できない投稿（消えた投稿の 404 を含む）の PieFed クリップは、例外でなく「not public」のログ 1 行で終わる（再試行も Sentry も無い・piefed v0.9.0）。Redis の `OOM`・`MISCONF`・`WRONGTYPE` などは、再送せずにすぐ例外になる（redis v3.0.0）
  - 同じ日の bundler-audit に出た omniauth（2.4.3）と crass（1.0.10）も上げた。faye-websocket は `pooza/faye-websocket-ruby` のフォークをやめて本家の 0.13.1 へ戻した（GHSA-477m-5qf8-pjv6・証明書の確認の前にトークンの入ったヘッダーを送る）。フォークで足していたのは Hash を送れる `send`・証明書まわりのログ・IPv6 アドレスの URL。⚠ 本家の `send` は Hash だと何も送らずに `false` を返す＝`MisskeyListener` は JSON にして渡す。フォークは同日にアーカイブした（ユーザー判断。読み取りはできるので 5.51.0 までの `bundle install` は通る）。dev26・dev27・dev29 でイベントの受信を確かめた
- #4980（X の投稿の投稿者名と本文を、公式の oEmbed から取る API）: pooza/capsicum#1476 からの依頼。`GET /mulukhiya/api/x/post?url=`（認証必須）を足し、使えるかどうかは `features.x_post` で知らせる
  - oEmbed は認証不要・流量の制限なし（docs.x.com の oEmbed API の表。2026-12-26 に確認）。モロヘイヤの User-Agent のままで通り、本番 4 台の回線からも 200 だった
  - ⚠ `/photo/1`・`/i/web/status/` の付いた URL は oEmbed が 404 を返す。ID だけを取り出し、`https://x.com/i/status/<ID>` にそろえて問い合わせる
  - ⚠ キャッシュの寿命（`/service/x/post/cache/ttl`・12 時間）を延ばさない。X の規約は、消された投稿を持ち続けないよう求めている
  - 2026-12-26 に PR #4986 をマージし、dev24〜27（`f9607276e`）で確かめた: `features.x_post`・未ログインの 403・投稿者名と本文・消えた投稿の `null`・X 以外の URL の 422・キャッシュの寿命（43200 秒 / 600 秒）。Issue はリリース後に手で閉じ、capsicum（pooza/capsicum#1476）へもそのとき知らせる
- #4988（Misskey 2026.12.1 でプッシュ購読のキャッシュのキーが変わり、登録後の無効化が空振りする）: capsicum のセッションの起票。新旧両方のキーを消す（PR #4989・2026-12-27 にマージ）。レビューと実走のあとに足した（ユーザー判断）
  - ⚠ **ダイスキーを 2026.12.1 に上げるのは、5.52.0 を本番へ入れたあと。**先に上げると、新しい端末に最大で約 1 時間プッシュが届かない
  - 2026-12-27 に dev27（`e47165fd1`・Misskey は 2026.12.0+0）で、登録・解除とも新旧両方のキーが消えることを確かめた（新キーは試験用に置いた）。Issue はリリース後に手で閉じる
  - ⚠ 残っている食い違い: `/misskey/url` にポート番号があると、キーの接頭辞が Misskey（`host:port`）とモロヘイヤ（ホスト名だけ）でずれて消えない。`/misskey/redis/prefix` を明示すれば合う

### リリース前レビュー（5 観点）の結果（2026-12-26）

5 観点とも Sonnet で並列に回した（対象 `v5.51.0..725177931`）。赤 0・黄 4・緑 8。黄はすべて #4980。黄 4 件と緑 3 件は掃除 PR で直し、残りは記録のみ（ユーザー判断）。

- 直した: X が応答しないと puma のスレッドが埋まる（gomander・vulcan は 5 本、shallu・zugoga は 10 本）→ 同時の取得をプロセスごとに 2 件までに絞り、超えた分は待たせず、覚えずに `{url: null, retryable: true}` を返す。応答の形の変化やこちらの不具合が通知されない → `AlertThrottle` を通して鳴らす。403 を記録しない → 404 だけを黙らせる。`blockquote` が無い応答を空の本文として覚える → 失敗にする。ほかに Redis の接続プールの使い回し・テストの隙間・`docs/api.md` を分けたときの参照先の直し漏れ
- 掃除 PR は #4987（`3ff68069d`）。2026-12-26 に dev24〜27 で確かめた: 未取得の投稿 6 件を同時に要求すると X へ行くのは 2 件までで、残りは待たずに `retryable` を返して何も覚えず、1 秒後に呼び直すと全件の結果が確定する
- 記録のみ: `/x/post` のリクエストログに、表示した投稿の URL が残る（URL を受け取るほかの口と同じ扱い）
- 記録のみ: `/piefed/communities` の障害が 502 になったので、外部の PieFed が落ちている間は 300 秒に 1 回まで管理者へ通知が出る
- 記録のみ: Redis の停止中は `/x/post` の結果を覚えられず、表示のたびに X へ取りに行く（同時の取得の上限は効く）
- 記録のみ: 本家の faye-websocket は IPv6 アドレスを直に書いた URL の角括弧を外さないので、listener が接続できない可能性がある（実際には試していない。listener は #4985 で廃止する）
- 記録のみ: 末尾の全角「＃」の行がタグになる変化は、Misskey だけでなく Mastodon の付け直しにも及ぶ（上の #4976 の記述を直した）

### harness の実走（2026-12-26）

`develop` の `63de133c0` で 3 系統とも 0 failures / 0 errors（2096 tests）。1 系統ずつ `env -i` で回し、`TestHarness: controller=` が狙った系と一致することを確かめた。

- Mastodon v5.0.4: 4502 assertions・189 omissions
- Misskey 2026.12.0: 4543 assertions・173 omissions
- Akkoma v3.20.3（dev29）: 4980 assertions・180 omissions

2026-12-27 に #4988 の修正を足したので、`develop` の `e47165fd1` で回し直した。3 系統とも 0 failures / 0 errors（2097 tests）。リポジトリの複製とモロヘイヤ用の Redis を系ごとに分けて、同時に回した。

- Mastodon v5.0.4: 4504 assertions・189 omissions
- Misskey 2026.12.1: 4559 assertions・173 omissions
- Akkoma v3.20.3（dev29）: 4670 assertions・180 omissions

## リリース済み: 5.51.0（2026-12-12）

本番 4 台へデプロイ済み（02:52〜02:57・shallu → zugoga → gomander → vulcan・`main` の `3421ef83`・Ruby 4.0.10 据え置き）。[リリースノート](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.51.0)（PR #4967）。全台 version 5.51.0・health 200・`config: OK`・FreeBSD 3 台は monit 復帰・vulcan は 3 ユニットとも `NRestarts=0`。vulcan は上げる前に `hkeys schedules`（db 2）で実況中の人がいないことを確かめた。

**5.51.0**（[マイルストーン](https://github.com/pooza/mulukhiya-toot-proxy/milestones)・2026-11-29 に新設）: #4953（タグ辞書のシートを扱いやすいものへ置き換え、`dic.json` を止めるまで追う）。新しいシートはユーザーが作った（2026-11-29・語は今と一致）。GAS の書き換えは pooza/cure-api#425を同日 06:06 に反映済み（@5。戻すなら @4）。2026-12-12 に完了して閉じた:
  - きゅあすきーが 12-05 に `tags.json` へ切り替わったのをアクセスログで確かめた（`dic.json` の取得は 1 日 144 → 0）。
  - `dic.json` を止めた。nginx は 410（pooza/mastodon `4e70d9da74`・chubo2 のセッション）、GAS は @6 で `dic` と `doGet` の既定を外した（pooza/cure-api#450・makoto2 のセッション・URL は同じ）。`tags` 2,411 語・`pron` 2,412 件で変わらず。
  - 古いシートは中身だけ消し、名前を「dic の GAS（中身なし）」にした（ユーザー）。⚠ **`tags` / `pron` の GAS はこのシートに付いているので、ファイルは消さない**。台帳の「真琴単語」の行は廃止の形にした。
  - 新しい辞書を cure-api に載せる件（pooza/cure-api#441）はユーザー判断で切り離した＝こちらでは追わない。sync スキルの §6-5 と `dic_successor_watch.rb` は消した。

- #4851（Mastodon 5.0 でモロヘイヤとの連携面を確認する）: 2026-12-05 に閉じた「Mastodon 5.0 対応」マイルストーンから移した。同日に Wiki の DM の案内と古い公開範囲の名前を直して閉じた（wiki `a2cd2f7`・コマンドトゥート・MentionVisibilityHandler・webhook・ハッシュタグの概要・メディアカタログ）。ナビの「API」の 404 は pooza/mastodon#1028（フォーク側）。#4893 は同日に on-hold にした（公開範囲の ja の訳待ち）

- PR #4965（2026-12-05 マージ・#4893 の一部・#4893 は open のまま）: Mastodon 5.0 の用語に合わせた文言。PieFed の手順の「ブックマーク」を SNS ごとの呼び名に（`status.bookmark_label`・Mastodon は「保存」）、ハンドラーの説明から古い公開範囲の名前（未収載・ダイレクト）を外した、フィードの画面を「RSSフィード」に。`config/application.yaml` の版は 5.51.0 へ上げた

- 5.50.2（#4968）を develop へ戻した（PR #4970・2026-12-09）
- #4971（2026-12-09・develop `1ec85cc5`）: 「削除してタグつけ」で画像が外れるのを待つ間の 404 を、エラー行として出さない（ginseng-core の `quiet_statuses: [404]`）。dev26 で、404 は通常の記録 1 行だけになり `Bad response 404` の行が消えたことを確かめた
- PR #4973（2026-12-12 マージ）: ginseng-core を v7.2.1 へ（pooza/ginseng-core#779・`Ginseng::URI.scan` が読めない候補を飛ばし、全体を例外にしない）。ローカルの `rake test` は 2021 tests / 0 failures / 0 errors。⚠ Misskey の `NoteParser#uris` は `URI.scan` を通らないので届かない（pooza/ginseng-fediverse#346）

### リリース前レビュー（5 観点）の結果（2026-12-12）

`v5.50.2..develop` を対象に、5 観点を Sonnet で並列に回した。**赤 0**・黄 1・緑 4。行き先はユーザーが決めた。

- 掃除 PR で直した:
  - 黄：「削除してタグつけ」で添付が 5 秒で外れなかったとき、何も記録されない。#4971 で待つ間の 404 を止めたので、痕跡がなくなっていた → `warn` を 1 行残す。
  - 緑：上のテストが無い → 追加した。
  - 緑：README の「ブックマーク」の表記 → SNS ごとの呼び名を添えた。
- 記録のみ:
  - 緑：`/mulukhiya/api/about` の `config.status` に `bookmark_label` が無い。今は設定画面しか使わない。使う側が出てきたら足す。
  - 緑：Mastodon 4.x のサーバーでも、設定画面の PieFed の説明が「保存」と出る（4.x の画面は「ブックマーク」）。機能への影響は無い。

### リリース準備の結果（2026-12-12）

- **セキュリティ**: Dependabot の open は 0 件、bundler-audit も問題なし。Dependabot の #4972（test-unit 3.8.0・webmock）をマージし、`bundle update` を develop へ直接入れた（`553a3e2a`・puma 8.2.0・redis-client 0.32.0・faraday 2.16.0・jwt 3.4.0・sanitize 7.0.4・sequel 5.111.1・pg 1.7.1 ほか、テスト専用の webmock 5.1.0・diff-lcs 2.1.0）。ginseng-\* と `BUNDLED WITH` は動かしていない
- **harness 3 系統**（develop `553a3e2a`・各系とも別の環境で回し、相手の変数は 0 本）:
  - Mastodon v5.0.1: `controller=mastodon url=http://localhost:3000` 2068 tests / **0 failures / 0 errors** / 189 omissions
  - Misskey 2026.11.1: `controller=misskey url=http://localhost:3001` 2068 tests / **0 failures / 0 errors** / 173 omissions
  - Pleroma（dev29・Akkoma 3.20.1）: `controller=pleroma url=https://st.akkoma.b-shock.org` 2068 tests / **0 failures / 0 errors** / 180 omissions
- **ステージング 5 台**（dev24〜27・dev29、`553a3e2a`）: `config: OK`・外から health 200・version 5.51.0。dev27 は再起動直後に 502 → 20 秒後に 200（puma の起動待ち）。画面の文言（設定画面の PieFed の説明・RSSフィード）はユーザーが目視で確かめた

## リリース済み: 5.50.2（2026-12-09・ホットフィックス）

本番 4 台へデプロイ済み（23:10 頃・shallu → zugoga → gomander → vulcan・`main` の `c6c74838`・Ruby 4.0.10 据え置き）。[リリースノート](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.50.2)（PR #4969・develop へ戻す PR #4970）。全台 version 5.50.2・health 200・`config: OK`・FreeBSD 3 台は monit 復帰・vulcan は 3 ユニットとも `NRestarts=0`。

- #4968: Mastodon で画像付きの投稿に「削除してタグつけ」を行うと、投稿し直しが 422 になり投稿が消えたままになる。デルムリン丼の利用者の報告（https://misskey.delmulin.com/notes/aujg1rb6ah ）
- ⚠ Mastodon は削除の API を返したあと、画像を投稿から外す処理を `RemovalWorker` で後から行う（0.07〜0.25 秒）。`MastodonService#repost` は削除の 17ms 後に投稿し直していた。4.7.7 → 5.0.0 でこの経路は変わっておらず、5.0 の仕様変更ではない（12-01 より前のログは残っていないので、いつから起きていたかは不明）
- `GET /api/v1/media/:id`（外れるまでは 404）で最長 5 秒待ってから投稿し直す。ナウプレの整理も同じ経路で直る
- ステージング dev26 で修正前 422・修正後 200（画像も残る）を確かめた。消えた投稿の本文はログに残らないので戻せない
- 編集の API（`PUT /api/v1/statuses/:id`）へ切り替える案は、挙動が変わるので見送った（起票はしていない）

## リリース済み: 5.50.1（2026-12-04・ホットフィックス）

本番 4 台へデプロイ済み（08:43〜08:46・shallu → zugoga → gomander → vulcan・`main` の `b32ffa9e`・Ruby 4.0.10 据え置き）。[リリースノート](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.50.1)（PR #4963・develop へ戻す PR #4964）。全台 version 5.50.1・health 200・`config: OK`・FreeBSD 3 台は monit 復帰・vulcan は 3 ユニットとも `NRestarts=0`。

- #4962: 猫耳の判定（`POST /account/is_cat`）が自サーバの利用者のアクターを署名なしで取りに行き、Mastodon 5.0 にした shallu で 12-03 から全件 401 になっていた（11-25〜12-02 はすべて 200・件数は 1 日 30〜70 件のまま）。chubo2 のセッションがログの 401 の増加として見つけた
- ⚠ Mastodon 5.0 は `AUTHORIZED_FETCH` も `Setting.authorized_fetch` も無いと `actors` になり、アクターの取得に署名が要る。zugoga・gomander も 5.0 に上げれば同じになる。他のサーバーの 5.0 が返す 401 は「猫ではない」で正しいので手を入れない
- 自サーバの acct は DB から読む（Misskey は `user."isCat"`、列の無い系統は false）。ステージング dev25・dev27 の実 DB で読めることを確かめた（デプロイはせず、新しいファイルを読み込ませて確認）
- 次のマイルストーン（5.51.0）が大きめなので、ユーザーの判断でホットフィックスにした
- vulcan は上げる前に `schedules` に個人の `decoration_initialize_<名前>` が無いことを確かめた

## リリース済み: 5.50.0（2026-12-03）

本番 4 台へデプロイ済み（17:59〜18:08・shallu → zugoga → gomander → vulcan・`main` の `ddbfaa06`・Ruby 4.0.10 据え置き）。[リリースノート](https://github.com/pooza/mulukhiya-toot-proxy/releases/tag/v5.50.0)（PR #4961）。全台 version 5.50.0・health 200・`config: OK`・FreeBSD 3 台は monit 復帰・vulcan は 3 ユニットとも `NRestarts=0`。

- vulcan は上げる前に `schedules` に個人の `decoration_initialize_<名前>` が無い＝実況中の人がいないことを確かめた
- デプロイ直後の error は、zugoga の再起動の瞬間に shallu が番組表を引いた 502 と、リモートのアカウントの取得の 401（デプロイ前からある平常）だけ
- ⚠ shallu は monit を戻した直後に `mulukhiya` が `Connection failed` と出た。次の巡回で OK に戻った（前回の判定が残っていただけ）
- Issue（#4945・#4946・#4952・#4957）は develop 宛ての PR だったので自動では閉じず、リリース後に手で閉じた

[マイルストーン 5.50.0](https://github.com/pooza/mulukhiya-toot-proxy/milestone/654)。`config/application.yaml` は 5.50.0 へバンプ済み（2026-11-28）。

- #4850（Mastodon 5.0 の harness 検証。**2026-12-03 に v5.0.0 stable で実走して緑・`verified` を v5.0.0 へ昇格＝完了**）
- #4945（Akkoma: 投稿済みの添付の ALT 編集・media_update）
- #4946（Akkoma: 投稿へのタグの追加とナウプレの整理・repost）
- #4952（仕組みの前提になっているハンドラーを、利用者の設定で止められないようにする。2026-11-28 にユーザーと仕分けを合意＝ Issue 本文の A / B / C。C の 4 つは着手のときに決める）

- #4957（ナウプレの整理で末尾のタグが消える・空行が増える）

### リリース前レビュー（5 観点）の結果（2026-12-03）

`v5.49.0..develop` を対象に回した。**赤 0**。黄・緑の 14 件はユーザー判断ですべて直した（PR #4960）。
Akkoma の ALT 編集（添付の id を書き換える前に全部確かめる・形の違う要求は 422・他人の投稿は 403）、`/source` が読めないときは 502、投稿し直すときに書式を引き継ぐ、docs の 6 件。

- ⚠ **リリースノートに書く（R1）**: #4952 で切り替えられなくなったハンドラーは、利用者が止めていても黙って動き出す。本番で止めていた利用者は 0 人

### リリース準備の結果（2026-12-03）

- **セキュリティ**: Dependabot の open は 0 件、bundler-audit も問題なし。`bundle update` を develop へ直接入れた（`a9e3bfe9`・puma 8.1.4・sidekiq 8.1.8・sequel 5.111.0・sanitize 7.0.3・jwt 3.3.2 ほか）。`BUNDLED WITH` は 4.0.20 のまま
- **harness 3 系統**（develop `a9e3bfe9`・各系とも別シェルで相手以外の変数 0 本）:
  - Mastodon v5.0.0: `controller=mastodon url=http://localhost:3000` 2057 tests / **0 failures / 0 errors** / 189 omissions
  - Misskey 2026.11.1: `controller=misskey url=http://localhost:3001` 2057 tests / **0 failures / 0 errors** / 173 omissions
  - Pleroma（dev29・Akkoma 3.20.1）: `controller=pleroma url=https://st.akkoma.b-shock.org` 2057 tests / **0 failures / 0 errors** / 180 omissions
- **ステージング 5 台**（dev24〜27・dev29、`a9e3bfe9`）: `config: OK`・外から health 200・version 5.50.0。about の `repost` は Akkoma でも true。dev29 の `media_update` は false のまま（nginx の pooza/chubo2#324 待ち）。画面のファイル（`views/`・`public/`）は 5.49.0 から変わっていない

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


## セッション同期の記録

直近の5回分だけを置く。それより古いものは [archive/sync-history.md](archive/sync-history.md)（移し方は `sync` スキルの冒頭）。

### 2026-12-26 セッション同期の記録

**本番には触っていない**（ログ・版・設定の読み取りだけ）。harness の upstream（12-24）は期限前。

- **ブランチ**: `develop` は `origin/develop` と同一（`d574eae46`・CI 緑）。open PR は #4975（ドラフト）だけ。Dependabot アラート **0 件**
- **Codex**: 直近マージ（#4973〜#4983）と open PR に未対応の指摘なし
- **Issue**: open 12。マイルストーンの割り当ては記録どおり（5.52.0: #4976・#4980 / 5.53.0: #4981・#4982・#4985 / 5.54.0: #4984）
- **Ruby 4.1.0 の正式版が出た**（12-26 早朝）。#4984 の着手の条件はどれもまだ: FreeBSD の pkg の ruby-build（20261209）は 4.1.0 を知らない（pooza/chubo2#338。ruby-build の本家には定義がある）・pooza/ginseng-style#165 は open・nokogiri 1.19.8 / pg 1.7.1 / ffi 1.17.4 / prism 2.3.0 の Linux 向けビルド済み版は `< 4.1.dev` のまま・#4985 は未着手
- **ginseng-\* のピン**: ずれなし
- **Annict の API**: 基準（11-05）と同じ。公式アカウントは 12-22 が最新（既読）
- **辞書台帳**: **🔴 の新規なし**（直書き 1・台帳に無い 2 は既知）
- **chubo2 の Issue 棚卸し（30 日ごと）**: open 20 件を見直した（`ca9d490`）。**close 候補は pooza/chubo2#316**（Ruby の脆弱性。Ubuntu の `ruby3.3` 3.3.8-2ubuntu3.2 と flauros の `ruby3.2` に、changelog で 7 件すべての修正を確認。実機にも入っている）。**きっかけが来ていたのは 2 件**: pooza/chubo2#29（PostgreSQL 19.0 が FreeBSD の pkg に来た）・pooza/chubo2#315（7 台とも nginx の修正版が入り、HTTP/2 も戻っている）。判断はユーザーに残した。pooza/chubo2#321 の計測は inori にあり、miki からは読めず未確認
- **本番 4 台**: 5.51.0・health はどれも 200。FreeBSD 3 台は 15.1-p8 のまま（15.2 への更新は 12-27 11:00〜の予定・pooza/chubo2#328）
- **Sentry**: unresolved **20 件**・**コメント 0 は 0 件**（2026-12-26 時点）。最後の発生は 12-22 の 1X
- **harness の upstream**: 新しい stable なし（Misskey は 2026.12.1-rc.1 まで）

### 2026-12-25 セッション同期の記録

**本番には触っていない**（辞書台帳とログの読み取り、公開の health / about を見ただけ）。chubo2 の Issue 棚卸し（11-26）と harness の upstream（12-24）は期限前。

- **ブランチ**: `develop` は `origin/develop` と同一（`d9ebd737f`・CI 緑）。open PR は #4983（dependabot・webmock 5.1.1 → 6.0.0・テスト専用の gem・CI 緑・同日マージ）と #4975（ドラフト）。Dependabot アラート **0 件**
- **Codex**: 直近マージ（#4967〜#4979）と open PR に指摘なし・PR 本体の申し送りもなし
- **Issue**: 同期の時点で open 11。新規は #4984（Ruby 4.1 に対応する・急がない）。同日に 5.54.0 を新設して載せた（ユーザー判断。着手の条件 4 つは Issue にあり、揃わなければ次の版へ送る）。4.1 では eventmachine がビルドできない（pooza/tomato-shrieker#1859 の指摘）ので、**listener を廃止する #4985 を 5.53.0 に起票した**（ユーザー判断。お知らせボットへのメンションへの返事は無くなる）。各サーバーの rbenv に 4.1 を足すのは pooza/chubo2#338 で、`.ruby-version` を上げるのはその後。この時点で dev24 の ruby-build は 4.1.0 を知らない
- **ginseng-\* のピン**: ずれなし
- **Annict の API**: 基準（11-05）と同じ。公式アカウントは 12-22 が最新（既読）
- **辞書台帳**: **🔴 の新規なし**（直書き 1・台帳に無い 2 は既知）。変わったのはアクセス数だけ
- **chubo2**: 1 コミットを取り込んだ（モロヘイヤと無関係）。open 20 件。本番 3 台の FreeBSD 15.2 への更新（12-25 13:00〜の予定・pooza/chubo2#328）は、完了の記録がまだ無い。Akkoma の vhost の依頼（pooza/chubo2#336）は未着手
- **本番 4 台**: 5.51.0・health はどれも 200
- **Sentry**: unresolved **20 件**・**コメント 0 は 0 件**（2026-12-25 時点）。12-24 から新しい発生なし（1X は 461 のまま）
- **harness の upstream**: 新しい stable なし。Misskey は 2026.12.1-rc.1（12-25）まで出ている

### 2026-12-24 セッション同期の記録

**本番には触っていない。**chubo2 の Issue 棚卸し（11-26）はスキップ。

- **ブランチ**: open PR は #4977（#4976・CI 緑・Codex の指摘なし・未マージ）・#4979（dependabot・dry-validation 1.12.0・json 3.3.1・webmock 5.1.1・CI 緑）・#4975（ドラフト）。#4978 は #4979 に置き換わった。Dependabot アラート **0 件**
- **Codex**: 直近マージ（#4969〜#4974）と open PR に残りの指摘なし・PR 本体の申し送りもなし
- **Issue**: open 8。新規は #4980（X の投稿の投稿者名と本文を公式の oEmbed から取る API・pooza/capsicum#1476 からの依頼・マイルストーン未定）。ほかは #4976 と on-hold 6
- **ginseng-\* のピン**（#4976 のブランチとの比較）: 新しく 4 本ずれた。取り込みの判断はユーザーに残した
  - core v7.3.0 → v7.5.1: **security**。`Logger` / `mask` に URI のオブジェクト・URL をキーにした Hash・設定を持つオブジェクトを渡すと、資格情報が平文で出ていた（pooza/ginseng-core#800・#806）。`app` の logger / `e.log` の呼び出しを grep した範囲では、URL は `to_s` 済みか文字列で、該当する渡し方は見当たらない
  - fediverse v10.0.2 → v10.0.5: 無毒化（`escape_sigils`・`sanitize_status`）の漏れと遅さ。抽出は変わらない
  - piefed v0.8.0 → v0.9.0（`fix!`）: 公開だと確認できない投稿（404 を含む）の `clip` が例外でなく `nil`。`PiefedClippingWorker` は `nil` を「not public」のログにして終えるので、書き換えは要らない。投稿の URL のクエリを PieFed に出さない修正も入る
  - redis v2.1.5 → v3.0.0（`fix!`）: 再送を接続系・`LOADING`・`BUSY` に絞る
- **Annict の API**: 基準（11-05）と同じ。公式アカウントは 12-21 のメンテナンス告知（12-23 02:00〜08:00）と 12-22 の 2027 年冬アニメの更新
- **辞書台帳**（pooza/chubo2 `e9337f3`）: **🔴 の新規なし**（直書き 1・台帳に無い 2 は既知）。`series.json` が 67 → 70 語
- **chubo2**: 1 コミットを取り込んだ。open 18 件。pve の外付け SSD が 12-20 に止まってステージングも固まったが、同日に復旧（pooza/chubo2#333・原因は未確定）。**本番 3 台（shallu → zugoga → gomander）の FreeBSD 15.2 への更新が 12-25 13:00〜**（pooza/chubo2#328）
- **Sentry**: unresolved **21 件**・**コメント 0 は 0 件**（2026-12-24 時点）。1X が 456 → 461（gomander のカスタムフィード・取得先の 504 と接続の失敗。相手側の間欠）。判断をコメントした
- **harness の upstream**: 新しい stable なし（Mastodon v5.0.4・Misskey 2026.12.0・Akkoma v3.20.3 で verified と同じ）。Misskey は 2026.12.1 の beta.3（12-21）まで出ている

### 2026-12-18 セッション同期の記録

**本番には触っていない。**

- **ブランチ**: `develop` は `origin/develop`（`a839eebf`・12-15 の Mastodon v5.0.2 の検証）まで早送り。open PR は #4977（#4976・CI 緑・Codex の指摘なし）・#4978（dependabot・dry-validation 1.12.0）・#4975（ドラフト）。Dependabot アラート **0 件**
- **Codex**: 直近マージ（#4969〜#4974）と open PR に残りの指摘なし・PR 本体の申し送りもなし
- **Issue**: open 7（#4976 のほかは on-hold）。変動なし
- **ginseng-\* のピン**: #4976 のブランチでずれなし
- **Annict の API**: 基準（11-05）と同じ。公式アカウントも 12-05 が最新（既読）
- **辞書台帳**（pooza/chubo2 `62b56a8`）: **🔴 の新規なし**。件数の変動だけ
- **chubo2**: 未取り込みなし。open 14 件（新規は pooza/chubo2#332・モロヘイヤと無関係）
- **Sentry**: unresolved **22 件**・**コメント 0 は 0 件**（2026-12-18 時点）。1X が 455 → 456（12-15 のきゅあすきー・既知の null byte）。判断をコメントした
- **harness の upstream**: ✅ **Mastodon v5.0.3（12-17）を実走して緑・`verified` を昇格した**（ユーザー依頼）。develop `a839eebf` で 2068 tests / 0 failures / 0 errors / 189 omissions。Misskey は 2026.12.1 の alpha まで・Akkoma は v3.20.3 のままで verified と同じ

### 2026-12-14 セッション同期の記録

**本番には触っていない。**chubo2 の Issue 棚卸し（11-26）はスキップ。

- **ブランチ**: `develop` は `origin/develop` と同一（`3f315b0c`）。open PR は次の版用の #4975（ドラフト・マイルストーンなし）。Dependabot アラート **0 件**
- **Codex**: 直近マージ（#4967〜#4974）に行コメントなし・PR 本体の申し送りもなし
- **Issue**: open 6（すべて on-hold）。変動なし
- **ginseng-\* のピン**: 新しく 4 本ずれた。core v7.2.1 → v7.3.0（`CommandLine#exec` の出力上限 `max_bytes:`・cacert.pem）、piefed v0.7.0 → v0.8.0（`fix!`: login の失敗を種類で分ける・clip のタイトルと userinfo）、web v4.0.0 → v5.0.0（`refactor!`: `PublicHost` を ginseng-core の別名に）、style → v1.1.16（rubocop 1.93）。fediverse は v10.0.2 に `NoteParser#uris` の修正（pooza/ginseng-fediverse#346）が入ったが、こちらは v9.0.0 のまま（③見送り）。取り込みの判断はユーザーに残した
- **Annict の API**: 基準（11-05）と同じ。公式アカウントも 12-05 のメンテナンス告知が最新（既読）
- **辞書台帳**（pooza/chubo2 `1083173`）: **🔴 の新規なし**（直書き 1・台帳に無い 2 は既知）。gomander の `v2/fairy.json` は 🟡 → 🟢
- **chubo2**: 未取り込み 3 コミット（dev29 の Akkoma v3.20.3・kues の再起動タイマー・dns-drift）。open 13 件
- **Sentry**: unresolved **22 件**・**コメント 0 は 0 件**（2026-12-14 時点）。12-12 から新しい発生なし
- **harness の upstream**: ✅ **Misskey 2026.12.0 と Akkoma v3.20.3 を実走して緑・`verified` を昇格した**（ユーザー依頼）。develop `3f315b0c`。Misskey 2068 tests / 0 failures / 0 errors / 173 omissions、Pleroma（dev29）2068 tests / 0 failures / 0 errors / 180 omissions。chubo2 の harness は `2fcba45`。Akkoma は「新版は報告だけ・検証は急かさない」のまま（ユーザー確認）

## 投稿レイテンシ調査の記録（#4464・2026-08-02 完了）

全文は [archive/posting-latency-2026.md](archive/posting-latency-2026.md)。**否定された仮説も残してあるので、投稿の遅さを調べる前に読む。**

- 投稿に数秒かかっていた主因は、`localhost` への TCP 接続1回ごとの305ms（Happy Eyeballs v2と、`/etc/hosts` に `::1` が無いことの組み合わせ）。外部HTTPの直列実行ではない（待ちは全体の0.1%）
- ⚠ 移行後の改善を、RAMを増やしたおかげと読まない

## ロードマップ仮置き

Issue #4233 の APIController 段階的リファクタは「1〜2 マイルストーンに 1 件」の方針でサブ Issue 化済み。残ペースで進める想定:

- 5.22.0: #4283 GET /media（最小 24 行）— **完了**
- 5.24.0: #4284 POST /status/tags（中規模 26 行）— **完了**
- 5.25.0: #4285 PUT /scheduled_status/:id/tags（最大 64 行、ロールバック含む、size:L）— **完了**

なお #4233 のサブ Issue（#4283/#4284/#4285）は全て着地。残る長大エンドポイントがあれば #4233 から随時サブ化する。

番組表リニューアル（#4234）はフェーズ4 #4227 を 5.22.0 で達成し全フェーズ完了。capsicum 側は pooza/capsicum#298（v1.26）で対応中。

### on-hold

- #3157 Annict `https://annict.com/@account/records/:id` 形式（Annict API 側に同等機能なし。2026-05-24 再確認でも Record 型に databaseId 相当なし。次回チェック目安 2026-08）
- #3877 Mastodon形式「タグづけ」復活
- #4195/#4196/#4197 ユーザー向けハンドラートグル（API+UI）
- #4229 ostruct gem: gli 2.22+ で runtime 依存解消後に Gemfile から削除（rails-erb-lint の更新待ち）
- #4873 タグ付け: 人名とふつうの言葉が同じ形の語に手がかりを求める（#4854 から切り出し。2026-10-28 の調査で誤爆がほぼ無かったため。再開は誤爆の報告か辞書の語が大きく増えたとき）
- #4734 HEIF の取り込みを戻す（解除条件は `libheif >= 1.23.4` が pkg / ports に来ること。2026-10-10 に題を書き換えて受け皿にした。周知はしない）
- #4298 Misskey ドライブの一覧でファイル不可視（Misskey 本体／Object Storage 側の問題、状況変化があれば再開）
- #4301 capsicum #344 向け Misskey avatarDecorations API（capsicum 側の進捗待ち）

### メタ Issue（生きている）

- #4233 APIController: 残る長大エンドポイントの段階的リファクタ（サブ #4283/#4284/#4285、上記ロードマップで進行中）
- #4323 perf: media_attachments 関連 index 見直し（サブ #4393 sub-second 化 query 再構成 / #4351 zugoga 再有効化 / #4352 shallu/lbock 横展開 / #4353 本家 migration / #4375 Misskey track）。**zugoga 本番 EXPLAIN で partial index 単独では sub-second に届かないと判明し、#4393（query 再構成/非正規化、size:L）を #4351 の前提に格上げ**。実行 runbook は docs/media_catalog.md「性能トラックの記録」（決定ゲート Gate 0〜2 + rollback）。Mastodon は statuses partial index、Misskey は別ルート（drive_file、daisskey で実証済み）

### マイルストーン未設定

⚠ **2026-10-03 に、on-hold 以外の open Issue はすべてマイルストーンへ割り当てた**（5.40.0〜5.43.0・[sync-history.md](archive/sync-history.md) の「2026-10-03 セッション同期の記録」参照）。
**未設定のまま残るのは on-hold 群の 8 件だけ。**以下は 2026-08-03 時点の記録。

2026-08-03 の 5.31.0 スコープ確定時点で、以下は意図的にマイルストーン未設定のまま置いている。
着手条件が揃うか、次のスコープ確定で拾う。

- **media_catalog track** — #4323（メタ）とサブ #4351 / #4352 / #4353 / #4375 / #4393。#4393（sub-second 化の query 再構成）が #4351 の前提。優先度ダウン中
- **辞書スキャンの最適化** — #4463（メモ化・辞書キャッシュ・regex 事前コンパイル）/ #4465（`TaggingDictionary#matches` の索引化）。5.30.0 で「次に削るなら辞書スキャンの CPU」と結論したが、**推測で着手しない**（計装で裏を取ってから）
- **stlf_probe まわり** — #4471 / #4476。インフラ寄りで chubo2 側の判定と対
- **#4478** FreeBSD の rc スクリプトが SSH 越しの restart で戻ってこない
- **Pleroma 系（Akkoma）対応の復活** — #4566（+ 検証環境 pooza/chubo2#164）。下記の専用節を参照
- **on-hold 群** — #3157 / #3877 / #4195 / #4196 / #4197 / #4229 / #4298 / #4301

### Pleroma 系（Akkoma）対応の復活トラック（2026-08-10 起票）

⚠ **2026-10-18 から設計と進み具合は [pleroma.md](pleroma.md) が正本。**総まとめは #4846（on-hold）、段階ごとのサブ Issue を 1 マイルストーンに 1 つずつ載せる（ユーザー判断）。以下は経緯。

5.0 で「削除ではなく未対応」として保留した Pleroma 系を、**Akkoma を対象に**戻す趣味枠。正本は #4566。
**動機は実用ではなく「少しずつ元の形に戻す」こと**なので、リリース作業・番組表・実況まわりより常に後回しでよい。

- ⚠ **対象は Akkoma で確定。Pleroma ではない。**2026-08-10 実測で Akkoma は v3.20.0（08-08）と 2〜3 か月ごと、Pleroma 本体は 2.10.2（2026-05-03）止まり。API・DB スキーマとも互換なので**実装は Pleroma 互換 1 系統・検証は Akkoma**
- ⚠ **めいすきーは見送り（再提案しない）。**10.102.x は Misskey v10 ベース＝**MongoDB** で、復活は `ginseng-mongo` と Mongo スタックを Gemfile へ戻すことを意味する
- **足りないのは DB 直読み層だけ。**v5-plan は Akkoma を「Mastodon 系（`MastodonController` 担当）」に分類しており API はほぼ互換。一方 DB は `users` / `objects` / `activities` / `oauth_tokens` で Mastodon の `accounts` / `statuses` とは別物
- 抽象化の縫い目は生きている（`controller_name.camelize` → constantize、`sns_type` 分岐は app 全体で 20 箇所）。除去コミット #4031 / #4033 / #4034 から `git show 46c4f4e2^:<path>` で復元できる
- ⚠ **`Ginseng::Fediverse::PleromaService` は gem 側に残っているが最終更新 2024-09-16。**この 2 年ぶんの `MastodonService` の変化に追随できているかは未検証
- ✅ **検証環境は 2026-10-10 に建った＝着手のブロッカーは解消**（2026-10-11 ユーザー確認）。dev29 `https://st.akkoma.b-shock.org`
  （Akkoma 3.20.1・OTP リリース・Ubuntu 26.04 の LXC・2 vCPU / 2GB・新規登録は閉じてある・管理者 `pooza`）。構成と踏んだ点は chubo2
  `docs/infra-servers.md`「dev29（Akkoma ステージング）」、経緯は `docs/infra-history.md` の 2026-10-10 の節。
  ⚠ **マイルストーンは 5.43.0 のまま動かさない**（ユーザー「変えなくていい」）。作業を始められる状態になった、というだけで、急ぐ理由は増えていない。
  **最初の一歩は dev29 へのモロヘイヤの設置**（pooza/chubo2#164 の残り）
- ~~**CT が先。**~~ 検証環境が無いまま足すと、3 系統目が「走っていないのに緑」になり #4503 で潰した状態が復活する（→ 上のとおり解消）

ここに無い版（5.47.x 以前）のリリースノートは [release-history.md](archive/release-history.md) を参照。

## セッション開始時の同期手順

⚠ **手順は `sync` スキル（[.claude/skills/sync/SKILL.md](../.claude/skills/sync/SKILL.md)）へ移した**（#4731・2026-09-29）。
「進捗を同期してください」で起動する。ginseng-\* のピンのずれと Sentry のコメント 0 件の確認は、スキルに同梱したスクリプトで回す。
⚠ 履歴の中の「同期手順 §6-1」などの節番号は、スキルの番号のまま通る。

## 情報の記載先ルール

- **課題・タスク** → GitHub Issue で管理（インフラ面の課題は `pooza/chubo2` の Issue として起票）
- **プロジェクト共有すべき知見** → `docs/CLAUDE.md` など git 管理下のファイルに記載
- **インフラ情報** → `pooza/chubo2` リポジトリの `docs/infra-note.md` に記載
- **進捗の同期** → `MEMORY.md` だけでなく `docs/CLAUDE.md` も更新すること。特にリリース済みバージョンの反映（「開発中」→「リリース済み」への変更、次バージョンのセクション追加）を忘れないこと。インフラノート（`pooza/chubo2` の `docs/infra-note.md`）やそのリポジトリの Issue も進捗確認の対象に含めること

## 重要なドキュメント

- [Wiki](https://github.com/pooza/mulukhiya-toot-proxy/wiki) — ユーザー向けドキュメントの正本（5.0対応済み）
- [api.md](api.md) — API リファレンス（capsicum 等クライアント向け）
- [api-program.md](api-program.md) — 同上のうち、NowPlaying・Webhook・番組情報・Annict（2026-12-24 に分けた）
- [release-notes-template.md](release-notes-template.md) — `gh release create` 用のリリースノート定型フォーマット
- [tomato-shrieker-integration.md](tomato-shrieker-integration.md) — tomato-shrieker との連携仕様
- [ginseng-config-internals.md](ginseng-config-internals.md) — Ginseng::Config 内部構造
- [test-harness.md](test-harness.md) — #4379 chubo2 fedi-test-harness を使った実サーバーテストの手順
- [capsicum-requirements.md](capsicum-requirements.md) — capsicum プロジェクトからの依頼事項
- [pleroma.md](pleroma.md) — Pleroma 系（Akkoma）対応の設計と進み具合（**進捗はこの表で管理**・2026-10-18）

### 手順（Claude Code のスキル・`.claude/skills/`）

名前のついた手順書は #4731 でスキルへ移した。**正本はスキル**で、docs の同名の節はポインタ。

- [sync](../.claude/skills/sync/SKILL.md) — セッション開始時の同期（「進捗を同期してください」で起動）。スクリプト 2 本を同梱
- [release](../.claude/skills/release/SKILL.md) — 通常リリース・ホットフィックス（`/release` でのみ起動）
- [release-review](../.claude/skills/release-review/SKILL.md) — リリース前の 5 観点並列レビュー（`/release-review` でのみ起動）
- [harness-gate](../.claude/skills/harness-gate/SKILL.md) — harness 実走（リリースゲート）と upstream 版の検証
- ⚠ **`media-catalog-index-plan.md` は 2026-09-08 に [media_catalog.md](media_catalog.md) の「性能トラックの記録」へ統合した**（正本を 1 本にするため）。内容は削らず全量を移してある

### アーカイブ (docs/archive/)

完了済み・解決済みのドキュメント。経緯の参照用に保持。

- [release-history.md](archive/release-history.md) — 過去のリリースの記録
- [sync-history.md](archive/sync-history.md) — 過去のセッション同期の記録（2026-09-16 以降）
- [posting-latency-2026.md](archive/posting-latency-2026.md) — 投稿レイテンシ調査の記録（#4464・完了）
- [v5-plan.md](archive/v5-plan.md) — 5.0計画の記録（全完了）
- [custom-api-redesign.md](archive/custom-api-redesign.md) — カスタムAPI設計見直し（cure-api として分離完了）
- [upgrade-guide-5.0.md](archive/upgrade-guide-5.0.md) — Wiki へのリダイレクト
- [upgrade-guide-5.3.md](archive/upgrade-guide-5.3.md) — Wiki へのリダイレクト
- [postmortem-2025-10-rack32.md](archive/postmortem-2025-10-rack32.md) — rack 3.2トークン汚染インシデント
- [postmortem-2026-03-nodeinfo.md](archive/postmortem-2026-03-nodeinfo.md) — nodeinfo循環呼び出しインシデント

## CI

GitHub Actions (`.github/workflows/test.yml`):

- Redis 7 サービスコンテナ（PostgreSQLは不使用: CIではDB依存テストを行わない方針）
- matrix strategy: `controller: [mastodon, misskey]` の2並列
- `bundle exec rake lint` (rubocop, slim_lint, erb_lint等)
- `bundle exec rake test` (test-unit、DB依存テストは自動スキップ)
- 個別テスト実行: `bin/test.rb ケース名`
- 依存: ffmpeg, libidn11-dev, libvips-dev

⚠⚠ **`Gemfile.lock` は CI の lint を縛らない。**bundle install ステップが
`bundle exec rake bundle:update` を回すので、**毎回その時点の最新へ解決し直す**。
🔴 **rubocop の新版が新しい cop を持ってくると、こちらが 1 行も変えていない日に CI が赤くなる**
（2026-08-25 前後に 1.90.0 が `Style/DirectiveScope` を追加し、develop が 4 日間赤のまま滞留した）。

⚠ **docs だけのコミットでも push 後に run を見ること。**コードを触っていない日は
「自分の変更のせい」の疑いが立たないので、**赤が誰にも見られずに積み上がる。**

### CI の緑が意味しないこと（#4503）

CI には SNS の実サーバーも Mastodon の Postgres も無い。`Ginseng::TestCase#run_test` は
`disable?` のケースを **omission** として報告する（pooza/ginseng-core#488）ので実行されていない
ことは出力に現れるが、**test-unit はそれでも `100% passed` と表示する**。実測で
**929 tests 中 313 件が omission**（= 一度も実行されていない。2026-08-09 の CI 実測は
mastodon 313 件 / misskey 302 件）。

- **CI の緑をリリース判断の根拠にしない。**実サーバーを要する範囲（`user_config` /
  `compose_template` / handler 系など）は、chubo2 fedi-test-harness の実走でしか検証できない。
  リリース手順に必須ゲートとして組み込んである
- CI は毎回ジョブサマリに集計行と omission 件数を出す。**omission が
  `.github/workflows/test.yml` の `omission_baseline` を超えると CI が落ちる**。
  実行されないテストが黙って増えるのを止めるためのラチェットなので、意図して増やしたときは
  baseline を実測に合わせて更新する

## ディレクトリ構成（主要）

```text
app/lib/mulukhiya/
  controller/     # SNS別コントローラ (Mastodon, Misskey, +α)
  service/        # SNS別サービスクライアント
  model/          # SNS別モデル (mastodon/, misskey/)
  handler/        # 投稿処理ハンドラー (42)
  listener/       # WebSocketリスナー
  storage/        # Redis/DB永続化
  uri/            # URI解析
  contract/       # バリデーション (dry-validation)
  renderer/       # Slim/CSS/RSS レンダラー
config/
  application.yaml  # メイン設定 (~1000行)
  schema/           # JSONスキーマ (handler/, base.yaml)
  route.yaml        # Rackルーティング
views/              # Slim テンプレート + インラインVue.js
test/
  unit/handler/   # ハンドラーテスト (44)
  unit/worker/    # ワーカーテスト (12)
  unit/service/   # サービステスト (9)
  unit/uri/       # URIテスト (11)
  unit/model/     # モデルテスト (13)
  unit/daemon/    # デーモンテスト (3)
  unit/lib/       # その他ユーティリティテスト (35)
  contract/       # バリデーションテスト (11)
  fixture/        # テストフィクスチャ
```

## リリース運用

### バージョニング方針

- パッチリリース（5.0.x 等）は致命的な不具合時のみ
- 通常の機能追加・改善はマイナーバージョン（5.1.0 等）でまとめてリリース

### 通常リリース手順

⚠ **手順は `release` スキル（[.claude/skills/release/SKILL.md](../.claude/skills/release/SKILL.md)）へ移した**（#4731）。
モデルからは起動しない（`disable-model-invocation`）。`/release` で呼ぶ。
⚠ harness 実走（`harness-gate` スキル）とステージング 4 台の検証は**省略不可**。「リリース後の更新」4 項目も全部踏む。

### リリース前レビュー

⚠ **手順は `release-review` スキル（[.claude/skills/release-review/SKILL.md](../.claude/skills/release-review/SKILL.md)）へ移した**（#4731）。
5 観点の並列レビュー、指摘の行き先（深刻度 × 工数、⚠⚠ 黄・緑を単独で起票しない）、棚を減らす弁はスキルにある。

### ホットフィックス手順

⚠ **手順は `release` スキル（[.claude/skills/release/SKILL.md](../.claude/skills/release/SKILL.md)）へ移した**（#4731）。
⚠⚠ main から切ったら **develop へ戻す**のを飛ばさない（5.37.1 で踏んだ。詳細はスキル）。
バージョンの正本は `config/application.yaml` の `/mulukhiya/version`。

### マイルストーン管理

5観点並列レビュー導入（5.19.0〜）以降、レビュー由来の小粒 Issue（仕様補足・docs 修正・単発バリデーション）が大量に発生するようになり、件数では実態を反映しなくなった。**サイズラベル + 重み予算**で管理する。

#### サイズラベルと重み予算

⚠ **正本は [pooza/ginseng-style](https://github.com/pooza/ginseng-style) の `docs/workflow.md`**（`size:S` = 1 / `size:M` = 3 / `size:L` = 8、1 マイルストーンの目安 20〜25 重み）。

モロヘイヤ固有の補足:

- 目安の 20〜25 は、従来「10 件前後」と接続する感覚値（M を基準に S が混在する想定）
- 上限を超えそうな Issue は次のマイナーバージョンへ送る（緑送り扱い）

#### 主軸宣言（任意）

テーマ性の強いリリース（番組表フェーズ系・大規模リファクタ等）では、`size:L` を 1〜2 件「主軸」として「次期マイルストーン」節の冒頭に置く。テーマ性が薄い回（複数系統の集積）は宣言なしで重み合計だけ守る。

モロヘイヤはバックエンド・プロキシの性質上、複数クライアント（capsicum / 純正 WebUI / 外部連携）の要求が並列で来るため、テーマレス回が多い前提で運用する。

### リリースノート

- 定型フォーマットは [release-notes-template.md](release-notes-template.md) を使う（5.18.0 / 5.19.0 形式）。ホットフィックスでも同フォーマット
- セキュリティアップデート（gem のパッチ更新等）は、実質的に影響がなくてもリリースノートに記載する
- 「アップグレード手順」には[更新手順](https://github.com/pooza/mulukhiya-toot-proxy/wiki/%E6%9B%B4%E6%96%B0%E6%89%8B%E9%A0%86)Wikiへのリンクを毎回含める。加えて4.x系ユーザー向け[アップグレードガイド](https://github.com/pooza/mulukhiya-toot-proxy/wiki/4.x-%E2%86%92-5.0-%E3%82%A2%E3%83%83%E3%83%97%E3%82%B0%E3%83%AC%E3%83%BC%E3%83%89%E3%82%AC%E3%82%A4%E3%83%89)へのリンクも当分含める

### Dependabot運用

⚠⚠ **5.37.0 (#4702 / PR #4716) で develop 側の方針が変わった。**
⚠⚠ **5.39.0（#4702 の決着・2026-09-24）で `ginseng-*` を version update の対象から外した。**

| target-branch | version update | 備考 |
| --- | --- | --- |
| `v4` | ⚠ **無効**（`open-pull-requests-limit: 0`） | 保守はバックポート方針なので据え置き |
| `develop` | ✅ **有効**（上限 1 本） | `others` 1 本に束ねる。⚠ **`ginseng-*` は `ignore` で対象外** |

- ⚠⚠ **`ginseng-*` の版上げは同期手順 §6-1 だけが受け皿。**dependabot の PR は「どの版を・どの回で」を
  持てないので、**判断と一致すれば Issue と二重、一致しなければ閉じる**だけだった
  （PR #4752 は core v1.24.0（宛先は v1.25.0）/ fediverse v3.0.0（v3.1.0 を 5.40.0）/ redis を 1 本に束ねていた）。
  ginseng は自走でタグが頻繁に切られるので、**寝かせている間に作り直しと close が繰り返される**。
  ⚠ **凍結はしない**（#4702 が心配した点）— §6-1 が毎回ずれを拾っている
- ⚠ 止め方は **`ignore`（`update-types` 無し＝全種別）**。`allow` で絞ると security update まで止まる。
  どちらも `test/unit/lib/dependabot_config.rb` が見ている

- ⚠ **`.github/dependabot.yml` は既定ブランチ（`main`）のものが読まれる。**`target-branch` は
  PR の宛先で、設定の読み先ではない。**develop で変えても `main` に入るまで効かない**
- ⚠ **`versioning-strategy: increase-if-necessary`**。ginseng の `tag:` を上げるために入れた設定だが、
  ginseng を外した後も実害が無いので据え置き
- ⚠⚠ **`Gemfile` で `~>` の上限を置いた gem は `ignore` で据え置く**（json / rack / sinatra ほか 7 本）。
  **上限を足した・外したら `ignore` も直す**——ずれは `test/unit/lib/dependabot_config.rb` が捕まえる
- ⚠ `ignore` も `open-pull-requests-limit` も **security update には効かない**（脆弱性の PR は常に出る）
- 上限の内側の版上げ・ginseng 以外の定例更新は、従来どおり手動 `bundle update` でもよい
- セキュリティPRへの対応:
  - `bundle update` で既に対応済み → PRをCloseし「Already included via bundle update in commit xxxxx」とコメント
  - 未対応 → PRをマージ
- セキュリティアラートはリリース時の Gemfile.lock 更新で自動クローズされる
- `target-branch`: v4（4.x向け）と develop（5.x向け）の2エントリ
- **bundler-audit**: `rake lint` に統合済み。RubyGems ソースの gem の既知脆弱性を自動スキャンする。`ginseng-*` 系 gem は git ソースのため対象外。`ginseng-*` の依存 gem に脆弱性がある場合は、該当 gem のリポジトリで `bundle update` して対応する

### Codexレビュー確認

⚠ **手順は `sync` スキル（[.claude/skills/sync/SKILL.md](../.claude/skills/sync/SKILL.md)）の §4 へ移した**（#4731）。
要点: Codex のコメントには**返信と `+1` リアクションの両方**を付けて「完了」。

## 既知の注意事項

### rack 3.2問題

rack 3.2 + Sinatra 4.2 で「異なるアカウントの投稿として送信される」致命的問題が発生した（2025-10-12〜10-26）。
防御策（トークン整合性チェック・アカウントID検証）実装済み。rack 3.2.5 + Sinatra 4.1.1 に更新済み（#4053, #4054）。
ステージングでの同時アクセス再現テスト（#4055）完了済み（成功率100%）。
診断スクリプト: `bin/diag/concurrent_token_test.rb`。
詳細は [postmortem-2025-10-rack32.md](archive/postmortem-2025-10-rack32.md) を参照。

⚠⚠ **上限固定（`sinatra ~>4.1.0` / `rack ~>3.1.14`）は 2026-08-09 の #4508 で外れている。**
🔴 **外れた原因は、上限の由来が `ginseng-web` の gemspec に書かれていなかったこと**（コメントは
一貫して下限の理由である `# CVE-2024-21510` だった）。⚠ **advisory はこの事故を知らない**
（原因未特定で CVE になっていない）。**advisory だけで床を決めない。**

- **本番 4 台は `sinatra 4.2.1` / `rack 3.2.7`。**⚠ **`token_mismatch` は 2026-08-28 の実測で 0 件**
  （ログ保持 9 日ぶん・08-23 のニチアサ実況を含む）。**「再発していない」であって「起きない」ではない**
- **版の制約を `ginseng-web` からこちらへ移す作業が #4663。**⚠ `ginseng-web` の `lib/` は
  `sinatra` / `rack` / `rack-session` / `tilt` を一行も使っていないのに、gemspec だけが宣言を持っている
- ⚠⚠ **この 4 つと `puma` を触るときは、系列をまたぐなら「下限を上げるだけ」でも同時アクセステストを通す。**
  🔴 **事故のときの指定がまさに `sinatra >=4.2.0` だった**
- ⚠ `verify_token_integrity!` は `app/` にしかなく `test/` に無い。**あれは本番の防御策であって回帰テストではない**（#4663 の ③）

### 認証トークンの復号パターン

ユーザー由来の OAuth トークンは「平文」と「暗号化済み（`.encrypt`）」の両形式で入って来うる:

- **平文**: Mastodon / Misskey 純正クライアントが送る生 OAuth トークン、直 API アクセス等
- **暗号化**: モロヘイヤ WebUI / capsicum のように `/oauth/callback` の `access_token_crypt` を localStorage 等に保存して Bearer で送るパス

どちらでも扱えるよう正規化する場合は慣用句 `token.decrypt rescue token` を使う（`Account.get` / `UserConfig` / `AnnictService` / `LineService` / `LineAlertHandler` / `APIController#token` 等）。復号失敗は平文フォールバック。

一方、**管理者が設定ファイルに書く値は暗号化前提**なので `config['/path/to/secret'].decrypt`（rescue なし）とする。失敗＝設定不備でフェイルストップさせるのが正しい（Spotify / YouTube / Sidekiq auth 等）。

Controller 層での注意:

- **APIController#token** はモロヘイヤ固有 API 用。WebUI/capsicum の暗号化 Bearer を受けるので Bearer 分岐でも `.decrypt rescue bearer` する（5.19.1 / #4260 で修正）
- **MastodonController#token / MisskeyController#token** は純正クライアント向けプロキシ。Bearer は平文 OAuth トークン前提でそのままパススルー

内部の `@sns.token` には**常に平文**が入るのが不変条件。これが崩れると `sns.post` / `sns.toot` / Misskey の `body[:i]` / Mastodon の `Authorization: Bearer` 等、SNS 本家へ出る段階で 401 になる。

**Ruby 構文の落とし穴**: `return X rescue Y` を `def ... rescue ... end` のメソッド末尾 rescue と併用すると、`return` が発火せず次行にフォールスルーする（`return X; rescue Y` と解釈される）。必ず `plain = X rescue Y; return plain` か `return (X rescue Y)` と書くこと。5.19.1 の初版修正で実際に踏んだ罠で、[LineAlertHandler#token](../app/lib/mulukhiya/handler/line_alert_handler.rb#L17-L19) のように外側 rescue がない関数では同じ書き方が動くため気づきにくい。

### Webhook digest は資格情報（#4655）

`POST /mulukhiya/webhook/<digest>` は **digest だけで投稿権限が通る**（`verify_webhook!` 以外に認証が無い）。
⚠⚠ **したがってパスをログへ出すと、webhook を 1 回使うたびに完全な鍵が syslog に残る。**

- 既存の掃討はどれも当たらない — `Ginseng::Logger#mask_url` は `\A<scheme>://` に一致する**値**にしか
  効かず、`SCRUBBED_LOG_PARAMS` は**パラメータのキー**しか見ず、nginx 側のパターン（#4511 の
  `access_token=` / `"i":"` / `[?&]i=`）にも当たらない
- 対策は `LogScrubber#scrub_log_path`。⚠ **マウント位置ではなく digest の形（64 桁の 16 進）で判定する。**
  webhook のパスは `config/route.yaml` で変えられるので、**接頭辞で切ると設定変更で黙って秘匿が外れる**
- ⚠ **`not_found` のボディだけは丸めない。**あれはログではなく**要求した本人へ返す値**で、
  丸めても秘匿にならず 404 のボディ（api.md の契約）が変わるだけ
- ⚠⚠ **パーセントエンコードを解いてから判定する**（PR #4664 の Codex P1）。
  🔴 **`request.path` は生のまま（`PATH_INFO` そのもの）で、Sinatra の `params[:digest]` だけが
  デコード済み。**`%61` を 1 文字混ぜるだけで**引き当ては成功するのにログには丸ごと残る**
  という抜け道が開いていた（実測で確認）。**「パスから来る値」を扱うときは常にこの非対称を疑う**
- ⚠⚠ **不正なバイト列で例外を上げない**（PR #4666 の Codex P2）。`String#match?` も
  `String#split` も不正な UTF-8 で `ArgumentError` を上げる。🔴 **`Controller#before` の
  ログ行を組む途中なので、上げると request ログが丸ごと消え、`before` の rescue に落ちて
  `@sns` 未設定のまま経路が進む**（malformed な URL 1 本で 500 にできた）。
  ⚠ **[[project_log-credential-exposure]] と同型**（gem 側でも `mask_urls_in` が同じ理由で
  マスクごと外れていた。pooza/ginseng-core#587）。区切りは `path.b.split('/')` と
  **バイト単位で見る**（`/` は ASCII なので壊れない）

### Webhook digest の安定性

`Webhook.create_digest` は Webhook URL の一部となる digest を生成する。入力は SNS の URI、OAuth トークン、`/crypt/salt`（フォールバック: `/crypt/password`）の3要素。
これらの値や生成ロジックを変更すると Webhook URL が変化し、外部連携（tomato-shrieker 等）が 404 になる。
5.2.0 で `/crypt/salt` 廃止により発生（#4106、5.2.1 で修正）。この領域の変更は慎重に行うこと。

### デーモン管理

daemon-spawn gem は廃止済み（#4098）。`Ginseng::Daemon` はスタンドアロンクラスとしてフォアグラウンド実行する。デーモン化は OS の init システムに委任する。

- **FreeBSD (rc.d)**: `daemon(8)` でバックグラウンド化。stop は `bin/xxx_daemon.rb stop`（PID ファイル経由で TERM 送信）
- **Ubuntu (systemd)**: `Type=simple`、`ExecStop=/bin/kill -TERM $MAINPID`
- **デプロイ時**: rc.d スクリプト / systemd unit の更新が必要（[config/sample/](../config/sample/) 参照）

### ginseng-web

- `Ginseng::Web::Sinatra` ラッパークラスは廃止済み（v1.3.45。**削除の出荷は 2.0.0**）
- Controller は `Sinatra::Base` を直接継承
- **現行は 2.0.0**（2026-08-28 取り込み）。⚠ major の理由は公開クラスの削除と、
  **事故構成 `rack >=3.2.3` + `sinatra >=4.2.0` を要求する打ち捨てられたタグ（`v1.4.0`〜`v1.4.4`）の追い越し**
- gemspec の宣言は `rack >=3.1.14` / `rack-session >=2.1.1` / `sinatra >=4.1.0` / `tilt >=2.1.0` / `puma >=6.4.3`
  （**すべて下限のみ・上限なし**）。⚠ **これらは `lib/` で一行も使われていない。**引き取りは #4663
- デフォルトブランチ: main（2026-02-22にstableからリネーム済み。他のginseng-*も全てmainに統一済み）

### 番組表システム（Program）

キュアスタ！等で稼働する番組表機能。Mastodon 側にも改造があり、以下のフローで更新される:

1. Mastodon（WebUI）→ POST `/mulukhiya/api/program/update`（モロヘイヤに更新要求）
2. モロヘイヤ `ProgramUpdateWorker`（Sidekiq）→ GAS エンドポイントから最新データ取得 → Redis 更新
3. Mastodon → GET `/mulukhiya/api/program`（更新後のデータ取得）→ 自身の番組表表示を更新

- **データソース**: `/program/urls` に設定した外部 URL（GAS 等）から JSON を取得。302 リダイレクトは HTTParty が自動追従
- **スケジューラ**: Sidekiq Scheduler で毎分 `ProgramUpdateWorker` を実行
- **有効条件**: `livecure?` → `/program/urls` が空でないこと

番組表が更新されない場合の切り分け:

1. **Sidekiq が稼働しているか** — `ProgramUpdateWorker` は Sidekiq 経由で実行されるため、Sidekiq 停止時はスケジュール実行も POST 経由のジョブも処理されない
2. **GAS エンドポイントが応答するか** — サーバーから `curl -sL` で `/program/urls` の URL を直接取得して確認
3. **Redis のキャッシュが古くないか** — `GET /mulukhiya/api/program` のレスポンスと GAS の最新データを比較

## v5.0 設定構造の概要

`config/application.yaml` の主要な構造（詳細は [v5-plan.md](archive/v5-plan.md) を参照）:

```yaml
mastodon:
  capabilities:   # SNS固有の能力 (streaming, reaction, channel, decoration, repost)
  features:       # 機能フラグ (webhook, feed, announcement, annict)
  data:           # データアクセスパターン (account_timeline, favorite_tags, futured_tag, media_catalog)
service:          # 外部サービス設定 (amazon, annict, itunes, line, lemmy, peer_tube, piefed, spotify)
handler:
  pipeline:
    base:         # 共通ハンドラーリスト（Mastodonスーパーセット、実行順の正本）
    misskey:      # Misskey固有オーバーライド (exclude: [...])
webui:
  importmap:      # CDN ESMモジュールのURL管理
```

### user_config 更新時の注意

- `UserConfigStorage#update` は `deep_merge` + `deep_compact` で Redis に保存する
- 値を `null` で送るとそのキーは `deep_compact` で消える。認証解除など「ユーザー設定の削除」操作で利用する想定
- 4.x→5.0 で `service:` 配下に移動した外部サービス設定（annict, spotify, amazon, itunes, line, peer_tube, piefed 等）はフォールバック付き。削除操作では新旧両方のパスに `null` を送る必要がある（#4088 で対応済み）

### ハンドラスキーマと required

- `application.yaml` にデフォルト値があるキーには、ハンドラスキーマで `required` を付けない
- 理由: `local.yaml` で部分上書きする運用のため、required を付けると未上書きキーを持つ正常な設定が validation エラーになる
- スキーマを追加する際はまず `application.yaml` にデフォルトがあるかを確認する

## 関連リポジトリ

MastodonとMisskeyのソースコードがローカルに並列配置される。
パスはセッション開始時にユーザーから指示される。

用途:

- SNS側のAPI仕様確認、設定ファイルの参照
- モロヘイヤとの結合動作確認
- 必要に応じてSNS側のコード修正

### capsicum

[capsicum](https://github.com/pooza/capsicum) はFlutterベースのMastodon / Misskey クライアント。
モロヘイヤ導入済みサーバーでは拡張機能が利用可能になる設計。

- Issue相互参照: `pooza/capsicum#XXXX`
- API仕様: [docs/api.md](api.md) — capsicumが利用するモロヘイヤ固有エンドポイントのリファレンス
- API変更時: [docs/api.md](api.md)（NowPlaying・Webhook・番組情報・Annict は [docs/api-program.md](api-program.md)）を更新し、破壊的変更がある場合は capsicum リポジトリに Issue を起票する

## 開発サーバー・インフラ

SSH経由で操作可能。接続情報は `~/.ssh/config` で管理（リポジトリには含めない）。
エイリアス名はセッション開始時にユーザーから指示される。

| 種別     | 台数 | OS       |
|----------|------|----------|
| Mastodon | 3    | FreeBSD  |
| Misskey  | 1    | Ubuntu   |

リモート側の操作（git pull、マイグレーション、サービス再起動等）も可能。

サーバー構成・SSH接続・デプロイ手順・チューニング設定等の詳細は [pooza/chubo2 インフラノート](https://github.com/pooza/chubo2/blob/main/docs/infra-note.md) を参照。

## push前の必須手順

1. `bundle exec rubocop`（lint通ること）
2. `bundle update`（依存更新後も動作すること）
3. `bundle exec rake lint`（更新後のlintも通ること）
4. その上で push

## コーディング規約

⚠ **Ruby の書き方・テストの基本方針・表記規約の正本は [pooza/ginseng-style](https://github.com/pooza/ginseng-style) の `docs/`。** RuboCop 設定も同リポジトリの `config/rubocop.yml` を `inherit_gem` している（モロヘイヤの `.rubocop.yml` には固有の差分だけがある）。以下はモロヘイヤ固有の項目だけを置く。

- `docs/ruby.md` — 暗黙の return を使わない／論理的 2 スペース／`return` に多行チェインを繋がない理由／`disable?` パターン／文字列のエンコーディング
- `docs/writing.md` — 用語・パスとキーの書き方・⚠ マーカーの使い方
- `docs/workflow.md` — Issue 駆動・ブランチ・サイズラベルと重み予算・`ginseng-*` の変更手順

### モロヘイヤ固有

- slim_lint, erb_lint にも準拠する（`rake lint` に含まれる）
- テストの基底クラスは `Mulukhiya::TestCase`
- ハンドラー設定: `handler_config(:key)`（5.0でシンボル記法に統一完了、ネストはYAML構造で表現）

### テスト作成ガイド

テストは `Mulukhiya::TestCase`（`Ginseng::TestCase` 継承）を基底クラスとする。

#### disable? パターン

test-unitのライフサイクルは `setup` → `run_test` → `teardown`。
`disable?` が `true` を返すと `run_test` はスキップされるが、**`setup` は常に実行される**。
DB接続や外部サービスに依存する `setup` では、冒頭に `return if disable?` を追加すること。

```ruby
def disable?
  return true unless Environment.dbms_class&.config?  # DB未接続ならスキップ
  return true unless test_token                        # トークン未設定ならスキップ
  return super
end

def setup
  return if disable?  # setupも保護する
  @model = SomeModel.new
end
```

#### CI環境でのスキップ条件

CIでは `config/local.yaml` に `controller: mastodon|misskey` のみ設定される。
以下は未設定のため、該当チェックでテストが自動スキップされる:

- `Environment.dbms_class&.config?` → PostgreSQL DSN未設定
- `test_token` → OAuthトークン未設定
- `account` → トークン経由のアカウント取得不可

#### Handler経由の間接DB依存

一見DB無関係なクラスも、Handler初期化チェーンを通じてDB接続を要求する場合がある:

`TagContainer.new` → `normalize` → `TaggingHandler` → `Handler#initialize` → `SNSService` → `account_class` → `Sequel::Model` → DB必須

このようなケースでは `disable?` に `Environment.dbms_class&.config?` チェックを入れるか、
`rescue` で例外を捕捉して `true` を返す。

### RuboCopに含まれない個人規約

⚠ **正本は [pooza/ginseng-style](https://github.com/pooza/ginseng-style) の `docs/ruby.md`。** 新しい指示が出たらそちらへ追記する（モロヘイヤだけの話ではないため）。

### ドキュメント表記規約

⚠ **正本は [pooza/ginseng-style](https://github.com/pooza/ginseng-style) の `docs/writing.md`**（用語・パスとキーの書き方・⚠ マーカーの使い方・クロスリポジトリの Issue 参照）。以下はモロヘイヤ固有の呼称だけを置く。

- **ボットの呼称**: 英名（`info_bot` 等）ではなく日本語の役割名（「お知らせボット」等）を使う
