# API リファレンス

モロヘイヤが提供する API エンドポイントのリファレンス。

capsicum 等のクライアントアプリが、モロヘイヤ固有の機能を利用する際に参照する。

## 目次

- [共通仕様](#共通仕様)
- [モロヘイヤ検出プロトコル](#モロヘイヤ検出プロトコル)
- [プロキシ経由の投稿](#プロキシ経由の投稿)
- [エンドポイント一覧](#エンドポイント一覧)
  - [P1: サーバー情報・診断](#p1-サーバー情報診断)
  - [P2: ユーザー設定・ハンドラー管理](#p2-ユーザー設定ハンドラー管理)
  - [P3: タグ・フィード・投稿・メディア](#p3-タグフィード投稿メディア)
  - [P4: NowPlaying・Webhook・番組情報](#p4-nowplayingwebhook番組情報)
  - [Annict 連携（エピソードブラウザ）](#annict-連携エピソードブラウザ)
  - [認証（OAuth）](#認証oauth)

## 共通仕様

### ベースパス

モロヘイヤ固有のエンドポイントは全て `/mulukhiya/api` 配下。

診断用エンドポイントのみ SNS の API パス配下に配置:
- Mastodon: `/api/v1/mulukhiya/diag`
- Misskey: `/api/mulukhiya/diag`

### レスポンス形式

全エンドポイント共通で `application/json; charset=UTF-8`。

### 認証方式

| 方式 | 対象コントローラ | 送信方法 |
|------|-----------------|----------|
| Bearer トークン | MastodonController | `Authorization: Bearer {token}` ヘッダ |
| `:i` パラメータ | MisskeyController | リクエストボディの `i` フィールド、または `Authorization` ヘッダ |
| Bearer トークン | APIController | `Authorization: Bearer {token}` ヘッダ（暗号化トークンも可） |

### 認証レベル

| レベル | 説明 |
|--------|------|
| 不要 | 認証なしでアクセス可能 |
| オプショナル | 認証なしでもアクセス可能。認証ありの場合、追加情報が返る |
| 必須 | `sns.account` が取得できない場合 403 |
| 管理者 | `sns.account.admin?` が `true` でない場合 403 |

⚠ **`/mulukhiya/api/*` の書き込みの要求（GET / HEAD / OPTIONS 以外）では、書き込みのスコープを持たないトークンは使えない**（#4845）。
「必須」「管理者」の口は 403 になる。書き込みのスコープは `write` か `write:*` を 1 つでも持つこと（Mastodon の `read write follow push`、
Misskey の `write:notes` など）。Misskey の本人のトークン（Web の UI が使うもの）はすべての権限を持つので通る。

- 読み取りの意味しかない `POST /account/is_cat`・`POST /nowplaying/resolve`・`POST /nowplaying/resolve-url` は対象外
- 5.42.x までは、読み取り専用のトークンでも設定の更新や管理者向けの操作が通っていた

### エラーレスポンス

#### 不正な UTF-8 (400)

リクエストに UTF-8 として読めないバイト列が含まれていると、**どのルートでも** 400 を返す（5.40.0〜・#4600）。
`/mulukhiya/api/*` だけでなく、モロヘイヤが中継している Mastodon / Misskey の API パスと webhook も対象。

```json
{"error": "リクエストに不正な UTF-8 バイト列が含まれています。"}
```

- JSON の本文は全体を、フォーム・multipart は値とキーを検査する。**アップロードするファイルの中身とファイル名は検査しない**
- **再送しても直らない。**クライアント側で文字列の切り方（マルチバイト文字の途中で切っていないか）を直すこと
- 5.39.x までは 500 になるか、JSON の本文が丸ごと捨てられて「内容が空の投稿」として扱われていた

#### 認証エラー (403)

```json
{"error": "Unauthorized"}
```

#### Not Found (404)

**ルートが返した 404**（投稿が無い / 機能が無効）。⚠ **他人の投稿は 404 ではなく 403**（`updatable_by?` で弾く）:

```json
{"error": "Not Found"}
```

**ルート自体が存在しない 404**（未定義のパス）:

```json
{"package": "ginseng-core", "class": "Ginseng::NotFoundError", "message": "Resource /path not found."}
```

⚠ **5.37.0 (#4520) で、この 2 つが区別できるようになった。**それ以前は Sinatra の
`not_found` ハンドラが**ルートの組み立てたボディを毎回上書き**しており、
**すべての 404 が下の形**になっていた。⚠⚠ そのため 403 / 422 / 5xx は `error` /
`errors` キーを持つのに **404 だけキーの形が違い、クライアントがキーの有無で
分岐できなかった**。404 の理由も全部同じボディに潰れていた。

⚠ **下の形は RSS / HTML のルートでも JSON で返り、Content-Type も `application/json`（5.39.0〜、#4725）。**それ以前はルートの Content-Type（`application/rss+xml` 等）のまま JSON の本文が返っていた。

#### バリデーションエラー (422)

```json
{"errors": {"field_name": ["エラーメッセージ"]}}
```

#### 競合 (409)

**5.38.0〜（#4579）: モロヘイヤ自身が返す 409 には `code` が付く。**再試行してよいかは `code` で判定する。

```json
{"error": "別の更新が進行中です。少し待って再試行してください。", "code": "locked"}
```

| `code` | 意味 | 再試行 | `Retry-After` |
|---|---|---|---|
| `locked` | 書き込みロックの競合（番組表の編集 5 ルート / 投稿テンプレートの作成・更新・削除） | **してよい**（一過性）。番組表は再取得してから送り直す | **付く**（秒。ロックの残り寿命を切り上げた値で、最低 1。取れないときはロックの TTL・#4763） |
| `auto_update` | 番組表の自動更新が有効（`/program/auto_update: true`） | **無駄**（設定を変えるまで通らない） | 付かない |
| `duplicate_key` | 番組表のキーが既にある | **無駄**（入力を変える） | 付かない |
| `template_limit` | 投稿テンプレートが上限（50 件） | **無駄**（どれかを消すまで通らない） | 付かない |
| `duplicate_request` | Annict の同じ記録・レビューが直前に送られている | ⚠ **そのまま送り直さない**（下記） | 付かない |
| `annict_not_found` | 番組表の「話数 ＋」で、次の話数が Annict にまだ無い（5.39.0〜 / #4771）。**話数は進めていない** | **してよい**（時間を置いて。放送直後は未登録のことがある） | 付かない（Annict に載る時刻は分からない） |

⚠⚠ **`duplicate_request` は一過性ではない。**冪等性ロックは**先の要求が成功すると TTL（既定 30 秒）まで残る**ので、
待って送り直すと**先の要求が成功していた場合に二重に記録される**。先の要求の結果を確かめてから判断すること。
（先の要求が失敗した場合はロックがすぐ外れるので、送り直してもそのまま通る。）

⚠ **判定に `error` の文言を使わないこと。**文言は予告なく推敲する。5.37.x 以前は `code` が無く、文言でしか区別できなかった。
`code` が無い 409（5.37.x 以前、または上流の SNS が返した 409 の透過）は、従来どおり「再試行は無駄」と扱うのが安全。

#### ゲートウェイエラー (502等)

SNS 本体への転送が失敗した場合、SNS が返したステータスコードをそのまま返す。

**⚠ 5.31.0 (#4480) から、上流が返した包絡をそのまま透過する。`error` の型が SNS 種別で変わる。**
従来はどの上流でも `{"error": "Bad response NNN"}`（`error` は文字列）に潰れていた。

| 上流 | ボディ | 例 |
|---|---|---|
| Misskey | `error` は**オブジェクト** | `{"error":{"code":"TOO_MANY_DRAFTS","message":"...","id":"...","kind":"client"}}` |
| Mastodon | `error` は**文字列** | `{"error":"Validation failed: Text is too long"}` |

クライアントは `error` の型を確かめてから読むこと。以下の場合は従来どおり
`{"error": "Bad response NNN"}`（文字列）に倒れる。

- 上流が JSON を返さない（nginx の HTML 502 等）
- 上流ボディが 65,536 バイトを超える
- **上流ボディが JSON の配列**（`{"error": ...}` を期待するクライアントが読めないため透過しない）
- **413（アップロード上限超過）** — 透過せずモロヘイヤの文言を返す。上流（nginx）が HTML を返すことが多く、そのまま出しても利用者に伝わらないため
- **引用元（他人のサーバー）の取得失敗** — 502 + モロヘイヤの文言に倒れる。透過するのは**モロヘイヤ自身の上流**が返したものだけで、引用 URL の先のサーバーのステータス・ボディは返さない
- **モロヘイヤ自身の内部読みの失敗** — 5.35.0（#4631）から。⚠ **クライアントの操作対象が無いのではない。**下記参照

**上流の待ち時間ヘッダの中継**（5.39.0〜、#4775）: 上流のステータスを透過するときは、
`Retry-After` / `X-RateLimit-Limit` / `X-RateLimit-Remaining` / `X-RateLimit-Reset` も上流の値のまま付ける。
🔴 **Mastodon は 429 に `Retry-After` を付けず、`X-RateLimit-Reset`（ISO 8601）だけを返す**ので、
クライアントはこれを読んで窓が明けるまで待つこと。⚠ 5.38.x 以前はヘッダを中継しておらず、
「429 だが、いつ解けるか分からない」形で返っていた。⚠ 上の「倒れる」場合（502 + モロヘイヤの文言）には付けない。

**⚠ 内部読みの失敗による 502**（5.35.0〜、#4631）:

`PUT /api/{version}/statuses/{id}` は、送らなかったパラメータを Mastodon が「空で更新」と
扱うため、**リクエスト処理中にモロヘイヤ自身が 2 本の内部 GET**（`/statuses/{id}/source` と
`/statuses/{id}`）を投げて現在値を復元する（#4589）。応答は

```json
{"error": "internal fetch failed"}
```

で、**HTTP ステータスは 502**。

🔴 **文言は固定 (5.36.0〜、#4657)。**⚠ **以前は `internal fetch failed (fetch_status):
Bad response 404` のように内部メソッド名と上流ステータスが混ざっていた**が、
**内部情報の露出**なので落とした。切り分けに要る情報はサーバー側の syslog / Sentry に残る。

⚠⚠ **内部読みの失敗が「すべて」502 になるわけではない。**

| 失敗した場所 | 上流のステータス | クライアントへの応答 |
|--------------|----------------|--------------------|
| 1 本目 `fetch_status_source` | **4xx** | ⚠ **そのまま透過**（通常の 404 / 401 が返る） |
| 1 本目 `fetch_status_source` | 5xx・接続失敗 | **502** + `internal fetch failed` |
| 2 本目 `fetch_status` | **401 / 429** | 🔴 **そのまま透過** (5.36.0〜、#4657) |
| 2 本目 `fetch_status` | それ以外の 4xx・5xx | **502** + `internal fetch failed` |

⚠ **1 本目の 4xx を付け替えないのは意図的。**「投稿が消えている」「リモートの投稿」
「トークンが切れている」は**本当にクライアント起因**で、日常的に通る経路。
一律に付け替えると**古い投稿を編集しようとしただけで 502 と Sentry イベントが出る**。

⚠ **2 本目の非対称を付け替えるのも意図的。**1 本目が通ったのに 2 本目だけ 404 になるのは
クライアント起因ではありえない（投稿が無ければどちらも 404）。**その非対称そのものが
#4621 の症状**だった。

🔴 **ただし 401 / 429 は例外 (5.36.0〜、#4657)。**⚠ **2 本の間に状態が変わりうる** ——
上流のレート制限 (429) は 2 本目だけに当たるのが普通で、トークンの失効 (401) もこの窓で起きる。
**どちらもクライアントがリトライ・再認証で回復できる**ので、502 に潰すと
**回復の導線が消える**（以前は capsicum が 429/401 として扱えなかった）。

🔴 **`internal fetch failed` を「その投稿は無い」と読まないこと。**以前は上流の 404 を
そのまま透過していたため、**クライアントからはユーザーの操作ミスに見え、かつ
401 / 404 の alert 抑止に乗って Sentry にも上がらなかった**（ALT 編集が全ユーザーで
壊れていても観測面に何も出ない状態）。この 502 は**必ず alert される**ので、
見たらサーバー側の問題として報告してよい。

**⚠ 上流が 404 を返した場合の透過は 5.37.0 (#4520) で効くようになった。**
それ以前は Sinatra の `not_found` ハンドラがボディを差し替えるため
`{"package":"ginseng-core","class":"Ginseng::NotFoundError",...}` になっていた。
⚠ **5.36.0 以前を相手にするクライアントは、この形を「モロヘイヤのルートが無い」と
読まないこと。**

### 機能フラグ

一部のエンドポイントは `config/application.yaml` の capabilities / features / data 設定に依存する。
無効な機能のエンドポイントにアクセスした場合は 404 を返す。

⚠ **404 にならない例外が 2 つある。**

| フラグ | `false` のときの実際の応答 |
|--------|--------------------------|
| `features.media_catalog` | **503**（下の表を参照。「機能未提供」の 404 と「現在 OFF」を区別するため） |
| `features.media_update` | 🔴 **エンドポイントを一切ゲートしていない。**`false` でも `PUT` は通常どおり処理される |

🔴 **`features.media_update` はディスカバリ専用のフラグ**（#4656）。モロヘイヤは
このフラグでルートを塞がないので、**`false` のまま `PUT` を送ると通ってしまう構成があり得る**。
実際に失敗する構成では **nginx が 405 を返し、リクエストはモロヘイヤに到達しない**
（`$status_put_backend` map が Purpose を含むキーへ是正されていない場合。#4474 / pooza/chubo2#188）。
⚠ **クライアントは「404 でないから使える」と判断しないこと。**導線の出し分けは
`features.media_update` を見て決める。

主要なフラグ（Mastodon / Misskey 共通で `true`。⚠ Pleroma 系は 5.50.0 から `repost` も `true`。対象外のもの（注目のタグ・お知らせの push）は `false`。[pleroma.md](pleroma.md) の「進み具合」）:

| 設定パス | 依存するエンドポイント |
|----------|----------------------|
| `/{controller}/capabilities/repost` | `/status/tags`, `/status/nowplaying` |
| `/{controller}/data/account_timeline` | `/status/list` |
| `/{controller}/data/favorite_tags` | `/tagging/favorites` |
| `/{controller}/data/media_catalog` | `/media`（無効時は 503 + JSON `{available: false, ...}`）, `/feed/media`（無効時は 503 + 空 RSS チャネル） |
| `/{controller}/features/feed` | `/feed/list` |
| `/{controller}/features/announcement` | `/announcement/update` |
| `/{controller}/features/annict` | `/annict/oauth_uri`, `/annict/auth`, `/annict/record`, `/tagging/dic/annict/episodes`, `/program/works`, `/program/works/:id/episodes` |
| `features.annict_review`（サーバーが `annict?` を満たすとき `true`。#4342 未デプロイのバージョンではキー自体が欠落し capsicum は false 判定できる） | `/annict/review` |
| `features.word_suggest`（`/word_suggest/urls` 設定時に有効） | `/word/suggest` |
| `features.nowplaying_resolver`（常時 `true`） | `/nowplaying/resolve` |
| `features.compose_templates`（常時 `true`。#4457 未デプロイのバージョンではキー自体が欠落し capsicum は false 判定して導線を出さない） | `/compose/templates`（GET/POST/PUT/DELETE） |
| `features.media_update`（Mastodon ＋ `/mastodon/capabilities/media_update` の opt-in、または 5.50.0 からの Pleroma 系（Akkoma）＋ `/pleroma/capabilities/media_update` の opt-in ＋ ginseng-fediverse 1.8.30 以降。既定は `false`。⚠ **モロヘイヤの版番号では代用できない**。⚠⚠ **ゲートには使われていない**——上の注記を参照） | `PUT /api/:version/statuses/:id`（`X-Mulukhiya-Purpose: media_update`） |
| `features.nowplaying_url_resolver`（`NowplayingUrlResolver.enabled?`・#4415）。ナウプレ enrich の**逆方向**（共有 URL → メタ解決） | `POST /nowplaying/resolve-url` — capsicum の Share 経路 enrich の可否判定に使う |
| `features.spotify_enabled`（`/service/spotify/oauth/user_oauth_enabled` + 資格情報設定時に有効） | `/spotify/oauth_uri`, `/spotify/auth`, `/spotify/currently_playing` |
| `features.spotify_linked`（当該ユーザーが Spotify 連携済みか） | `/spotify/currently_playing` |
| `features.user_handler_config`（常時 `true`。#4936 未デプロイのバージョンではキー自体が欠落し capsicum は false 判定して入口を出さない） | `/handler/list`, `/handler/config` |
| `features.x_post`（常時 `true`。#4980 未デプロイのバージョンではキー自体が欠落し capsicum は false 判定する） | `/x/post` |

## モロヘイヤ検出プロトコル

capsicum のような汎用クライアントが、接続先サーバーにモロヘイヤが導入されているかを自動検出するための手順。

### 推奨手順

1. `GET https://{domain}/mulukhiya/api/about` にリクエストを送る
2. HTTP 200 + JSON レスポンスが返れば「モロヘイヤあり」と判定
3. 404、接続エラー、タイムアウト等であれば「モロヘイヤなし」と判定

### なぜ `/mulukhiya/api/about` か

- **認証不要**で常にアクセス可能
- **バージョン情報**を含むため、クライアント側で互換性判断が可能
- **コントローラ種別**（`mastodon` / `misskey`）が返るため、SNS タイプの二重検出が不要
- `/api/v1/mulukhiya/diag` はデフォルト無効（`/diag/enable: false`）のため検出には不向き
- `/nodeinfo` は標準プロトコルでありモロヘイヤ非導入サーバーでも応答するため、検出には使えない

### レスポンスの活用

```json
{
  "package": {
    "version": "5.1.0",
    "url": "https://github.com/pooza/mulukhiya-toot-proxy"
  },
  "config": {
    "controller": "mastodon"
  }
}
```

- `package.version`: セマンティックバージョニング。クライアント側で API 互換性を判断する材料
- `config.controller`: `mastodon`・`misskey`・`pleroma`（5.43.0〜・Akkoma・試験的）のいずれか。SNS タイプに応じた API パスの切り替えに使用

### 検出後の追加確認（任意）

モロヘイヤの検出後、サービスの稼働状況を確認したい場合:

```
GET /mulukhiya/api/health
```

HTTP ステータス 200 なら全サービス正常、503 なら一部サービスに異常あり。

## プロキシ経由の投稿

### 仕組み

モロヘイヤは nginx のリバースプロキシとして動作する。
クライアントが標準の SNS API（`POST /api/v1/statuses` 等）を呼ぶと、nginx がモロヘイヤにルーティングし、ハンドラーパイプラインを通してから SNS 本体に転送する。

```
クライアント → nginx → モロヘイヤ(:3008) → [パイプライン処理] → SNS本体(:3000)
```

### X-Mulukhiya ヘッダ

ループ防止用の内部ヘッダ。**クライアントが意識する必要はない。**

- nginx は `X-Mulukhiya` ヘッダの有無でルーティング先を切り替える
  - ヘッダなし → モロヘイヤへルーティング
  - ヘッダあり → SNS 本体へ直接ルーティング
- モロヘイヤが SNS に転送する際に自動的に `X-Mulukhiya: {パッケージ名}` を付与する
- クライアントがこのヘッダを送信する必要はない

### X-Mulukhiya-Purpose ヘッダ

`PUT /api/v{version}/statuses/{id}` で本文更新の可否を制御するヘッダ。
SNS における「発言の責任」の観点から、本文の自由な編集はデフォルトで禁止している。

| X-Mulukhiya-Purpose | 許可されるパラメータ | 用途 |
| --- | --- | --- |
| （なし / 空） | `media_attributes` のみ | メディア説明（ALT）の編集（直接アクセス時） |
| `media_update` | `media_attributes` のみ | メディア説明（ALT）の編集（クライアントから） |
| `tag` | `status`, `media_attributes` | ハッシュタグの付け替え（モロヘイヤ内部用） |

- Purpose ヘッダなし: 直接アクセス時。`media_attributes` 以外は除去される
- Purpose が `media_update`: クライアント（capsicum 等）からの ALT 編集リクエスト。nginx が Purpose ヘッダの有無でルーティングするため、クライアントはこの値を指定する
- Purpose が `tag`: モロヘイヤ自身がハッシュタグを書き換える際に使用（将来の #3877 対応）
- 不明な Purpose: 422 Unprocessable Entity を返す
- ⚠ **アンケートを持つ投稿は編集できない**（5.34.0〜、#4625）。`status with poll is not editable` の
  422 を返す。Mastodon は `poll` を送らないと**票ごと destroy** する一方、**送って復元することも
  できない**（`hide_totals` を REST が返さない／残り 5 分未満と期限切れは上流の検証に落ちる）ため、
  「隠した票が見える」「票が消える」より断るほうを採った。到達するのは `tag` だけ
  （Mastodon は添付とアンケートを同時に持てないので ALT 編集には来ない）
- ⚠ **現状維持したい値は上流へ送り直している**（#4589 / #4625）。Mastodon は「送らなかった
  パラメータ」を現状維持ではなく**空で更新**として扱うため、`media_ids` / `spoiler_text` /
  `sensitive` をモロヘイヤが復元して送る。⚠ **本文が空の投稿では `spoiler_text` を送らない**
  （送ると上流が CW を本文へ昇格させる＝#4623）

> **nginx 前段がある構成では「Purpose なし」は外部から使えない（#4474）。**
> `$status_put_backend` map が Purpose の無い外部 PUT を `reject` に落として **405** を返すため、
> 上表の「（なし / 空）」行に到達できるのは、モロヘイヤ自身が `X-Mulukhiya` を付けて転送する
> 内部リクエストか、nginx を経由せず :3008 を直接叩いた場合だけ。**capsicum のような外部
> クライアントは `media_update` の明示が必須。**素の `PUT` は本体の編集要求として 405 で弾かれる。

### Idempotency-Key ヘッダ

再送で二重投稿にならないようにするヘッダ（5.34.0〜、#4598）。**Mastodon のみ。**

- クライアントが付けた `Idempotency-Key` を、モロヘイヤが**そのまま上流へ中継する**
- 対象は `POST /api/v{version}/statuses`（プロキシ経路）と `POST /mulukhiya/webhook/{digest}`（Slack 互換 webhook）
- ⚠ **モロヘイヤは自分では生成しない。**付いてこなければ付けずに転送する（本文から自動生成すると、実況の意図的な連投が畳まれて投稿が消える）
- ⚠ **中継するのはこのヘッダだけ。**`Host` / `Cookie` / `Authorization` 等は転送しない
  - ⚠⚠ **これは #4598 で新設した「中継枠」の話であって、全経路の話ではない。**
    `PUT /api/v{version}/statuses/{id}`（ALT 編集・タグ書き換え）は**従来どおり受信ヘッダを
    ほぼそのまま上流へ引き継ぐ**。v5.33.0 から変わっていない挙動なので、
    **この節の断り書きを PUT 経路にも当てはめないこと**
  - ⚠ **ただし PUT 経路でも `Cookie` は届かない。**`upstream_headers` が外すのは
    `X-Mulukhiya-Purpose` だけだが、その後段の `MastodonService#create_headers` が
    **大文字小文字を問わず `Cookie` を落とす**。`Authorization` は**届く**（クライアントの
    トークンで上流を叩くため）ので、**「Cookie も Authorization も届かない」と読まないこと**
- ハンドラで本文が書き換わっても影響しない。キーが一致すれば上流は既存の投稿を返す

⚠ **上流の畳み込みは TTL 1 時間・アカウント単位**（Mastodon の `PostStatusService` が
`idempotency:status:{account}:{key}` を `setex` する）。**秒〜分の再送には効くが、それを超える
再実行では効かない。**「1 時間以上あとに同じキーで投げれば重複しない」ことは期待できない。

⚠ **Misskey には相当する仕組みが無い**ため、このヘッダは送信されない。

### パイプライン処理

以下の処理が**透過的に**適用される。クライアントは標準 API を呼ぶだけでよい。

#### 投稿時（pre_toot）

URL 正規化、短縮 URL 展開、NowPlaying URL 展開（iTunes/Spotify/YouTube/PeerTube の URL → Title/Album/Artist）、デフォルトタグ付与、辞書タグ付与、ユーザータグ付与、CW 自動設定など。キーワード検索による暗黙の NowPlaying URL 補完は廃止し、明示 API `POST /nowplaying/resolve` へ移行（#4382）。

#### メディアアップロード時（pre_upload）

画像フォーマット変換、画像リサイズ、音声フォーマット変換、動画フォーマット変換。

#### 投稿後（post_toot）

結果通知、チャンネル通知など。

### プロキシ対象のエンドポイント

#### Mastodon

| エンドポイント | メソッド | 処理内容 |
|---------------|---------|---------|
| `/api/v{version}/statuses` | POST | 投稿作成（pre_toot → SNS → post_toot） |
| `/api/v{version}/statuses/{id}` | PUT | 投稿更新（`X-Mulukhiya-Purpose` ヘッダで許可範囲を制御、下記参照） |
| `/api/v{version}/media` | POST | メディアアップロード（pre_upload → SNS → post_upload） |
| `/api/v{version}/media/{id}` | PUT | メディア更新（サムネイル変換） |
| `/api/v{version}/statuses/{id}/favourite` | POST | お気に入り（SNS → post_fav） |
| `/api/v{version}/statuses/{id}/reblog` | POST | ブースト（SNS → post_boost） |
| `/api/v{version}/statuses/{id}/bookmark` | POST | ブックマーク（SNS → post_bookmark） |

#### Misskey

| エンドポイント | メソッド | 処理内容 |
|---------------|---------|---------|
| `/api/notes/create` | POST | ノート作成（pre_toot → SNS → post_toot） |
| `/api/notes/drafts/create` | POST | 下書き作成（pre_toot → SNS → post_toot） |
| `/api/notes/drafts/update` | POST | 下書き更新（pre_draft → SNS → post_toot） |
| `/api/drive/files/create` | POST | ファイルアップロード（pre_upload → SNS → post_upload） |
| `/api/notes/favorites/create` | POST | お気に入り（SNS → post_bookmark） |
| `/api/notes/reactions/create` | POST | リアクション（SNS → post_reaction） |

> **`favorites/create` の冪等挙動（#4380 / #4383 / #4480）**: お気に入りは冪等操作のため、上流 Misskey が `ALREADY_FAVORITED`（既にお気に入り済み）を返した場合は成功（200・空ボディ `{}`）として扱う。**⚠ 5.31.0 から条件が「400 のすべて」ではなく `error.code == "ALREADY_FAVORITED"` に絞られた。** それ以外の 400（`NO_SUCH_NOTE` 等）は上流の包絡をそのまま透過する（従来は成功に丸めており、不正な `noteId` が 200 で返っていた）。**この冪等成功パスでは `post_bookmark` 副作用（PieFed ミラー `piefed_bookmark` / `result_notification`）を発火しない**。PieFed ミラーは `piefed.clip` が呼び出しごとに新規投稿を作る非冪等操作で、再お気に入りのたびに dispatch すると PieFed 重複投稿・重複通知を生むため。副作用は初回お気に入り（上流 200）時にのみ走る。mulukhiya を経由せず（直接 Misskey 等で）先にお気に入り済みの note は PieFed ミラー対象外となる。

#### Pleroma 系（Akkoma）

`MastodonController` を継承しているので、上の Mastodon の表のエンドポイントはそのまま通る。加えて、Pleroma 固有の絵文字リアクションの口を受ける（[pleroma.md](pleroma.md)）。

| エンドポイント | メソッド | 処理内容 |
|---------------|---------|---------|
| `/api/v{version}/pleroma/statuses/{id}/reactions/{emoji}` | PUT | 絵文字リアクション（SNS → post_reaction。5.46.0 から） |
| `/api/v{version}/pleroma/statuses/{id}/reactions/{emoji}` | DELETE | 絵文字リアクションの取り消し（SNS へ中継するだけ） |

### クライアント側での制御

ハンドラーの有効/無効はアカウント単位で制御可能。

- `GET /mulukhiya/api/handler/list` で、利用者に見せるハンドラーの一覧と現在の状態を取得（#4195）
- `POST /mulukhiya/api/handler/config` で 1 つのハンドラーを切り替え（#4196）。`toggleable: false` のものは 422 で拒む
- この 2 本が使えるかは `/about` の `features.user_handler_config` で見分ける（#4936）
- `POST /mulukhiya/api/config/update` でユーザー設定を変更
- `toggleable: true` に設定されたハンドラーはユーザーが ON/OFF 可能。⚠ **既定は `false`**（#4952）。止められるのはナウプレ・URL・画像の取得、短縮 URL の展開・URL の正規化、実行結果の通知・リプライのリアクション・PieFed、添付の種類のタグ（`media_tag`）だけで、デフォルトハッシュタグ・タグ付け・アップロードの変換・サーバーの bot などは止められない。正本は `config/application.yaml` の `handler` と `test/unit/lib/handler_toggleable_policy.rb`
- `toggleable: false` のハンドラーには、利用者の設定（`/handler/{name}/disable`）は効かない。`/config/update` で書けても無視される（#4196）
- 設定パス: `/handler/{handler_name}/disable` を `true` / `false` で切り替え

## エンドポイント一覧

### P1: サーバー情報・診断

#### GET /mulukhiya/api/about

サーバー情報を取得する。モロヘイヤの検出にも使用する。

- **認証**: 不要
- **パラメータ**: なし

**レスポンス例**（Mastodon）:

```json
{
  "package": {
    "authors": ["Author Name"],
    "description": "各種ActivityPub対応サーバーへの投稿に対して、内容の更新等を行うプロキシ。",
    "email": ["author@example.com"],
    "license": "MIT",
    "url": "https://github.com/pooza/mulukhiya-toot-proxy",
    "version": "5.36.0"
  },
  "config": {
    "controller": "mastodon",
    "status": {
      "label": "投稿",
      "reblog_label": "ブースト",
      "max_length": 2400,
      "spoiler": {"text": null, "emoji": null, "shortcode": null},
      "default_hashtag": "precure_fun"
    },
    "theme": {
      "color": "#6364FF"
    },
    "capabilities": {
      "media_update": true,
      "repost": true,
      "streaming": true
    },
    "features": {
      "annict": true,
      "annict_linked": true,
      "annict_review": true,
      "announcement": true,
      "announcement_push": false,
      "compose_templates": true,
      "feed": true,
      "media_catalog": true,
      "media_update": true,
      "nowplaying_resolver": true,
      "nowplaying_url_resolver": true,
      "program_editable": true,
      "spotify_enabled": false,
      "spotify_linked": false,
      "user_handler_config": true,
      "webhook": true,
      "word_suggest": true,
      "x_post": true
    },
    "handlers": ["amazon_image", "default_tag", "itunes_music_nowplaying", "..."],
    "admin_role_ids": ["3"],
    "info_bot": {
      "username": "info",
      "acct": "info@precure.ml",
      "url": "https://precure.ml/@info",
      "display_name": "モロヘイヤからのお知らせ"
    },
    "status_url": "https://uptime.b-shock.org/status/bshockdon",
    "founded_at": "2018-04-01",
    "preopened_at": null
  }
}
```

**`admin_role_ids`**: 管理者権限を持つロールの ID 一覧（文字列配列）。Mastodon の `user_roles` テーブルから `permissions` ビット 0（Administrator）が立っているロールを返す。⚠ **Misskey でも実 ID を返す**（`isAdministrator` が立っているロールを引く・#4176）。空配列になるのは **DB 未接続時とエラー時**。capsicum でユーザーのロール ID と照合し、管理者バッジ表示に利用する（`pooza/capsicum#159`）。

**`info_bot`**: お知らせボットのプロフィール情報。`username`、`acct`（@user@domain 形式）、`url`（プロフィールページURL）、`display_name` を含む。お知らせボットのトークンが未設定の環境では `null` を返す。capsicum のお知らせ画面でボットのプロフィールリンク表示に利用する（`pooza/capsicum#189`）。

**`status_url`**: ステータスページの URL。`config/local.yaml` の `/status_url` で設定する。未設定時は `null`。Mastodon は `/api/v2/instance` から取得可能だが、Misskey には該当 API がないため、モロヘイヤ経由で統一的に提供する（`pooza/capsicum#247`）。

**`founded_at`**: サーバーの正式オープン日（本公開日。ISO 8601 date, `YYYY-MM-DD`）。`config/local.yaml` の `/founded_on` で設定する。**未設定時は最古ローカルアカウントの作成日で近似**（Mastodon は `accounts` の最古ローカル行、Misskey は最古 `user` の aid から復号）。DB 未接続時は `null`。最古アカウントの作成日が正式オープン日とずれるサーバー（プレ公開を経た台、管理者アカウントを開設前に作った台など）は `/founded_on` を明示設定する。capsicum はヒューリスティックを持たず本値を単純採用する（`pooza/capsicum#818`）。

**`preopened_at`**: プレ公開（限定公開）を経たサーバーの、正式オープン前の公開開始日（ISO 8601 date, `YYYY-MM-DD`）。`config/local.yaml` の `/preopened_on` で設定する。`founded_at` と違い**最古アカウント fallback は持たず**、設定時のみ値を返す（プレ公開の有無は運用者しか判定できないため）。プレ公開の無いサーバーでは `null`。`preopened_at ≤ founded_at` の関係になる。capsicum は両値を並べてサーバー沿革を表示する（`pooza/capsicum#818`）。

**`features.annict` / `features.annict_linked`**: `features.annict` は **サーバーレベル**の設定（当該モロヘイヤサーバーで Annict の client_id/secret が設定済みか）。`features.annict_linked` は **ユーザーレベル**の状態で、リクエストの Bearer トークンに紐付く SNS アカウントに Annict access_token が保管済みなら `true`（未連携・トークン無しは `false`、無認証リクエストでも `false`）。token 存在のみで判定し liveness/refresh の確認は行わない。capsicum は両者を組み合わせ、「サーバーは Annict 対応かつ当該ユーザーが連携済み」のときのみ感想投稿ボタンを表示する（`pooza/capsicum#298`）。

**`features.media_catalog`**: メディアカタログ機能の現在のオン/オフ状態。実体は `/{controller}/data/media_catalog` を `/about` で features 側に合流させたもの（discovery を features 一本に集約するため、`annict_linked` と同じ動的合流パターン、#4343）。既定値は Mastodon・Misskey とも `true`（Mastodon は 5.41.0・#4789、Misskey は 5.43.0・#4838 で戻した）。Pleroma 系（Akkoma）も 5.47.0 から `true`（#4911）。5.23.0〜5.40.x は両方 `false`（実験的扱い）、5.41.0〜5.42.x は Misskey だけ `false` だった。`false` のとき `/media`・`/feed/media` はいずれも **404 ではなく 503** を返す。`/media`（JSON）は body に `{"available": false, "items": [], "has_next": false}` を含める。`/feed/media`（RSS 2.0）は body 形式維持のため空 channel のみを返し（JSON フィールドは付かない）、HTTP ステータスのみで状態を示す。capsicum 等のクライアントは本フラグを参照して「メンテナンス中」表示に切り替える（`pooza/capsicum#606`）。`Retry-After` ヘッダは付与しない（再開タイミングが運用判断ベースで見積もり不能なため、クライアントは `/about` を polling して features を見る）。「機能未提供」(404) と「現在 OFF」(503) の区別が目的。

**`features.program_editable`**: 番組表エディタ（`/admin/program/entry/*` 5 ルート）の書き込み API が現在利用可能か。`livecure?` が `true`（番組表機能対応 controller）かつ `/program/auto_update` が `false`（自動更新無効）のときのみ `true`（#4272）。`true` でも管理者権限が必要なのは従来通り。`false` のとき書き込み 5 ルートは 409 Conflict（メッセージ「自動更新が有効のため、編集できません。」）を返す。WebUI 側は本フラグを見て編集ボタン類を非表示・案内表示に切り替える。`livecure?` 自体が `false` のサーバーでは番組表機能が無いので常に `false`。⚠ **`true` でも 409 は起こりうる**（5.33.0〜 / #4534 の書き込みロック競合）。**本フラグと 409 を「編集不可」として同一視しないこと**——ロック競合の 409 は一過性で、再試行すれば通る。5.38.0〜 は 409 の `code` で区別できる（`auto_update` / `locked`、#4579）。

**`features.nowplaying_resolver`**: ナウプレ enrich プロキシ（`POST /nowplaying/resolve`）の利用可否（#4382）。iTunes Search API が資格情報不要で常時利用可能なため恒常的に `true`。capsicum はこのフラグを見てナウプレ投稿時に URL 補完（enrich）を試みるか判定する。enrich なしでもクライアント整形のみで投稿は成立するため、フラグが無い旧サーバーでも degrade して動作する。プロバイダ既定は `/nowplaying/resolve/default_provider`（既定 `apple_music`）。

**`features.announcement_push`**: お知らせ push 配信機能（capsicum-relay へのお知らせ通知連動）の現在のオン/オフ状態。`config/local.yaml` の `/features/announcement_push` で設定する（既定 `false`）。capsicum 側は本フラグを参照して「お知らせ通知を受け取る」設定 UI を有効化するか判定する（#4354、capsicum-relay#14）。フラグが `false` のサーバーで `GET /announcement/list`（下記）は引き続き応答するが、capsicum-relay 側の push 配信パイプラインが組まれていない。

**`features.media_update`**: 投稿済みメディアの ALT 編集（`PUT /api/:version/statuses/:id` に `X-Mulukhiya-Purpose: media_update` を添えて送る経路）が、**この構成で実際に通るか**（#4636）。capsicum は本フラグで ALT 編集の導線を出し分ける（pooza/capsicum#999）。

⚠ **モロヘイヤの版番号では判定できない。**前提が 2 つあり、どちらもサーバーごとに変わる:

1. **nginx の経路**（`$status_put_backend` map が Purpose を含む 3 要素キーへ是正済みか・#4474）。モロヘイヤからは観測できないため、`config/local.yaml` の `/mastodon/capabilities/media_update` による**明示的な opt-in** として受ける。**既定は `false`**（未是正のサーバーが実在する＝ pooza/chubo2#188）
2. **刺している ginseng-fediverse の版**。1.8.29 までは `update_status` だけが `create_headers` を通しておらず、モロヘイヤ自身の上流 PUT が `X-Mulukhiya` を名乗らないため、1. が是正済みでも map のキーが `PUT::` に落ちて **405** になる（#4621、pooza/ginseng-fediverse#254 で是正・1.8.30）

⚠ **「分からない」は false 側へ倒す。**フラグが欠落しているバージョン・Misskey・opt-in なし・古い gem のいずれも `false`。壊れる側の代償が「投稿から添付が全部外れ CW も消える」（#4589）なので、判定できない構成では導線を出させない。

🔴 **`capabilities.media_update` を導線の判定に使わないこと**（#4656）。`config.capabilities` は
`/{controller}/capabilities` を**そのまま出しているだけ**（`sub_hash` の素通し）で、
⚠ **`local.yaml` で `true` にすれば、刺している ginseng-fediverse が 1.8.29 でも
`capabilities.media_update: true` が出る**。一方 `features.media_update` は gem の版も見る。

| キー | 意味 | 導線の判定に使えるか |
|------|------|--------------------|
| `capabilities.media_update` | **運用者が opt-in したか**（設定の生値） | ❌ 使えない |
| `features.media_update` | **この構成で実際に通るか**（opt-in ＋ gem の版） | ✅ こちらを見る |

#### GET /mulukhiya/api/emoji/palettes

認証済みユーザーの Misskey 絵文字パレットを取得する。

- **認証**: 必要（Bearer トークン）
- **Misskey 専用**: Mastodon 環境では 404 を返す

Misskey の `registry_item` テーブルから Web UI が保存したパレットデータを直接取得する。Misskey API の `i/registry/get` はドメイン分離の制約があるため、DB 経由で提供する。

**レスポンス例:**

```json
{
  "palettes": [
    {
      "id": "xxx",
      "name": "よく使う",
      "emojis": [":emoji1:", ":emoji2:", "👍", "❤️"]
    }
  ],
  "palette_for_reaction": "xxx",
  "palette_for_main": "yyy"
}
```

**`palettes`**: パレット定義の配列。各要素は `id`（パレットID）、`name`（表示名）、`emojis`（絵文字ショートコードまたは Unicode 絵文字の配列）を含む。パレットが未作成の場合は空配列。

**`palette_for_reaction`**: リアクション用に設定されたパレットの ID。未設定時は `null`。

**`palette_for_main`**: メイン用に設定されたパレットの ID。未設定時は `null`。

関連: `pooza/capsicum#253`

#### POST /mulukhiya/api/sw/register

Web Push 通知用 Service Worker サブスクリプションを登録する。Misskey 本家は [GHSA-7pxq-6xx9-xpgm](https://github.com/misskey-dev/misskey/security/advisories/GHSA-7pxq-6xx9-xpgm) で `/api/sw/register` に `secure: true` を適用しており、MiAuth / OAuth 由来のトークンからは登録できない。モロヘイヤ経由で境界を張り直すプロキシ API として提供する。

- **認証**: 必要（Bearer トークン）
- **スコープ**: `write:account` を持つトークンのみ許可（持たない場合 403）
- **Misskey 専用**: Mastodon 環境では 404 を返す

**リクエスト**:

```json
{
  "endpoint": "https://relay.example.com/push/xxxxx",
  "auth": "<base64url, 16 バイト>",
  "publickey": "<base64url, P-256 公開鍵 65 バイト>",
  "sendReadMessage": false
}
```

**レスポンス例**:

```json
{
  "state": "subscribed",
  "userId": "9abc012345",
  "endpoint": "https://relay.example.com/push/xxxxx",
  "sendReadMessage": false
}
```

- `state`: `subscribed`（新規登録）または `already-subscribed`（既存サブスクリプションあり）
- 既存判定は `userId` / `endpoint` / `auth` / `publickey` の 4 要素で行う。同一サブスクリプションへの再登録で `sendReadMessage` だけ異なる場合は既存行を UPDATE して `already-subscribed` を返す（冪等性を担保）
- 登録時は Misskey Redis（`/misskey/redis/dsn`）の `{prefix}:kvcache:userSwSubscriptions:v2:{userId}`（Misskey 2026.12.1 以降）と `{prefix}:kvcache:userSwSubscriptions:{userId}`（2026.12.0 まで）の両方を無効化する。`prefix` は `/misskey/redis/prefix` の明示値が優先、未設定なら `/misskey/url` のホスト名が使われる（Misskey 本家の既定挙動に合わせる）
- **レート制限**: ユーザー単位で `/misskey/sw_subscription/rate_limit/window`（既定 3600 秒）あたり `/misskey/sw_subscription/rate_limit/max`（既定 30 回）を超えた登録要求は `429 Too Many Requests` を返す
- **ホスト allowlist**: `/misskey/sw_subscription/allowed_hosts` に許可ホストを設定すると、リスト外の `endpoint` ホストは 422 で拒否する。既定は空配列＝制限なし。capsicum 等の特定リレーサーバーに固定する運用で SSRF 攻撃面を限定できる

**クライアント側の要件**:

- MiAuth / OAuth で `write:account` スコープを事前にリクエストしておく必要がある
- `endpoint` は capsicum-relay 等の Web Push リレーサーバー URL を指定する

関連: `pooza/capsicum#355`, `pooza/mulukhiya-toot-proxy#4254`

#### POST /mulukhiya/api/sw/unregister

Web Push サブスクリプションを解除する。

- **認証**: 必要（Bearer トークン）
- **スコープ**: `write:account`
- **Misskey 専用**: Mastodon 環境では 404 を返す

**リクエスト**: `/sw/register` と同じ 4 フィールド。

**レスポンス例**:

```json
{"state": "unsubscribed"}
```

- `state`: `unsubscribed`（削除成功）または `not-subscribed`（該当行なし）

関連: `pooza/capsicum#355`, `pooza/mulukhiya-toot-proxy#4254`

#### GET /mulukhiya/api/health

サービスの稼働状況を取得する。

- **認証**: 不要
- **パラメータ**: なし
- **HTTP ステータス**: 全サービス正常／警告のみなら 200、いずれかに `NG` があれば 503

**コンポーネントの `status` 値**:

| 値 | 意味 |
| --- | --- |
| `OK` | 正常 |
| `WARN` | 一時的な遅延・詰まり（例: アプリ側プール枯渇、pgbouncer のクライアント数が上限に近い）。サービス自体は継続稼働 |
| `NG` | 本当の障害。該当サービスがダウンしている可能性 |

**レスポンス例**:

```json
{
  "redis": {"status": "OK"},
  "sidekiq": {"status": "OK"},
  "streaming": {"status": "OK"},
  "postgres": {
    "status": "OK",
    "pool": {"max": 10, "allocated": 1, "waiting": 0},
    "pgbouncer": {
      "database": "mastodon",
      "cl_active": 12, "cl_waiting": 0, "maxwait": 0,
      "sv_active": 0, "sv_idle": 1,
      "clients_used": 12, "clients_max": 500,
      "total_wait_time_us": 29082533
    }
  },
  "ruby": {"version": "4.0.6", "yjit_available": true, "yjit_enabled": true, "status": "OK"},
  "status": 200
}
```

**`postgres.pool` は接続プールの使用状況** (5.34.0〜、#4614)。`#4351` Gate 2 の overlay flip を
戻すかどうかの信号として使う。

| キー | 意味 |
|------|------|
| `max` | プールの上限接続数 |
| `allocated` | 確保済みの接続数。⚠ **`max` に張り付いていても正常**（作った接続を使い回す設計） |
| `waiting` | 接続の空きを待っているスレッド数。**これが本命の指標で、0 を超えたらプールが要求に足りていない** |

⚠ **この値は Puma プロセスローカル**（#4618）。**1 プロセスの `waiting` が 0 でも全体が健全とは
限らない**ので、共有資源のほうは `postgres.pgbouncer` を見る。

**`postgres.pgbouncer` は pgbouncer の待ち行列** (5.36.0〜、#4618)。⚠⚠ **`pool` と違い、
Mastodon 本体・モロヘイヤの Puma・Sidekiq を合算した値**で、`#4351` Gate 2 の overlay flip を
戻すかどうかの信号としては**こちらが本命**。重い SQL を流す `MediaCatalogUpdateWorker` は
別プロセス＝別プールなので、`pool` には出ない。

| キー | 意味 |
|------|------|
| `database` | 引き当てたプール（アプリの DSN と同じ database / user の行） |
| `cl_active` | サーバー接続を持っているクライアント数 |
| `cl_waiting` | **サーバー接続を待っているクライアント数。これが本命** |
| `maxwait` | **いまキューの先頭に居るクライアント**が待った秒数 |
| `sv_active` / `sv_idle` | 使用中／待機中のサーバー接続数 |
| `clients_used` | **箱全体**のクライアント数（全プール合計）。⚠ 5.39.0〜 **観測自身の admin コンソール接続 1 本を引いた値**（#4695） |
| `clients_max` | `max_client_conn`。⚠ **2026-08-02 の gomander も 2026-08-08 の shallu も、枯れたのはプールごとの待ちではなくここ** |
| `total_wait_time_us` | 起動からの**累計**待ち時間（マイクロ秒・単調増加）。`SHOW STATS` の `total_wait_time` |

⚠⚠ **`cl_waiting` と `maxwait` は「いまキューに居る人」の値でしかない。**pgbouncer は `maxwait` を
"How long the first (oldest) client in the queue has waited" と定義しており、
**キューが捌けば両方 0 に戻る**。⚠ **スクレイプの合間に起きて終わった詰まりは、この 2 つには残らない。**

🎯 **有限のスパイクを拾いたいなら `total_wait_time_us` の差分を取る。**単調増加のカウンタなので、
**前回のスクレイプとの差が 0 より大きければ、その間に待ちが発生した**と分かる。#4639 の flip の
前後を比べるならこちら。⚠ **pgbouncer を再起動すると 0 に戻る**ので、負の差分は「再起動した」と読むこと。

🔴 **`pgbouncer` は無いことのほうが多い。**⚠ **欠けていても異常ではない。**

| 状況 | `pgbouncer` |
|------|-------------|
| DSN が 5432（pgbouncer を経由していない） | ⚠ **キーごと無い**（本番では vulcan がこれ） |
| `/postgres/pgbouncer/enable` が `false` | ⚠ **キーごと無い** |
| admin コンソールへ繋がらない | `{"error": "..."}` のみ。⚠ **`status` は動かない**（下記） |
| プールの行がまだ無い（誰も繋いでいない） | `{"absent": true}` ＋ `database`・`clients_*`・`total_wait_time_us`。⚠ **0 とは違う** |

⚠⚠ **pgbouncer の観測の失敗は `status` を動かさない。**pgbouncer の停止と `max_client_conn` 枯渇は
接続失敗からは区別できず、`status` を倒すと再起動のたびに health が揺れて信号として使えなくなる。
**`pgbouncer.error` があっても `status` は `OK` のまま**なので、監視側はエラーの有無を別に見ること
（上限に達して断られたときだけは `WARN`。下記）。
⚠ ただし `/postgres/pgbouncer/enable` が引けない（設定の破損）場合は握らず、`postgres` が `NG` になる（5.39.0〜、#4695）。

**クライアント数が上限に近づくと `WARN` になる**（5.42.0〜、#4695）。HTTP ステータスは 200 のまま。
管理者への「ヘルスステータス変更」の通知は、`WARN` になったときと戻ったときに飛ぶ（通知には `reason` が添えられる）。
⚠ 割合の境目で揺れている間は、5 分ごとに通知が届く。

| `reason` | 状況 |
|------|------|
| `pgbouncer_clients_high` | `clients_used / clients_max` が `/postgres/pgbouncer/warn/clients_ratio`（既定 0.8）以上 |
| `pgbouncer_clients_exhausted` | 上限に達していて、観測自身が `no more connections allowed` で断られた（`pgbouncer.error` に文言が入る） |
| `pgbouncer_warn_config` | `/postgres/pgbouncer/warn/clients_ratio` が数値として引けない、または範囲の外（0 以下・1 超。5.43.0〜）。どちらも設定の誤り。⚠ `NG` にはしない |

⚠ **観測点は `SELECT 1` の手前**（5.39.0〜、#4695）。`SELECT 1` 自身が待ち行列に並ぶので、後で読むと
自分の前の待ちが捌けた後の値になる。`pool` も同じ理由で手前へ移してあり、⚠ **コールドプールでは
`pool.allocated` が従来より 1 小さく出ることがある**。

🔴 **`pool` も `waiting` も欠けることがある**（#4656）。⚠ **欠落は「正常」でも「異常」でもない**ので、
監視側が直に読むと `nil` を掴む。

| 状況 | `status` | `pool` |
|------|----------|--------|
| DB 未設定（`/postgres/dsn` なし） | `OK`（`skipped: true`） | ⚠ **無い** |
| 接続不能 | `NG` | ⚠ **無い** |
| プール枯渇（`Sequel::PoolTimeout`） | `WARN`（`reason: pool_exhausted`） | 通常はあるが ⚠ **観測に失敗すれば無い** |
| pgbouncer のクライアント数が上限に近い・達した | `WARN`（`reason: pgbouncer_clients_high` ほか） | 通常はあるが ⚠ **観測に失敗すれば無い** |
| **観測だけ失敗**（`SELECT 1` は通る） | 🔴 **`OK`** | ⚠ **無い** |
| `num_waiting` を持たないプール実装 | `OK` | `pool` はあるが ⚠ **`waiting` だけ無い**（`.compact` で落ちる） |

🔴 **`status` が `OK` でも `pool` は欠けうる。**プールの観測は失敗しても health を落とさない
（観測が取れないこと自体を障害にしない設計）ので、⚠ **「`OK` なら `pool` がある」という
前提を置かないこと。**

クライアント・監視は `postgres.pool&.waiting` の形で読み、**欠けていたら「観測できていない」として扱う**こと。

**`streaming` は、自サーバーの名前が引けないだけなら `NG` にしない**（5.41.0〜、#4821）。Mastodon 系では listener の生死に加えて
自サーバーの `/api/v1/streaming/health` を公開名で確かめるが、**名前解決の失敗は再起動しても直らない**。
`status` を倒すと全体が 503 になり、health を再起動の引き金にしている監視（monit など）が、名前が戻るまで再起動を繰り返す。

```json
"streaming": {"status": "OK", "unresolved": true, "error": "Failed to open TCP connection to example.com:443 (getaddrinfo(3): Name does not resolve)"}
```

⚠ **`status` は `OK` のまま**なので、監視側は `unresolved` / `error` の有無を別に見ること（`pgbouncer.error` と同じ扱い）。
⚠ 外すのは名前解決の失敗だけ。listener が居ない・接続拒否・タイムアウト・200 以外の応答は `NG`（＝全体 503）のまま。

**`ruby` は構成乖離の検知用** (#4466)。YJIT は Rust の無い環境ではビルド時に黙って外れ、エラーにならないまま 24〜25% 遅いサーバーが出来上がるため、能力を可視化する。

**既定では `status` が `NG` になることはない**（能力の欠落は障害ではなく、health が 503 になるとサーバーが「停止」扱いになるため）。確実に検知したいサーバーは `/runtime/require_yjit` を `true` にすると、YJIT が有効でない場合に `NG`（＝全体 503）になる。

**WARN を含むレスポンス例**（プール枯渇を検出した場合）:

```json
{
  "redis": {"status": "OK"},
  "sidekiq": {"status": "OK"},
  "streaming": {"status": "OK"},
  "postgres": {
    "status": "WARN", "reason": "pool_exhausted", "error": "...",
    "pool": {"max": 10, "allocated": 10, "waiting": 3},
    "pgbouncer": {
      "database": "mastodon",
      "cl_active": 40, "cl_waiting": 5, "maxwait": 2,
      "sv_active": 20, "sv_idle": 0,
      "clients_used": 45, "clients_max": 500,
      "total_wait_time_us": 31582533
    }
  },
  "status": 200
}
```

#### GET /api/v1/mulukhiya/diag (Mastodon)

#### GET /api/mulukhiya/diag (Misskey)

トークン診断。プロキシ経由でトークンが正しく伝達されているか確認する。

- **認証**: オプショナル（トークンがあれば診断情報に反映）
- **前提条件**: `/diag/enable` が `true` であること（デフォルト `false`、無効時は 404）
- **パラメータ**: なし

**レスポンス例**:

```json
{
  "token_prefix": "abcdefgh",
  "token_length": 43,
  "sns_token_prefix": "abcdefgh",
  "sns_token_length": 43,
  "match": true,
  "thread_id": 12345,
  "timestamp": "2026-01-15T12:34:56.789012+09:00"
}
```

#### POST /mulukhiya/api/account/is_cat

指定したアカウントが猫（isCat）かどうかを問い合わせる。リモートサーバーの ActivityPub actor を取得し、`isCat` フィールドを返す。

- **認証**: 必須
- **パラメータ**:

| 名前    | 型       | 必須 | 説明 |
|---------|----------|------|------|
| `accts` | string[] | 必須 | `user@host` 形式のアカウント識別子の配列（1〜50件） |

**リクエスト例**:

```json
{
  "accts": ["pooza@misskey.delmulin.com", "user@mastodon.example.com"]
}
```

⚠ トークンは `Authorization: Bearer ...` ヘッダで送る。本文の `token` は読まない

**レスポンス例**:

```json
{
  "pooza@misskey.delmulin.com": true,
  "user@mastodon.example.com": null
}
```

| 値 | 意味 |
|---------|------|
| `true`  | isCat が有効 |
| `false` | isCat が無効（明示的に `false`） |
| `null`  | actor の取得に失敗、または isCat フィールドが存在しない |

**備考**:

- 結果は Redis にキャッシュされる（TTL は `/account/is_cat/cache/ttl` で設定。デフォルト 1 時間）
- actor の取得に失敗した acct も `null` としてキャッシュする（TTL は `/account/is_cat/cache/failure_ttl`。デフォルト 10 分・#4677）。応答しないサーバーの acct で毎回待たされないため
- リモートサーバーへの WebFinger + actor GET を行うため、初回問い合わせはレスポンスが遅延する場合がある。1 件の取得（WebFinger ＋ actor）全体を `/account/is_cat/timeout` 秒（デフォルト 4 秒）で諦め、再送しない
- 複数 acct は並列に問い合わせる
- 関連: `pooza/capsicum#148`

### P2: ユーザー設定・ハンドラー管理

#### GET /mulukhiya/api/config

ユーザー設定を取得する。

- **認証**: 必須（`Authorization: Bearer`）
- **パラメータ**: なし

**レスポンス例**:

```json
{
  "account": {
    "id": "12345",
    "username": "user",
    "display_name": "User Name",
    "acct": "user"
  },
  "config": {
    "handler": {
      "default_tag": {"disable": false},
      "dictionary_tag": {"disable": false}
    }
  },
  "webhook": {"url": "https://..."},
  "token": {"scopes": ["read", "write:statuses"]},
  "visibility_names": ["public", "unlisted", "private", "direct"]
}
```

**⚠ `webhook.url` は nullable。** SNS のトークンを持たないアカウントでは URL を組み立てられないため `null` を返す（#4487 / #4537）。クライアントは `null` を「Webhook 未利用」として扱うこと。

#### POST /mulukhiya/api/config/update

ユーザー設定を変更する。ハンドラーの有効/無効切り替え等。

- **認証**: 必須（`Authorization: Bearer`）
- **リクエストボディ**: ハンドラーコマンド形式のパラメータ

**レスポンス例**:

```json
{
  "config": {
    "handler": {
      "default_tag": {"disable": true}
    }
  }
}
```

#### GET /mulukhiya/api/compose/templates

投稿テンプレート（定形投稿）の一覧を取得する (#4457)。保存先はユーザーごとの設定（モロヘイヤ自身の Redis）で、端末をまたいで共有される。

- **認証**: 必須（`Authorization: Bearer`・per-user）
- **パラメータ**: なし

**レスポンス例**:

```json
{
  "templates": [
    {"id": "1f0c…（UUID）", "name": "定期告知", "body": "本日の配信は…", "cw": null}
  ]
}
```

各テンプレートは `id`（サーバー採番の UUID）/ `name` / `body` / `cw` の4フィールド。`cw` 未設定時は `null`。

#### POST /mulukhiya/api/compose/templates

投稿テンプレートを新規作成する。

- **認証**: 必須（`Authorization: Bearer`・per-user）
- **リクエストパラメータ**:
  - `name`（必須・非空・最大100文字）
  - `body`（必須・空文字許容・最大5000文字）
  - `cw`（任意・最大200文字）
- **上限**: 1ユーザーあたり50件。超過時は 409（`code: template_limit`・再試行は無駄）。
- **ステータス**: 検証エラー 422 / 上限超過・同時更新の競合 409 / 保存の read-back 検証失敗 502。同時更新の競合は `code: locked` と `Retry-After` 付きで、再試行してよい（5.38.0〜 / #4579。「[競合 (409)](#競合-409)」参照）。

**レスポンス例**:

```json
{
  "template": {"id": "1f0c…", "name": "定期告知", "body": "本日の配信は…", "cw": null},
  "templates": [{"id": "1f0c…", "name": "定期告知", "body": "本日の配信は…", "cw": null}]
}
```

#### PUT /mulukhiya/api/compose/templates/:id

既存の投稿テンプレートを全置換で更新する。`:id` はサーバー採番の UUID。

- **認証**: 必須（`Authorization: Bearer`・per-user）
- **リクエストパラメータ**: POST と同一（`name` 必須非空 / `body` 必須空可 / `cw` 任意）。指定フィールドで全置換される。
- **ステータス**: 検証エラー 422 / 該当なし 404 / 同時更新の競合 409（`code: locked`）/ read-back 検証失敗 502。

**レスポンス**: POST と同形（`{template, templates}`）。

#### DELETE /mulukhiya/api/compose/templates/:id

投稿テンプレートを削除する。`:id` はサーバー採番の UUID。

- **認証**: 必須（`Authorization: Bearer`・per-user）
- **パラメータ**: なし
- **ステータス**: 該当なし 404（削除競合で起こりうる想定内）/ 同時更新の競合 409（`code: locked`）/ 削除失敗 502。

**レスポンス**: 削除したテンプレートと残存一覧（`{template, templates}`）。

#### GET /mulukhiya/api/decoration/list

サーバーにあるアバターデコレーション（デコ）の一覧を返す。Misskey の `get-avatar-decorations` の応答をそのまま返す。

- **認証**: 不要（トークンが無ければサーバーの既定のトークンで引く）
- **パラメータ**: なし
- **ステータス**: デコに対応していない SNS（`/{SNS}/capabilities/decoration` が true でない。Misskey 以外）は 404

#### GET /mulukhiya/api/decoration/live

実況のために付けたデコの状態を返す (#4912・5.48.0)。capsicum のデコの画面で「実況中のデコ（番組の終わりに外れます）」と示すためのもの。

- **認証**: 必須（`Authorization: Bearer`・per-user）
- **パラメータ**: なし
- **ステータス**: デコに対応していない SNS は 404

**レスポンス例**（実況中）:

```json
{
  "live": true,
  "id": "9xyz…",
  "name": "実況中 ゴメちゃん",
  "program": "ダイの大冒険",
  "restore_at": "2026-11-22T10:47:00+09:00"
}
```

実況中でなければ `{"live": false}` だけを返す。

- `id` は番組の終わりに外すデコ。⚠ **実況を始めたとき既に同じデコを付けていた人には `id` を返さない**（`live` は true）。利用者のデコなので外さない
- `name`（デコ名）・`program`（番組名）・`restore_at`（外れる予定の時刻）は、分からなければ省く
- 外すのは付けた 1 つだけ。番組の途中で動かしたり足したりしたデコは残る

#### POST /mulukhiya/api/decoration/restore

実況のために付けたデコを、番組の終わりを待たずに外す (#4912)。

- **認証**: 必須（`Authorization: Bearer`・per-user）
- **パラメータ**: なし
- **ステータス**: デコに対応していない SNS、または外すデコが無い（実況中でない）ときは 404
- 外すのは付けた 1 つだけ（`GET /decoration/live` の `id`）。⚠ 利用者が自分で戻したので、**通知は送らない**（5.48.0 から）

**レスポンス**: 外したあとのユーザー設定（`{config}`）。

#### GET /mulukhiya/api/admin/config/audit

`config/local.yaml` の設定監査を実行する。JSON Schema バリデーションエラーと、スキーマに定義されていない不明なキーを検出する。

- **認証**: 管理者
- **パラメータ**: なし

**レスポンス例:**

```json
{
  "errors": [],
  "unknown_keys": ["service.legacy_option", "handler.old_handler.param"]
}
```

**`errors`**: JSON Schema バリデーションエラーの配列。正常な設定では空配列。

**`unknown_keys`**: スキーマに定義されていないキーのドット区切りパス。移行済みの旧設定や、廃止されたハンドラーのパラメータが残っている場合に検出される。不要であれば `local.yaml` から削除を検討する。

#### GET /mulukhiya/api/handler/list

ログイン中の利用者に見せるハンドラーの一覧と、利用者の設定での有効/無効を取得する（#4195）。
管理者向けの `GET /mulukhiya/api/admin/handler/list` と違い、パラメータ（スキーマ・値）は返さない。

- **認証**: ユーザートークン（Bearer）
- **パラメータ**: なし
- サーバー全体で無効なハンドラー（`/handler/{name}/disable: true`）は含めない
- このサーバーでは動かないハンドラー（Spotify が未設定のときの Spotify のナウプレ、リアクションの無いサーバーのリアクションへの返信など）と、通知（`alert`）のハンドラーも含めない（5.47.0）。⚠ 利用者が自分で止めたものは、戻せるように含める
- `toggleable: false` のハンドラーも含める（クライアントは切り替えのスイッチを無効にして表示する）

**レスポンス例**:

```json
[
  {
    "name": "default_tag",
    "label": "デフォルトタグ",
    "description": "投稿にデフォルトのハッシュタグを付与します",
    "toggleable": false,
    "disabled": false
  }
]
```

| フィールド | 型 | 説明 |
|-----------|------|------|
| `name` | string | ハンドラー識別子（underscore 名） |
| `label` | string \| null | 表示用の短い名前（`config/schema/handler/*.yaml` の `label`） |
| `description` | string \| null | 説明文（同 `description`） |
| `toggleable` | boolean | 利用者が切り替えられるか |
| `disabled` | boolean | 利用者の設定（`/handler/{name}/disable`）で無効にしているか。`toggleable: false` のものは利用者の設定が効かないので常に `false`（#4196） |

#### POST /mulukhiya/api/handler/config

ログイン中の利用者の設定で、1 つのハンドラーを有効/無効にする（#4196）。保存先は利用者の設定
（`/handler/{name}/disable`）で、サーバー全体の設定は変えない（そちらは `POST /mulukhiya/api/admin/handler/config`）。

- **認証**: ユーザートークン（Bearer・書き込みのスコープが要る）
- **パラメータ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `handler` | string | 必須 | ハンドラー識別子（underscore 名） |
| `disable` | boolean | 必須 | `true` で無効、`false` で有効。文字列の `"true"` / `"false"` も受け付ける |

**レスポンス例**:

```json
{"name": "default_tag", "disabled": true}
```

**エラー**:

| ステータス | 条件 |
|-----------|------|
| 400 | `handler` が無い |
| 403 | 未認証 |
| 404 | 知らないハンドラー、またはサーバー全体で無効なハンドラー |
| 422 | `toggleable: false` のハンドラー、または `disable` が真偽値でない |

#### GET /mulukhiya/api/admin/handler/list

全ハンドラーの一覧と有効/無効状態を取得する。

- **認証**: 管理者
- **パラメータ**: なし

**レスポンス例**:

```json
[
  {"name": "default_tag", "disable": false},
  {"name": "dictionary_tag", "disable": false},
  {"name": "url_normalize", "disable": false}
]
```

### P3: タグ・フィード・投稿・メディア

#### GET /mulukhiya/api/tagging/favorites

お気に入りタグの一覧を取得する。

- **認証**: オプショナル
- **前提条件**: `/{controller}/data/favorite_tags` が `true`（無効時は 404）
- **パラメータ**: なし

**レスポンス例**:

```json
{
  "precure": {"url": "https://mstdn.example.com/tags/precure", "count": 12},
  "delmulin": {"url": "https://mstdn.example.com/tags/delmulin", "count": 3}
}
```

#### POST /mulukhiya/api/tagging/tag/search

タグ辞書を検索する。

- **認証**: 不要
- **パラメータ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `q` | string | 必須 | 検索クエリ |

**レスポンス例**:

```json
{
  "プリキュア": {
    "regexp": "...",
    "word": "プリキュア",
    "short": false,
    "words": ["プリキュア", "precure"],
    "tags": ["precure"]
  }
}
```

#### GET /mulukhiya/api/word/suggest

読み付き単語サジェスト（劇中ワード補完）。ユーザーが入力したひらがな/カタカナの読みから、辞書登録済みの表層形を引く。IME に変換候補が出ない専門ワード（例: `閃華裂光拳`）を capsicum の投稿サジェスト UI（capsicum#614）から補うための API（#4397）。

`tagging/tag/search` がタグ検索目的で「読み」を返さないのに対し、本 API は読みで引けることが目的。辞書の正本は各サーバー 1 枚のスプレッドシート（GAS が dic.json と pron.json を同一シートから投影）で、モロヘイヤは GAS の出力を Redis に揮発キャッシュするだけ（`PronunciationDictionaryUpdateWorker` が 10 分毎更新）。読み取り専用（DB 書き込みなし）。

- **認証**: 不要
- **前提条件**: `features.word_suggest` が `true`（= `word_suggest/urls` が設定済み）。未設定サーバーは 404
- **パラメータ**（クエリ文字列）:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `q` | string | 必須 | 入力（主にひらがな読み。表層の前方一致も拾う） |
| `limit` | integer | 任意 | 最大件数（既定 20、上限 100） |

- **読み正規化**: ひらがな↔カタカナ・全半角の揺れはモロヘイヤ側で吸収（NFKC + ひらがな→カタカナ）。クライアントは素の読みを渡せばよい。
- **並び順**: 読みの前方一致 → 表層の前方一致 → 読みの部分一致の順、同点は読みが短い順。

**レスポンス例**:

```json
{
  "candidates": [
    { "surface": "愛崎えみる", "reading": "アイサキエミル", "category": "人名" }
  ]
}
```

- `surface`: 挿入する表層形
- `reading`: 並べ替え・ハイライト用（カタカナ）
- `category`: 品詞細分類（人名 / 技名 / 作品名 / 一般 等）。スプレッドシートに列がある場合のみ付く**任意**フィールド。capsicum 側のカテゴリ別ブラウズ用。空欄・未整備のサーバーでは省略される

#### GET /mulukhiya/api/word/all

読み付き単語辞書の**全件取得**（capsicum#687 / #4430）。`word/suggest` が読みごとの都度クエリなのに対し、本 API は辞書を丸ごと返す。capsicum が一度取得してローカルで絞り込むことで、実況の打鍵テンポを損なわず往復ゼロにするための最適化用。`word/suggest` と同じ辞書（`PronunciationDictionary` の Redis キャッシュ）をそのまま投影するだけで、新規データ源・DB 書き込みはない（読み取り専用）。

- **認証**: 不要
- **前提条件**: `features.word_suggest` が `true`（= `word_suggest/urls` が設定済み）。未設定サーバーは 404
- **パラメータ**: なし
- **キャッシュ再検証**: レスポンスに `ETag`（辞書ダイジェスト）を付与する。`If-None-Match` に同じ値を送ると本文を返さず `304 Not Modified` を返す。body 内の `digest` も同値で、ヘッダを使えないクライアントはこちらで更新検知できる
- **cold-cache**: Redis 未充填時（flush / 再起動直後）は `word/suggest` と同じく空の `words` を即返し、`PronunciationDictionaryUpdateWorker` の充填を待つ（同期 fetch でリクエストをブロックしない）

**レスポンス例**:

```json
{
  "words": [
    { "surface": "愛崎えみる", "reading": "アイサキエミル", "category": "人名" },
    { "surface": "閃華裂光拳", "reading": "センカレッコウケン", "category": "技名" }
  ],
  "size": 2,
  "digest": "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08"
}
```

- `words`: 候補の配列。各要素は `word/suggest` の `candidates` と同一の形（`surface` / `reading` / 任意 `category`）
- `size`: `words` の件数
- `digest`: 辞書内容の SHA256。`ETag` と同値。辞書（スプレッドシート）の増減で変わる

#### GET /mulukhiya/api/announcement/list

サーバーのお知らせ一覧を取得する（Redis キャッシュ参照、SNS への問い合わせは発生しない）。capsicum-relay (capsicum-relay#14) のお知らせ push 配信パイプラインから利用する想定で公開している（#4355）。

- **認証**: 不要（公開キャッシュ参照）
- **前提条件**: `controller_class.announcement?` が `true`（未対応サーバー / Misskey で機能無効時は 404）
- **パラメータ**: なし
- **レスポンス**: SNS 種別依存の配列。Mastodon は `content` / `published_at` 等を含む announcement オブジェクト、Misskey は `title` / `text` / `createdAt` 等を含む。capsicum-relay 側で正規化する責務。

キャッシュは `POST /mulukhiya/api/announcement/update`（管理者のみ）または定期 worker (`AnnouncementWorker`) で更新される。Redis 障害時は 500 を返す。

#### GET /mulukhiya/api/feed/list

フィード一覧（ハッシュタグの一覧）を取得する。認証ありの場合はユーザーのフォロー中タグ等も含む。

- **認証**: オプショナル（認証時はユーザー固有のタグも含む）
- **パラメータ**: なし

**レスポンス例**:

```json
[
  {"name": "precure", "url": "https://mstdn.example.com/tags/precure"},
  {"name": "delmulin", "url": "https://mstdn.example.com/tags/delmulin"}
]
```

#### GET /mulukhiya/api/status/list

投稿一覧を取得する。

- **認証**: 必須
- **前提条件**: `/{controller}/data/account_timeline` が `true`（無効時は 404）
- **パラメータ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `page` | integer | 任意 | ページ番号（デフォルト: 1、1以上） |
| `q` | string | 任意 | 検索クエリ |
| `self` | integer | 任意 | 自分の投稿のみ（0: 全て / 1: 自分のみ、デフォルト: 0） |

#### GET /mulukhiya/api/status/{id}

指定した投稿の詳細を取得する。

- **認証**: 必須
- **前提条件**: 自分が編集可能な投稿であること

**レスポンス例**:

```json
{
  "id": "12345",
  "content": "投稿内容",
  "account": {
    "username": "user",
    "display_name": "User Name",
    "acct": "user"
  }
}
```

#### POST /mulukhiya/api/status/tags

投稿のタグを変更して再投稿する。

- **認証**: 必須
- **前提条件**: `/{controller}/capabilities/repost` が `true`（無効時は 404）
- **パラメータ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `id` | string | 必須 | 投稿 ID |
| `tags` | string[] | 必須 | タグの配列 |

- **レスポンス（成功時 200）**: **SNS 本体の投稿 API のレスポンスをそのまま返す。**モロヘイヤ独自のラップは無い。
  したがって**形は SNS 種別で異なる**（#4491）。

| controller | 形 | 新しい投稿の ID |
|---|---|---|
| Mastodon | `POST /api/v1/statuses` と同じ status オブジェクト（トップレベルがそのまま status） | `id` |
| Misskey | `POST /api/notes/create` と同じ `{"createdNote": {...}}` | `createdNote.id` |
| Pleroma 系（Akkoma・5.50.0〜） | Mastodon と同じ | `id` |

  **本文・添付・可視性を含む完全なオブジェクトが返る**ので、クライアントは再取得なしにタイムラインへ反映できる。
  元の投稿は削除済みで、返るのは**新しく作られた投稿**（ID は元と異なる）。

```jsonc
// Mastodon
{"id": "117039311685380513", "created_at": "...", "content": "<p>本文</p><p><a ...>#<span>tag1</span></a></p>",
 "visibility": "direct", "account": {...}, "media_attachments": [], ...}

// Misskey
{"createdNote": {"id": "apiq4gr6k0", "createdAt": "...", "text": "本文\n\n#tag1 #tag2",
                 "tags": ["tag1", "tag2"], "user": {...}, ...}}
```

- **削除と再投稿の順序が SNS で逆**なので、失敗時に残るものが違う。
  - **Mastodon**: 削除 → 投稿。投稿側で失敗すると**元の投稿は消えたまま**になる
  - **Misskey**: 投稿 → 削除。削除側で失敗すると**新旧が両方残る**
  - **Pleroma 系**: Mastodon と同じ（削除 → 投稿）。添付・閲覧注意・書式（`content_type`）を引き継ぐ

- **エラー**:

| 状況 | ステータス | body |
|---|---|---|
| 認証なし・トークン不正 | **403** | `{"error":"Unauthorized"}` |
| **他人の投稿**（ID は存在するが所有者が違う） | **403** | `{"error":"Unauthorized"}` |
| 存在しない ID | **404** | `{"error":"Not Found"}` |
| `/{controller}/capabilities/repost` が false | **404** | 同上 |
| `tags` 未指定・不正 | **422** | `{"errors":{"tags":["空欄です。"]}}` |
| **アンケート付きの投稿**（5.50.0〜・全系統） | **422** | `{"error":"Status with poll cannot be reposted"}` |
| 上流 SNS のエラー | **上流のステータス**（422・400 等） | `{"error":"Bad response NNN"}` |
| Pleroma 系で素の本文（`/source`）が読めない（5.50.0〜） | **502** | `{"error":"internal fetch failed"}` |

  ⚠ **アンケート付きの投稿は消す前に断る（5.50.0）。**投稿し直す body はアンケートを持たないので、
  以前は**アンケートが票ごと消えていた**（Mastodon・Misskey も同じ）。
  ⚠ Pleroma 系は改行の落ちない本文を `/source` から読む。読めないときは消す前に断る（改行の落ちた
  本文で投稿し直さない）。

  ⚠ **所有者違いは 404 ではなく 403。**ルートは先に status を引いてから
  `status.updatable_by?(sns.account)` を見るので、**存在する他人の投稿は「無い」ではなく
  「権限が無い」になる**。クライアントは 404 を「消えた」、403 を「触れない」として扱ってよい。

  ⚠ **5.37.0 (#4520) から 404 も `error` キーを持つ。**5.36.0 以前は Sinatra の `not_found`
  ハンドラがルートの組み立てた body を差し替えていたため、404 だけ
  `{"package":"ginseng-core","class":"Ginseng::NotFoundError","message":"Resource ... not found."}`
  という `error` キーの無い形になっていた。**5.36.0 以前を相手にするクライアントは、
  `error` の有無だけで分岐しないこと。**

#### GET /mulukhiya/api/media

メディアカタログを取得する。

- **認証**: オプショナル（認証時は検索クエリ `q` が使用可能）
- **前提条件**: `/{controller}/data/media_catalog` が `true`（既定値は Mastodon・Misskey とも `true`。Pleroma 系（Akkoma）も 5.47.0 から `true`。5.23.0〜5.40.x は両方 `false`、5.41.0〜5.42.x は Misskey だけ `false`）。無効時は **503** + body `{"available": false, "items": [], "has_next": false}` を返す。クライアントは `/about` の `features.media_catalog` で事前に有効/無効を判定可能（#4343）
- **パラメータ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `page` | integer | 任意 | ページ番号（デフォルト: 1、1以上。`cursor` 指定時は無視される）。上限は `/webui/media/catalog/max_page`（既定 50）で、超えると 422（5.41.0） |
| `cursor` | string | 任意 | カーソル（前回レスポンスの `next_cursor` を指定）。ID の形（Mastodon は数字・Misskey は英数字。5.42.0 からは `<英数字>.<数字>` も）でなければ 422（5.41.0） |
| `q` | string | 任意 | 検索クエリ（認証時のみ有効） |
| `only_person` | integer | 任意 | 人物のみ（0: 全て / 1: 人物のみ、デフォルト: 0） |

- **レスポンス**:

| フィールド | 型 | 説明 |
|-----------|-----|------|
| `items` | array | メディアオブジェクトの配列 |
| `page` | integer | 現在のページ番号 |
| `has_next` | boolean | 次のページが存在するか |
| `next_cursor` | string | 次ページのカーソル（`has_next` が `true` の場合のみ）。⚠ **中身は解釈せず、そのまま `cursor` へ渡すこと。**Misskey では `<ノート ID>.<添付の位置>` の形（5.42.0〜、#4375）。Pleroma 系では `<投稿の FlakeId>.<添付の位置>` の形（5.47.0〜、#4911） |

- **並び**: Mastodon は添付の新しい順。Misskey はノートの新しい順で、1 つのノートの中は添付した順（5.42.0〜、#4375）。Pleroma 系も投稿の新しい順で、1 つの投稿の中は添付した順（5.47.0〜、#4911）。
  ⚠ 5.41.x までの Misskey は、添付が複数あるノートがページの境目に当たると、`cursor` で辿ったときに残りの添付が抜けていた
- **載る範囲（5.41.0 で変更）**: ローカルの**公開**投稿に付いたメディアだけ。未収載（Misskey ではホーム公開）は載らない（5.40.x までは載っていた）。サイレンス・凍結アカウント、ブースト、削除済みは従来どおり載らない
- **閲覧注意・CW の印（5.41.0 で追加）**: 未認証で届く一覧なので、**ぼかすのはクライアントの責任**

| `items[]` のフィールド | 型 | 説明 |
|-----------|-----|------|
| `sensitive` | boolean | 閲覧注意。⚠ **CW つきの投稿のメディアも `true`**。`true` のものは、利用者が操作するまでサムネイル・本体を表示しないこと |
| `status.spoiler_text` | string \| null | CW の文言。無ければ `null` |
| `status.body` | string \| null | 投稿の本文。⚠ **CW つきは `null`**（CW の内側は一覧に出さない） |

- 上限のページ（`max_page`）では `has_next` は `false` になる
- 知らないパラメータは無視される（5.40.x までは内部用の `skip_cache` / `limit` / `rule` が素通しだった）

#### GET /mulukhiya/api/x/post

X（x.com / twitter.com）の投稿の投稿者名と本文を返す（#4980）。X は、認めたボット以外には OGP の無いページを返すので、
SNS のプレビューカードが「X」という題名だけになる。その代わりに、公式の oEmbed から取る。

- **認証**: 必須
- **パラメータ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `url` | string | 必須 | X の投稿の URL（最大 2048 文字）。`/photo/1`・`/i/web/status/...` の形や、クエリの付いたものも受け付ける |

**レスポンス例**:

```json
{
  "url": "https://x.com/jack/status/20",
  "author_name": "jack",
  "author_url": "https://x.com/jack",
  "text": "just setting up my twttr"
}
```

- 取れなかったとき（削除済み・非公開・X の障害・時間切れ）は `{ "url": null }`（404 ではなく 200）
- 混んでいて取りに行かなかったときは `{ "url": null, "retryable": true }`。X へ同時に取りに行くのは 2 件まで（サーバーのプロセスごと）で、超えた分は待たせずにこれを返す。⚠ この結果はキャッシュしないので、クライアントも「取れない投稿」として覚えず、少し置いて呼び直してよい
- X の投稿でない URL は 422

**備考**:

- `text` はプレーンテキスト。改行は `\n`。リンクや画像は `https://t.co/...` などの短縮 URL の文字列のまま残る。本文の無い投稿では空文字列
- `url` は X が返した正規の URL。渡した URL のユーザー名が違っていても、本来の投稿者のものになる
- 画像は取れない（oEmbed に含まれない）
- 結果は Redis に 12 時間キャッシュする（`/service/x/post/cache/ttl`）。X で消された投稿を持ち続けないため、1 日より短くしておく。取れなかった結果も 10 分覚える（`/service/x/post/cache/failure_ttl`）
- 1 件の取得は `/service/x/post/timeout` 秒（デフォルト 4 秒）で諦め、再送しない
- 関連: `pooza/capsicum#1476`

### P4: NowPlaying・Webhook・番組情報

[api-program.md](api-program.md) に分けた。

- [DELETE /mulukhiya/api/status/nowplaying](api-program.md#delete-mulukhiyaapistatusnowplaying)
- [POST /mulukhiya/api/nowplaying/resolve](api-program.md#post-mulukhiyaapinowplayingresolve)
- [POST /mulukhiya/api/nowplaying/resolve-url](api-program.md#post-mulukhiyaapinowplayingresolve-url)
- [Spotify user OAuth（現在再生中の取得）](api-program.md#spotify-user-oauth現在再生中の取得)
- [GET /mulukhiya/api/program](api-program.md#get-mulukhiyaapiprogram)
- [GET /mulukhiya/api/program.ics](api-program.md#get-mulukhiyaapiprogramics)
- [POST /mulukhiya/api/admin/program/entry](api-program.md#post-mulukhiyaapiadminprogramentry)
- [PUT /mulukhiya/api/admin/program/entry/:key](api-program.md#put-mulukhiyaapiadminprogramentrykey)
- [DELETE /mulukhiya/api/admin/program/entry/:key](api-program.md#delete-mulukhiyaapiadminprogramentrykey)
- [POST /mulukhiya/api/admin/program/entry/:key/episode/increment](api-program.md#post-mulukhiyaapiadminprogramentrykeyepisodeincrement)
- [POST /mulukhiya/api/admin/program/entry/:key/next_on/advance](api-program.md#post-mulukhiyaapiadminprogramentrykeynext_onadvance)
- [GET /mulukhiya/api/program/works](api-program.md#get-mulukhiyaapiprogramworks)
- [GET /mulukhiya/api/program/works/:id/episodes](api-program.md#get-mulukhiyaapiprogramworksidepisodes)
- [Webhook](api-program.md#webhook)

### Annict 連携（エピソードブラウザ）

[api-program.md](api-program.md#annict-連携エピソードブラウザ) に分けた。

- [前提条件](api-program.md#前提条件)
- [認証フロー](api-program.md#認証フロー)
- [GET /mulukhiya/api/annict/oauth_uri](api-program.md#get-mulukhiyaapiannictoauth_uri)
- [POST /mulukhiya/api/annict/auth](api-program.md#post-mulukhiyaapiannictauth)
- [POST /mulukhiya/api/annict/record](api-program.md#post-mulukhiyaapiannictrecord)
- [POST /mulukhiya/api/annict/review](api-program.md#post-mulukhiyaapiannictreview)
- [GET /mulukhiya/api/program/works](api-program.md#get-mulukhiyaapiprogramworks-1)
- [GET /mulukhiya/api/program/works/:id/episodes](api-program.md#get-mulukhiyaapiprogramworksidepisodes-1)
- [GET /mulukhiya/api/tagging/dic/annict/episodes](api-program.md#get-mulukhiyaapitaggingdicannictepisodes)

### 認証（OAuth）

#### POST /mulukhiya/api/mastodon/auth

Mastodon の OAuth 認可コードをアクセストークンに交換する。

- **認証**: 不要
- **前提条件**: コントローラが Mastodon タイプであること
- **パラメータ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `code` | string | 必須 | 認可コード（空欄不可） |
| `type` | string | 任意 | 認証タイプ |

**レスポンス例**:

```json
{
  "access_token": "...",
  "access_token_crypt": "...(暗号化済みトークン)...",
  "token_type": "Bearer",
  "scope": "read write:statuses write:media"
}
```

#### POST /mulukhiya/api/misskey/auth

Misskey の認可コードをアクセストークンに交換する。

- **認証**: 不要
- **前提条件**: コントローラが Misskey タイプであること
- **パラメータ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `code` | string | 必須 | 認可コード（空欄不可） |
| `type` | string | 任意 | 認証タイプ |

**レスポンス例**:

```json
{
  "accessToken": "...",
  "access_token_crypt": "...(暗号化済みトークン)...",
  "user": {"id": "...", "username": "..."}
}
```
