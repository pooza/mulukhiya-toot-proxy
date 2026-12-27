# API リファレンス: NowPlaying・Webhook・番組情報・Annict

[api.md](api.md) から分けたもの（2026-12-24）。ベースパス・認証・エラーレスポンスなどの共通仕様は [api.md](api.md#共通仕様) を参照。

## 目次

- [P4: NowPlaying・Webhook・番組情報](#p4-nowplayingwebhook番組情報)
- [Annict 連携（エピソードブラウザ）](#annict-連携エピソードブラウザ)

## P4: NowPlaying・Webhook・番組情報

### DELETE /mulukhiya/api/status/nowplaying

NowPlaying 情報を除去して再投稿する。末尾のタグは付け直す（5.50.0・#4957）。

- **認証**: 必須
- **前提条件**: `/{controller}/capabilities/repost` が `true`（無効時は 404）
- **パラメータ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `id` | string | 必須 | 投稿 ID |

- **レスポンス**: `POST /status/tags` と同じ（SNS 本体の投稿 API のレスポンス）。
- **エラー**: `POST /status/tags` と同じ。アンケート付きの投稿は 422、Pleroma 系で `/source` が読めなければ 502。

### POST /mulukhiya/api/nowplaying/resolve

ナウプレ enrich プロキシ（#4382）。構造化メタデータ（曲名・アーティスト名等）を受け取り、Spotify / iTunes を検索して**共有可能な URL** を解決する。テキスト整形は行わず（整形はクライアント側）、外部 API が返す正規化済みメタデータと URL のみを返す読み取り専用エンドポイント。外部 API 濫用防止のため Bearer 必須。

- **認証**: 必須（Bearer / SNS token）
- **パラメータ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `title` | string | 必須 | 曲名（最大 200 文字） |
| `artist` | string | 任意 | アーティスト名 |
| `album` | string | 任意 | アルバム名 |
| `source_app_name` | string | 任意 | 再生中アプリ名（`Spotify` / `Apple Music` 等）。プロバイダ優先のヒント |
| `prefer` | string | 任意 | `apple_music` \| `spotify`。クライアントのユーザートグル値 |

- **プロバイダ優先順位（3 段連鎖）**: ① 明示 `prefer` → ② `source_app_name` ヒント → ③ サーバー既定 `/nowplaying/resolve/default_provider`（既定値 `apple_music`）。優先側でヒットしなければもう一方のプロバイダへフォールバックして URL を返す。
- **曲名の照合（5.49.0〜 / #4832）**: 各プロバイダの検索の先頭の曲の曲名が、`title` と合わなければ「ヒットなし」として扱う（次のプロバイダへ進む）。配信に無い曲で、無関係な曲の URL とジャケットを返さないため。表記ゆれ（全角 / 半角・大文字小文字・空白と記号・括弧の feat. やリマスター表記・「 - 」以降の副題）は落としてから、どちらかがもう一方を含めば合うとみなす。⚠ 曲名が別の文字で書かれている当たり（ローマ字とカナなど）は返らなくなる
- **レスポンス**:
  - ヒット時: `{ "url": "https://music.apple.com/...", "provider": "apple_music", "normalized": { "title": "...", "artist": "...", "album": "..." }, "artwork_url": "https://.../480x480bb.jpg" }`（`normalized` は外部 API が返した値のみ。欠落要素は省く）
  - ヒットなし: `{ "url": null, "artwork_url": null }`（404 ではなく 200）
  - **`artwork_url`（5.39.0〜 / #4769）**: ジャケット画像の URL。**キーは常に返す**（取れなければ `null`）。
    一辺は `itunes_image` ハンドラの `pixel`（既定 480）に揃える。Apple Music は `artworkUrl100` のサイズ指定を差し替え、
    Spotify は任意サイズを作れないので、アルバム画像のうち `pixel` 以上で最小のもの（無ければ最大のもの）。
    ⚠ 画像の取得・添付・リサイズはしない（URL を返すだけ）。⚠ Mastodon は添付のある投稿にプレビューカードを出さないので、
    ジャケットを添付するとリンク先のカードは出ない
- **設定キー**:
  - `/nowplaying/resolve/default_provider`: 優先指定・ヒントが無いときの既定プロバイダ（`apple_music` / `spotify`、既定 `apple_music`）
- **備考**: Spotify は `/service/spotify` の資格情報が設定済みのときのみ候補。iTunes Search API は資格情報不要のため常時利用可能。capsicum は `features.nowplaying_resolver`（[機能フラグ](api.md#機能フラグ)）で enrich を試みるか判定する。

### POST /mulukhiya/api/nowplaying/resolve-url

ナウプレ enrich プロキシの**逆方向**（#4415）。共有 URL を受け取り、URL からメタデータ（曲名・アーティスト名・アルバム名）を逆引きする。共有（Share）経路は ShareExtension から URL しか受け取らずメタを持たないため、capsicum が in-app と同じ formatter で整形できるようにする。`/nowplaying/resolve`（メタ → URL）と対になる読み取り専用エンドポイント。外部 API 濫用防止のため Bearer 必須。

- **認証**: 必須（Bearer / SNS token）
- **パラメータ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `url` | string | 必須 | 楽曲の共有 URL（`http(s)://` 始まり、最大 2048 文字） |

- **プロバイダ振り分け（host）**: `*.spotify.com` → Spotify、`music.apple.com` / `itunes.apple.com` → iTunes、それ以外 → 解決なし。
- **レスポンス**:
  - 解決時: `{ "url": "https://music.apple.com/...", "provider": "apple_music", "normalized": { "title": "...", "artist": "...", "album": "..." } }`（`normalized` は外部 API が返した値のみ。欠落要素は省く）
  - 解決なし（未対応 host / メタ取得不可）: `{ "url": null }`（404 ではなく 200）
- **備考**: Spotify は `/service/spotify` の資格情報が設定済みのときのみ候補。iTunes は資格情報不要のため常時利用可能。capsicum は `features.nowplaying_url_resolver`（[機能フラグ](api.md#機能フラグ)）で Share 経路 enrich を試みるか判定する。

### Spotify user OAuth（現在再生中の取得）

capsicum が Spotify Web API 経由で「現在再生中」を OS 非依存に取得するための user-level OAuth（#4337 / capsicum #465）。app-level の `SpotifyService`（track 検索・lookup、`/nowplaying/resolve` でも使用）とは別系統で、**Authorization Code Flow** により当該ユーザーの `GET /me/player/currently-playing` を呼ぶ。capsicum に `client_secret` を置かず、モロヘイヤがアクセストークン／リフレッシュトークンを暗号化保管する点は Annict 連携と同方針。アクセストークンは 3600 秒で失効するため、モロヘイヤが失効時・401 時に自動でリフレッシュする（capsicum は意識不要）。

- **前提条件**: `features.spotify_enabled` が `true`（= `/service/spotify/client/{id,secret}` 設定済み **かつ** `/service/spotify/oauth/user_oauth_enabled` が `true`）。Spotify Developer Dashboard 側で Redirect URI と `user-read-currently-playing` スコープの登録が必要。
- **認証フロー（code-post 方式）**:
  1. クライアントが `GET /spotify/oauth_uri` で認可 URL を取得する
  2. クライアントが認可 URL をブラウザで開き、ユーザーが Spotify で認可する
  3. Spotify が Redirect URI（`/service/spotify/oauth/redirect_uri`、capsicum が捕捉できる URL／カスタムスキーム）へ認可コード付きでリダイレクトする
  4. クライアントが捕捉した認可コードを、⚠ **1 で受け取った `state` と一緒に** `POST /spotify/auth` に送信する
  5. 以降クライアントは `GET /spotify/currently_playing` で現在再生中の URL を取得できる

#### GET /mulukhiya/api/spotify/oauth_uri

Spotify の OAuth 認可 URL を取得する。

- **認証**: ⚠⚠ **必須（Bearer / SNS token）。**5.37.0 (#4414) から。発行する `state` を**呼んだ本人のアカウントに縛る**ため
- **前提条件**: `features.spotify_enabled` が `true`（false 時は 404）
- **パラメータ**: なし
- **レスポンス例**: `{ "oauth_uri": "https://accounts.spotify.com/authorize?client_id=...&response_type=code&redirect_uri=...&scope=user-read-currently-playing&state=..." }`
- **レスポンスヘッダ**: `Cache-Control: no-store`（⚠ `state` は一度きりなので、応答を使い回すと 2 回目以降必ず失敗する）

⚠⚠ **5.37.0 (#4414) から `state` が付く。**クライアントは**この値を保持し、`POST /spotify/auth` へそのまま戻す**必要がある。
⚠ **呼ぶたびに新しい値**が発行され、⚠ **一度使うと消える**（リプレイ不可）。⚠ 有効期間は **600 秒**。

#### POST /mulukhiya/api/spotify/auth

認可コードをアクセストークン＋リフレッシュトークンに交換し、ユーザー設定に暗号化保存する。

- **認証**: 必須（Bearer / SNS token）。ユーザー特定は Authorization ヘッダで行うため、認可コードのみ送ればよい。
- **前提条件**: `features.spotify_enabled` が `true`
- **パラメータ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `code` | string | 必須 | Spotify OAuth 認可コード |
| `state` | string | 必須 | ⚠⚠ **`GET /spotify/oauth_uri` が返した URI の `state`。**5.37.0 (#4414) から必須 |

- **レスポンス**: `{ "config": { ... } }`（更新後のユーザー設定）

⚠ **`state` が欠けている・知らない・使用済み・別アカウントのものなら 403**
（`{"error": "Invalid OAuth state"}`）。契約違反（`state` キー自体が無い）は 422。
⚠⚠ **`state` は発行したアカウントでしか使えない。**`GET /spotify/oauth_uri` を叩いた
トークンと、`POST /spotify/auth` のトークンが同じである必要がある。

⚠⚠ **これは 5.36.0 以前からの破壊的変更で、壊れる箇所は 2 つある。**

| 呼び出し | 5.36.0 以前 | 5.37.0 以降 |
| --- | --- | --- |
| `GET /spotify/oauth_uri` を **Bearer 無し**で叩く | 200 | ⚠ **403** `{"error":"Unauthorized"}` |
| `POST /spotify/auth` に **`state` を付けない** | 200 | ⚠ **422**（`state` キー自体が無い） |

本機能は `features.spotify_enabled` が既定で false（本番 4 台とも `client_id` 未設定で
ルートごと 404）なので**稼働中の利用者はいない**が、capsicum 側の code 捕捉フローに
**Bearer の付与**と **`state` の往復**の両方が要る（申し送りは pooza/capsicum#737。
⚠ #570 はクローズ済み）。

#### GET /mulukhiya/api/spotify/currently_playing

現在再生中トラックの共有 URL を返す。

- **認証**: 必須（SNS アカウントのトークン → モロヘイヤが保持する Spotify トークンに解決）
- **前提条件**: `features.spotify_enabled` が `true` かつ当該ユーザーが連携済み（`features.spotify_linked`）
- **パラメータ**: なし
- **レスポンス**:
  - 再生中: `{ "url": "https://open.spotify.com/track/..." }`
  - 無再生・広告再生中・プライベートセッション・一時停止: `{ "url": null }`（200）
- **エラー**:
  - **403**（`Ginseng::AuthError`）: 未連携、またはリフレッシュトークン失効・revoke（要再連携）
  - **502 Bad Gateway**: Spotify API ダウン・ネットワーク失敗、**およびサーバー側の資格情報設定ミス**（`invalid_client` / `invalid_request` 等）。⚠ **これらは 403 に倒さない。**ユーザーが再連携しても直らないため（#4537）

#### DELETE /mulukhiya/api/spotify/auth

Spotify 連携を解除する（保管トークンを削除）。

- **認証**: 必須（SNS アカウントのトークン）
- **前提条件**: `features.spotify_enabled` が `true`
- **レスポンス**: `{ "config": { ... } }`（更新後のユーザー設定）

#### 設定キー

- `/service/spotify/client/{id,secret}`: Spotify アプリの資格情報（app-level の `SpotifyService` と共用）
- `/service/spotify/oauth/redirect_uri`: Redirect URI（Dashboard 登録値・capsicum の捕捉先と一致させる。既定 `http://127.0.0.1:8888/spotify/callback` = デスクトップ向け loopback）
- `/service/spotify/oauth/scopes`: 要求スコープ（既定 `user-read-currently-playing`）
- `/service/spotify/oauth/user_oauth_enabled`: user OAuth の有効化フラグ（既定 `false`。Dashboard 登録完了後に `true`）

### GET /mulukhiya/api/program

番組情報を取得する。

- **認証**: オプショナル
- **前提条件**: `/program/urls` が設定されていること（未設定時は 404）
- **パラメータ**: なし

#### レスポンス

エントリのキーをキーにしたオブジェクト。値は `var/program.yaml` のフィールドがそのまま載る（`start_time` / `next_on` を含む）。

```json
{
  "34cc5457e423": {
    "series": "名探偵プリキュア！",
    "minutes": 30,
    "episode": 28,
    "subtitle": "謎の怪盗デッチ・アゲイン",
    "air": false,
    "livecure": true,
    "enable": true,
    "annict_work_id": 16745,
    "annict_episode_id": 181735,
    "source_type": "annict",
    "start_time": "08:30",
    "next_on": "2026-08-09",
    "extra_tags": []
  }
}
```

**順序は放送順（`next_on` 昇順 → `start_time` 昇順）**（5.32.0〜 / #4540）。`next_on` を持たない「毎日」枠は末尾へ送る。`next_on` は `YYYY-MM-DD` 固定なので字句比較でそのまま日付順になり、手編集で入った不正値は「値がある」側として日付群の中に字句順で混ざる。同値のときはキーで決める。

JSON オブジェクトは仕様上「順序なし」だが、キーは SHA256 の先頭 12 桁固定で JS の配列インデックス（2³²-1 以下）にならないため、`JSON.parse` を通しても挿入順が保たれる。

#### 設定キー

- `/program/urls`: マルチサーバー共有用に外部 URL から番組表を pull するエンドポイント一覧（未設定時は無効）
- `/program/auto_update`: `true` (既定) の場合 `ProgramUpdateWorker` が 1 分ごとに `/program/urls` から pull して YAML を上書きする。**番組表エディタを使うサーバーでは `false` に設定して上書きを防ぐ**こと

### GET /mulukhiya/api/program.ics

番組表を iCalendar (.ics) 形式で出力する（#4287）。tomato-shrieker の `IcalendarSource` から購読される想定。

- **認証**: 不要（公開）
- **前提条件**: `livecure?` が `true` の controller のみ（未対応サーバーでは 404）
- **パラメータ**: なし
- **Content-Type**: `text/calendar; charset=UTF-8`
- **対象エントリ**: `enable: true` かつ妥当な `start_time`（`HH:MM`）を持つもののみ。それ以外（無効・時刻未設定・書式不正）はスキップ。`air`（エア番組）は抽出条件に含めない
- **VEVENT マッピング**:
  - `SUMMARY`: `{作品名} {話数}{話数表記} {サブタイトル}`（存在する要素のみ空白連結）
  - `DTSTART`: 次回発生（下表）。出力は UTC（末尾 `Z`）
  - `DTEND`: `DTSTART + minutes`（`minutes` 未設定時は 30 分）
  - `UID`: `program-{key}@mulukhiya`（エントリ単位で安定。購読のたびに次回放送へ更新される）
  - `DESCRIPTION`: `description` フィールド（5.32.0〜 / #4541）。未設定なら `extra_tags` をハッシュタグ行（`#タグ1 #タグ2`）として出力し、それも無ければ `DESCRIPTION` 自体を出さない。**ハッシュタグ化は `String#to_hashtag` を通す**（`#` を素で前置しない）。約物の扱いは Mastodon（`_` `·` `・` ZWNJ 以外を削除）と Misskey（無加工）で割れるため、素のままだと両系で別のタグに落ちる。`to_hashtag` は非英数字を一律 `_` へ寄せるので、双方が無変換で通す形になる（`名探偵プリキュア！` → `#名探偵プリキュア`、`プリキュア・オールスターズ` → `#プリキュア_オールスターズ`）。正規化すると空になる値（記号だけのタグ）は落とす。`description` があるときはハッシュタグを混ぜず**完全に置き換える**。プレーンテキストのみ（改行・カンマのエスケープと 75 オクテット折り返しは `icalendar` gem が処理する）。作品名・話数・日時は `SUMMARY` と `DTSTART`/`DTEND` にあるので重複させない（購読側がそれらを本文の前に出すため）
- **VEVENT の順序**: `GET /mulukhiya/api/program` と同じ放送順（`next_on` 昇順 → `start_time` 昇順、5.32.0〜 / #4540）。購読側の挙動には影響しないが、目視でのデバッグのために揃えている

**次回発生の決まり方**（`next_on` = 次回放送日、#4373）:

| `next_on` | `DTSTART` | 用途 |
|---|---|---|
| 未設定（空欄） | 今日の `start_time`。終了時刻を過ぎていれば翌日 | デイリー枠（毎晩の実況など） |
| 日付あり | その日の `start_time`。**終了時刻を過ぎたら VEVENT を出力しない** | ウィークリー枠・不定枠 |
| **不正な値** | **VEVENT を出力しない** | `2026-02-31`・`2026/08/08` 等。毎日扱いへは倒さない |

放送中（開始済みかつ終了前）は当日のイベントを残す。放送開始分ちょうどに取得しても当日イベントが欠落せず、通知を取り逃さないため（#4287）。

`next_on` が過ぎたエントリは**黙って出力から消える**（翌日へ送らない）。日付を進めるのは日付 ＋ ボタン（`POST .../next_on/advance`。番組表エディタの一覧で次回放送日欄にある ＋ ボタン、5.34.0〜 / #4585）で、番組表エディタは過去日のエントリに警告バッジを出す。**⚠ 進むのは保存値 +1 日**なので、放置した分だけ押すか、日付を直接編集する（エディタは連打を 1 リクエストへ畳んで送る）。

**不正な値も同じく出力しない**（fail-closed）。書き込み API は contract が弾くので、これに該当するのは `var/program.yaml` の手編集と外部データソース由来のもの。毎日扱いへ倒すと「日付を間違えた」が「古い話数で毎日鳴る」に化けるため、黙るほうを選んでいる。番組表エディタは過去日とは別の**不正バッジ**（橙）で出す。

- **⚠ 繰り返し（`RRULE`）は出力しない。** 話数は動的値で未来分が確定せず、先々までイベントを出しても中身を埋められないため。**Google カレンダー等への購読リマインダー用途は非対応**（取得ラグに加え、話数を載せられない）。用途は tomato-shrieker のような高頻度ポーリングによる直前/開始通知に限定される

### POST /mulukhiya/api/admin/program/entry

番組表エントリを追加する。

- **認証**: 必要（管理者のみ）
- **前提条件**: `livecure?` が `true` の controller のみ（未対応サーバーでは 404）
- **リクエストボディ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `key` | string | 任意 | エントリ識別子（既存と重複不可）。**英数字・`_`・`-` のみ、64 文字以下**。省略時はサーバーが内容ハッシュ + ランダム要素から 12 桁の一意キーを自動生成 |
| `series` | string | 必須 | 作品名。**200 文字以下、空文字不可** |
| `episode` | integer | 任意 | 話数 |
| `episode_suffix` | string | 任意 | 話数表記（既定「話」）。**200 文字以下** |
| `subtitle` | string | 任意 | サブタイトル。**200 文字以下** |
| `minutes` | integer | 任意 | 放送時間（分） |
| `start_time` | string | 任意 | 放送開始時刻。24 時間制 `HH:MM`（時は先頭 0 省略可、例 `9:00` / `21:00`）。#4287 iCalendar 出力での機械可読な開始時刻として使う。書式違反は 422。**保存時に `HH:MM`（2 桁ゼロ埋め、例 `9:00`→`09:00`）へ正規化される**（#4372） |
| `next_on` | string | 任意 | 次回放送日。`YYYY-MM-DD`。**未設定なら「毎日」扱い**（`program.ics` の項参照）。書式違反・実在しない日付（`2026-02-31` 等）は 422。エディタの日付 ＋ ボタンで 1 日ずつ進む（5.34.0〜 / #4585） |
| `description` | string | 任意 | 説明。`program.ics` の `DESCRIPTION` として配信される（5.32.0〜 / #4541）。実況の準備のための注意書きを想定。**1,000 文字以下**（他の文字列フィールドの 200 文字とは別枠）。⚠ `.ics` は無認証で公開され、tomato-shrieker が通知本文にも載せる |
| `air` | boolean | 任意 | エア番組（実在しない／TV 放送のない番組）フラグ。`true` で「エア番組」タグが付与される |
| `livecure` | boolean | 任意 | 実況対象フラグ |
| `enable` | boolean | 任意 | 有効フラグ |
| `extra_tags` | string[] | 任意 | 追加タグ。**最大 32 個、各要素 64 文字以下の文字列** |
| `annict_work_id` | integer | 任意 | Annict 作品 ID |
| `annict_episode_id` | integer | 任意 | Annict エピソード ID |
| `source_type` | string | 任意 | audit メタデータ（書き込み専用）。エディタが Annict 検索結果を選択した際に `annict` を自動設定する。読み出し箇所はないが、記録経路を後追いするため保持される。**200 文字以下** |
| `source_url` | string | 任意 | audit メタデータ（書き込み専用）。`http(s)://` で始まる URL のみ受け付ける。**200 文字以下** |

上限・書式に反した場合は 422 を返し、`errors` にフィールド名を含むメッセージが入る（例: `シリーズ名が空欄です。`、`キーは英数字・アンダースコア・ハイフンのみ使用できます。`）。

- **`null` 値の扱い**: POST / PUT とも任意フィールドに `null` を渡すと保存前に `compact` で除去され、当該キーはエントリに保存されない。POST では「未設定」として、PUT では「既存キーの削除」（部分更新セマンティクス）として作用する
- **レスポンス**: `{key, entry}` の JSON
- **エラー**: 既存キー重複時は 409 Conflict（5.21.x までは 422 で返していた、5.22.0 から 409）。バリデーション違反は 422。`/program/auto_update: true` のとき (#4272) は 409 Conflict（メッセージ「自動更新が有効のため、編集できません。」）。書き込みが同時に走った場合も 409 Conflict（メッセージ「別の更新が進行中です。少し待って再試行してください。」、5.33.0〜 / #4534）。**こちらは一過性**なので、クライアントは再取得のうえ再試行してよい（ロック TTL は 30 秒）。`/program/auto_update: true` 由来の 409 は**恒久**。両者は `code`（`locked` / `auto_update`）で区別する（5.38.0〜 / #4579。「[競合 (409)](api.md#競合-409)」参照）

### PUT /mulukhiya/api/admin/program/entry/:key

既存番組表エントリを更新する（部分更新）。

- **認証**: 必要（管理者のみ）
- **前提条件**: `livecure?` が `true`
- **パスパラメータ**: `key` (string) - エントリ識別子
- **リクエストボディ**: `POST /admin/program/entry` と同じフィールド。ただし全フィールドが任意（送らなければ既存値を維持）。リクエストボディの `key` は無視される
- **任意キーのクリア**: 任意フィールド（`subtitle` 等）の値に `null` を渡すとそのキーがエントリから削除される
- **`series` の扱い**: 送らなければ既存値を維持。送る場合は空文字 / `null` 不可（既存エントリの `series` をクリアする操作は提供しない。エントリ自体を削除する場合は DELETE を使う）
- **レスポンス**: `{key, entry}`
- **エラー**: 該当エントリなしの場合 404。`/program/auto_update: true` のとき (#4272) は 409 Conflict。書き込みが同時に走った場合も 409 Conflict（メッセージ「別の更新が進行中です。少し待って再試行してください。」、5.33.0〜 / #4534）。**こちらは一過性**なので、クライアントは再取得のうえ再試行してよい（ロック TTL は 30 秒）。`/program/auto_update: true` 由来の 409 は**恒久**。両者は `code`（`locked` / `auto_update`）で区別する（5.38.0〜 / #4579。「[競合 (409)](api.md#競合-409)」参照）

### DELETE /mulukhiya/api/admin/program/entry/:key

番組表エントリを削除する。

- **認証**: 必要（管理者のみ）
- **前提条件**: `livecure?` が `true`
- **パスパラメータ**: `key` (string)
- **レスポンス**: `{key, entry}` (削除した内容を返す)
- **エラー**: 該当エントリなしの場合 404。`/program/auto_update: true` のとき (#4272) は 409 Conflict。書き込みが同時に走った場合も 409 Conflict（メッセージ「別の更新が進行中です。少し待って再試行してください。」、5.33.0〜 / #4534）。**こちらは一過性**なので、クライアントは再取得のうえ再試行してよい（ロック TTL は 30 秒）。`/program/auto_update: true` 由来の 409 は**恒久**。両者は `code`（`locked` / `auto_update`）で区別する（5.38.0〜 / #4579。「[競合 (409)](api.md#競合-409)」参照）

### POST /mulukhiya/api/admin/program/entry/:key/episode/increment

エントリの `episode` を +1 する。`annict_work_id` が設定済みなら Annict
から該当話数のエピソードを自動取得し、`annict_episode_id` と `subtitle`
を更新する。Annict が未設定の場合は `annict_episode_id` のみクリアする（subtitle は手動更新）。

⚠⚠ **5.39.0〜（#4771）: 該当話数が Annict にまだ無いときは +1 しない。**409 Conflict（`code: annict_not_found`）を返し、
話数・サブタイトルとも変えない。放送直後は翌週の回が Annict に未登録のことがあり、以前は話数だけ進んで
サブタイトルを手で補うことになっていた。**時間を置いて送り直せば、話数とサブタイトルが一度に入る。**
⚠ Annict の呼び出しが**失敗した**とき（`failed`）は断らず、今までどおり +1 する（Annict の障害で作業が止まらないように）。

⚠ **`annict_episode_id` がクリアされたまま返るケースは 3 つある。**(1) Annict 未連携、
(2) **5.33.0〜 / #4534**: Annict の解決はロックの外で先に行うため、その間に別の書き込みが割り込むと
「引いた時点の話数・作品 ID」と一致しなくなり、**古い結果を載せずに捨てる**（lost update を防ぐための正しい挙動）、
(3) Annict の呼び出しが失敗した。
⚠ 5.38.x までは「該当話数が Annict に無い」もこの形で返っていたが、5.39.0〜 は上のとおり 409 で断るので返らない。

⚠ **(2) で本エンドポイントを再実行してはいけない。**話数の +1 は
**この呼び出しで既に成功して保存されている**（`annict_applicable?` が閉じるのは Annict メタデータを載せるかどうかだけ）。
再実行すると**話数がもう 1 つ進む**ため、話数を飛ばすことになる。
不足しているのは `annict_episode_id` と `subtitle` だけなので、**`PUT /admin/program/entry/:key` で補う**。
**5.38.0〜（#4579）: レスポンスの `annict` で区別できる。**⚠ **どの値でも話数の +1 は成功して保存されている**ので、
`applied` 以外でも本エンドポイントを再実行しない（足りないメタデータは `PUT` で補う）。

| `annict` | 意味 |
|---|---|
| `applied` | `annict_episode_id` と `subtitle` を載せた |
| `untitled` | 該当話数は Annict にあるが、サブタイトルがまだ無い。`annict_episode_id` だけ載せた（5.39.0〜 / #4771） |
| `unconfigured` | (1) Annict 未連携、または `annict_work_id` が無い |
| `not_found` | (2) 該当話数が Annict に無い。⚠ **5.39.0〜 は返らない**（409 `annict_not_found` で断る・#4771） |
| `failed` | (4) Annict の呼び出しが失敗した（時間を置けば引ける可能性がある） |
| `superseded` | (3) 引いている間に別の書き込みが入ったので載せなかった |

⚠ 5.37.x 以前は `annict` キーが無く、(1)〜(4) をレスポンスから区別できなかった。

- **認証**: 必要（管理者のみ）
- **前提条件**: `livecure?` が `true`
- **パスパラメータ**: `key` (string)
- **`next_on` は動かない**（**5.34.0〜 / #4585**）。⚠ **5.33.0 までは話数と同時に 7 日進んでいた**（#4373）。話数だけ直したいときに日付が巻き込まれるのと、上記 (3) の巻き戻し量が大きくなるのをやめるため、日付は `POST .../next_on/advance` へ分離した
- **レスポンス**: `{key, entry, annict}` (更新後。`annict` は上表・5.38.0〜)
- **エラー**: 該当エントリなしの場合 404。`/program/auto_update: true` のとき (#4272) は 409 Conflict。書き込みが同時に走った場合も 409 Conflict（メッセージ「別の更新が進行中です。少し待って再試行してください。」、5.33.0〜 / #4534）。**こちらは一過性**なので、クライアントは再取得のうえ再試行してよい（ロック TTL は 30 秒）。`/program/auto_update: true` 由来の 409 は**恒久**。両者は `code`（`locked` / `auto_update`）で区別する（5.38.0〜 / #4579。「[競合 (409)](api.md#競合-409)」参照）。該当話数が Annict にまだ無いときも 409（`code: annict_not_found`・5.39.0〜 / #4771）で、**話数は進んでいない**ので時間を置いて再試行してよい

### POST /mulukhiya/api/admin/program/entry/:key/next_on/advance

エントリの `next_on`（次回放送日）だけを進める（**5.34.0〜 / #4585**）。話数・サブタイトルには触らない。

⚠ **既定は +1 日。週次前提の +7 日ではない。**翌日放送であることがあり週次では表現できないのと、
+1 日なら 7 回で翌週も兼ねられるため、粒度の細かいほうへ寄せている。
⚠ **曜日ルール・RRULE は #4373 で却下済み**（fail-open で古い話数のまま毎週誤発火するため）。

- **認証**: 必要（管理者のみ）
- **前提条件**: `livecure?` が `true`
- **パスパラメータ**: `key` (string)
- **リクエストボディ**: `{days}`（任意・既定 `1`）。**1〜366 の整数**。連打を 1 リクエストへ畳んで送るためのもの。⚠ **範囲外・非整数は 422**（`'abc'` を 0 日として黙って成功させない）
- **`next_on` を持たないエントリ（毎日枠）には日付を生やさない**（生やすと毎日枠が単発扱いになりイベントが消える）。エントリはそのまま返る
- **不正な日付が入っているエントリは触らない**（壊れた値を別の壊れた値へ書き換えない）。エントリはそのまま返る
- **レスポンス**: `{key, entry}` (更新後)
- **エラー**: 該当エントリなしの場合 404。`days` が不正な場合 422。`/program/auto_update: true` のとき (#4272) は 409 Conflict。書き込みが同時に走った場合も 409 Conflict（メッセージ「別の更新が進行中です。少し待って再試行してください。」、#4534）。**こちらは一過性**なので、クライアントは再取得のうえ再試行してよい（ロック TTL は 30 秒）。`/program/auto_update: true` 由来の 409 は**恒久**。両者は `code`（`locked` / `auto_update`）で区別する（5.38.0〜 / #4579。「[競合 (409)](api.md#競合-409)」参照）

### GET /mulukhiya/api/program/works

Annict 作品をキーワード検索する。

- **認証**: 必要（SNS のトークン。無ければ 403・#4865）。Annict はユーザーのトークンがあればそれを、なければお知らせボットのトークンを使う（いずれもない場合 403）
- **前提条件**: `/{controller}/features/annict` が `true` かつ Annict OAuth が設定済みであること
- **パラメータ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `q` | string | 任意 | 検索キーワード（スペース区切りで複数指定可）。省略時は `config/application.yaml` の `/annict/works` に設定済みのキーワードで検索 |

**レスポンス例**:

```json
[
  {
    "annictId": 9569,
    "title": "わんだふるぷりきゅあ！",
    "seasonYear": 2024,
    "officialSiteUrl": "https://www.toei-anim.co.jp/tv/precure/",
    "hashtag": "わんだふるぷりきゅあ",
    "hashtag_url": "https://mstdn.example.com/tags/わんだふるぷりきゅあ",
    "command_toot": "/np わんだふるぷりきゅあ！"
  }
]
```

| フィールド | 型 | 説明 |
|-----------|-----|------|
| `annictId` | integer | Annict 作品 ID |
| `title` | string | 作品タイトル |
| `seasonYear` | integer | 放送年 |
| `officialSiteUrl` | string \| null | 公式サイト URL |
| `hashtag` | string | 作品タイトルから生成されたハッシュタグ |
| `hashtag_url` | string | SNS 上のハッシュタグ URL |
| `command_toot` | string | NowPlaying 投稿用コマンド文字列 |
| `viewerStatusState` | string | 視聴ステータス（ユーザーの Annict トークン使用時のみ） |

### GET /mulukhiya/api/program/works/:id/episodes

指定した作品のエピソード一覧を取得する。

- **認証**: 必要（SNS のトークン。無ければ 403・#4865）。Annict はお知らせボットのトークンを使う（未設定の場合 403）
- **前提条件**: `/{controller}/features/annict` が `true` かつ Annict OAuth が設定済みであること
- **注意**: Annict の別トークンは不要（サーバー側のお知らせボットが Annict API にアクセスする）

**パラメータ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `:id` | integer | 必須 | Annict 作品 ID（URL パス） |

**レスポンス例**:

```json
[
  {
    "annictId": 291706,
    "numberText": "第1話",
    "title": "こむぎとまゆ",
    "hashtag": "こむぎとまゆ",
    "hashtag_uri": "https://mstdn.example.com/tags/こむぎとまゆ",
    "url": "https://annict.com/works/9569/episodes/291706",
    "hashtag_url": "https://mstdn.example.com/tags/こむぎとまゆ",
    "command_toot": "/np わんだふるぷりきゅあ！ 第1話「こむぎとまゆ」"
  }
]
```

| フィールド | 型 | 説明 |
|-----------|-----|------|
| `annictId` | integer | Annict エピソード ID |
| `numberText` | string | 話数テキスト（「第1話」等） |
| `title` | string | サブタイトル |
| `hashtag` | string | サブタイトルから生成されたハッシュタグ |
| `hashtag_uri` | string | SNS 上のハッシュタグ URI（内部表現） |
| `url` | string | Annict 上のエピソードページ URL |
| `hashtag_url` | string | SNS 上のハッシュタグ URL |
| `command_toot` | string | NowPlaying 投稿用コマンド文字列（タイトル・話数・サブタイトル含む） |

### Webhook

Webhook エンドポイントは `/mulukhiya/webhook` 配下で提供される。

| エンドポイント | メソッド | 認証 | 説明 |
|---------------|---------|------|------|
| `/mulukhiya/webhook/{digest}` | GET | Webhook 存在確認 | ヘルスチェック |
| `/mulukhiya/webhook/{digest}` | POST | Webhook 検証 | Slack 互換ペイロードを処理 |
| `/mulukhiya/webhook/admin` | POST | HMAC-SHA256 / Misskey Secret | 管理 Webhook（アカウント承認等） |

#### POST /mulukhiya/webhook/{digest}

Slack 互換のペイロードを投稿に変換する。`text` / `blocks` / `attachments` に対応。

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `text` | string | 必須 | 本文。Slack のリンク記法 `<url\|label>` は Markdown リンクへ変換される |
| `spoiler_text` | string | 任意 | CW（`blocks` を使う場合は `header` ブロックが優先） |
| `blocks` | array | 任意 | Slack Block Kit。`header` / `section` / `context` / `rich_text` / `image` を解釈 |
| `attachments` | array | 任意 | Slack legacy attachments。`image_url` / `thumb_url` は添付画像として取り込む。**1 ファイル 32MiB まで**（`/media/download/max_bytes`）。⚠ **超過分は黙って落ちる**——下記 |
| `visibility` | string | 任意 | この投稿の公開範囲（5.34.0〜、#4599） |

🔴 **上限を超えた添付・取得に失敗した添付は、その 1 枚だけが落ちて投稿は成立する**（#4656）。
**応答は 200 と作成済み投稿のオブジェクト**で、投稿そのものは成立している。

- 落ちた添付は syslog に `webhook attachment dropped` として残る（サーバー側からは見える）
- 「1 枚落ちても投稿は通す」という設計自体は意図どおり。**通知が丸ごと消えるより良い**という判断

##### 落ちた添付の返却（5.36.0〜・#4649）

**落ちた添付があるときだけ**、応答に `mulukhiya` キーが足される。

```json
{
  "id": "114514",
  "content": "<p>ほげ</p>",
  "media_attachments": [],

  "mulukhiya": {
    "attachment_errors": [
      {
        "url": "https://example.com/big.png",
        "message": "Too large content"
      }
    ],
    "missing_attachments": 1
  }
}
```

| キー | 型 | 説明 |
|------|-----|------|
| `mulukhiya.attachment_errors[].url` | string | 落ちた添付の `image_url`（送信側が送った URL そのまま）。⚠ **`image_url` を持たない添付では、このキーごと付かない**（5.37.0 / #4694。それ以前は `null` が入りうる） |
| `mulukhiya.attachment_errors[].message` | string | 落ちた理由。⚠ **人間向けの文言で、機械判定用の安定した識別子ではない**。⚠⚠ **5.37.0 (#4694) から、モロヘイヤ内部の例外は `attachment could not be processed` に丸める**（サーバー内の絶対パスや内部ホスト・ポートが混ざっていた）。原文は syslog にだけ残る |
| `mulukhiya.missing_attachments` | integer | **上流へ渡したのに、返ってきた投稿に載っていない添付の本数**。下記 |

⚠ **どちらのキーも、該当が無ければ付かない。**`mulukhiya` キー自体も同様なので、
`response["mulukhiya"]` の有無だけで「全部通った / 何かおかしい」を判定できる。

⚠⚠ **ただし「`mulukhiya` があれば投稿が成立している」とは読まないこと (#4694)。**
`mulukhiya` は**上流の応答が Hash でありさえすれば足される**ので、上流が
`{"error": "Validation failed: ..."}` を返した回（422 等）にもエラー本文と同居する。
**投稿の成否は HTTP ステータスで見ること。**

⚠ **5.36.0 以前には、ハンドラのタイムアウトで落ちた添付が `attachment_errors` にも
syslog にも残らない穴があった**（#4694 の 1・5.37.0 で是正）。⚠⚠ **その回は
`mulukhiya` キー自体が付かないので、送信側は「全部通った」と読む。**
5.36.0 以前を相手にするクライアントは、この経路があることを前提にすること。

🔴 **`missing_attachments` は主に `Idempotency-Key` の再送で出る。**添付の取得に
失敗した投稿を、送信側が**同じ `Idempotency-Key`** で送り直すと、

1. モロヘイヤは画像を取り直してアップロードする（今度は成功する）
2. ⚠⚠ **上流（Mastodon）は初回のキャッシュ済み投稿を返す**ので、**その添付は載っていない**

という形になる。この回の `attachment_errors` は空なので、**それだけを見ると
「全部通った」と読めてしまう**。⚠ **`missing_attachments` が付いていたら、
`Idempotency-Key` を変えて送り直すこと**（同じ鍵では何度送っても結果は変わらない）。

⚠ この再送でアップロードした添付はどの投稿にも付かず残るが、**Mastodon 本体の Vacuum（`Vacuum::MediaAttachmentsVacuum`）が
作成から 1 日で消す**ので、モロヘイヤ側では掃除しない（#4685・2026-10-16 判断）。

⚠ **本数の突き合わせができない場合は付かない**（`missing_attachments` は
「0 本欠けている」ではなく「欠けていない、または判定できない」）。上流の応答が
`media_attachments`（Mastodon）でも `createdNote.files`（Misskey）でもない形のときが該当する。

⚠⚠ **`mulukhiya` 以外のキーは上流の応答そのままで、1 バイトも変えていない。**
未知のキーを無視するクライアントは従来どおり動く。

⚠ **返すのは `url` と `message` だけ。**落ちた添付を丸ごと返すと、Slack legacy attachments の
本文系（`title` / `text` / `pretext` / `footer` / `author_name`）がレスポンスに載ってしまう（#4630）。

⚠ **上流が JSON オブジェクト以外（配列・エラーページの HTML）を返した場合は素通しする**ので、
その形では `mulukhiya` キーは付かない。

⚠⚠ **当座の突き合わせは「`attachments` の件数」ではできない。**モロヘイヤが取り込むのは
**画像 URL の本数**で、`attachments` の要素数とは一致しない。

- 🔴 **1 つの attachment が 2 本になる** — `image_url` と `thumb_url` は**それぞれ別の添付**として取り込まれる
- 🔴 **0 本になる attachment がある** — 本文だけの legacy attachment は正常（画像を持たない）
- 🔴 **`blocks` も数に入る** — `type: image` のブロックが加算される

数えるなら**送った画像 URL の本数**（`blocks[].type == "image"` ＋ 各 attachment の
`image_url` / `thumb_url`）と、**応答の添付配列**を突き合わせること。

⚠⚠ **応答は SNS 本体の投稿 API のものをそのまま返す**（モロヘイヤ独自のラップは無い）ので、
**添付配列の場所が SNS 種別で違う。**

| controller | 添付配列のパス |
|---|---|
| Mastodon | `media_attachments` |
| Misskey | 🔴 **`createdNote.files`**（トップレベルの `files` ではない） |

🔴 **Misskey は `{"createdNote": {...}}` で 1 枚ラップされている。**トップレベルの `files` を
読むと**常に見つからず、「全部落ちた」と誤判定する**。

`visibility` を省略すると、アカウント設定（WebUI「Slack互換webhook」セクション、`/webhook/visibility`）の
既定が使われる。**未知の値も同じくアカウント設定の既定へ倒れる**（エラーにはせず、syslog に
`unknown visibility` を残す）。

⚠ **5.34.0 の途中まで未知の値は `public` へ丸めていた**（#4624 で是正）。`private` に設定した
webhook が綴り誤りや Misskey 語彙（`home` 等）ひとつで公開投稿になるため、**倒す先を最も
公開側から既定へ変更した**。下の表に無い値はすべて「未知」として扱われる。

| 指定 | Mastodon | Misskey |
|------|----------|---------|
| `public` | `public` | `public` |
| `unlisted` | `unlisted` | `home` |
| `private` | `private` | `followers` |
| `direct` | `direct` | `specified` |

⚠⚠ **`direct` は宛先を指定できないので、実質「自分だけ」の投稿になる。**この経路は
Misskey の `visibleUserIds` を一切設定しない（Mastodon 側も宛先なしの `direct` は同じ結果）。
**誰にも届かない投稿が黙って積まれる**ので、通知目的で使わないこと。⚠ 他の `direct` 経路
（投稿結果通知・メンション可視性）は宛先を必ず添えており、**ここだけ非対称**。

⚠ **SNS 側の呼称（`home` / `followers` / `specified`）でも指定できる**が、`public` / `unlisted` /
`private` / `direct` の 4 語は**両系で同じ意味に解決される**ので、こちらを使うほうが移植性が高い。

```json
{
  "text": "告知です",
  "visibility": "public"
}
```

⚠ **`Idempotency-Key` ヘッダも上流へ中継する**（Mastodon のみ、#4598）。Slack 互換ペイロードに
idempotency の概念は無いので、**ボディではなく HTTP ヘッダで指定する**。挙動と TTL の前提は
「[Idempotency-Key ヘッダ](api.md#idempotency-key-ヘッダ)」を参照。

## Annict 連携（エピソードブラウザ）

Annict（アニメ視聴記録サービス）と連携し、作品・エピソードの検索やタグ付けを行う。

capsicum のエピソードブラウザが利用する。

### 前提条件

- `/{controller}/features/annict` が `true` であること（`GET /about` の `config.features.annict` で確認可能）
- `AnnictService.config?` が `true`（`/service/annict/oauth/client/id` と `/service/annict/oauth/client/secret` が設定済み）
- 作品検索（`GET /program/works`）とエピソード取得（`GET /program/works/:id/episodes`）は SNS のトークンが要る（#4865。Annict の API 利用規約 第 6 条＝取得したデータを誰でも取得できる URL に置かない）。作品検索はユーザーの Annict トークンがなくてもお知らせボットのトークンで動作する。エピソード取得（`GET /program/works/:id/episodes`、`GET /tagging/dic/annict/episodes`）はお知らせボットのトークンのみ使用する。ユーザーの Annict OAuth が必要なのは `POST /annict/auth`（トークン取得）と、`GET /program/works` で視聴ステータスを取得する場合のみ

### 認証フロー

1. クライアントが `GET /mulukhiya/api/annict/oauth_uri` で認可 URL を取得する
2. 取得した URL をブラウザで開く
3. ユーザーが Annict 上で認可すると、認可コードが画面に表示される（OOB 方式）
4. クライアントが `POST /mulukhiya/api/annict/auth` に認可コードを送信
4. モロヘイヤがコードをアクセストークンに交換し、ユーザー設定に保存
5. 以降の Annict 関連エンドポイントは保存済みトークンを使用

### GET /mulukhiya/api/annict/oauth_uri

Annict の OAuth 認可 URL を取得する。クライアントはこの URL をブラウザで開き、ユーザーに認可を求める。

- **認証**: 不要
- **前提条件**: `/{controller}/features/annict` が `true`
- **パラメータ**: なし

**レスポンス例**:

```json
{
  "oauth_uri": "https://annict.com/oauth/authorize?client_id=...&response_type=code&redirect_uri=urn:ietf:wg:oauth:2.0:oob&scope=read"
}
```

### POST /mulukhiya/api/annict/auth

Annict の OAuth 認可コードをアクセストークンに交換し、ユーザー設定に保存する。

- **認証**: 必須（SNS アカウントのトークン）
- **前提条件**: `/{controller}/features/annict` が `true`
- **パラメータ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `token` | string | 必須 | SNS アカウントのアクセストークン |
| `code` | string | 必須 | Annict OAuth 認可コード |

**レスポンス例**:

```json
{
  "status": 200,
  "message": {
    "config": {
      "service": {
        "annict": {
          "token": "..."
        }
      }
    }
  }
}
```

### POST /mulukhiya/api/annict/record

Annict にエピソード視聴記録（感想・レーティング）を投稿する。capsicum エピソードブラウザの感想エディタから呼び出すことを想定。

- **認証**: 必須（SNS アカウントのトークン → モロヘイヤが保持する Annict トークンに解決）
- **前提条件**: `/{controller}/features/annict` が `true` かつ、ユーザーが Annict OAuth で **`write` スコープ込みで再認可済み**であること（5.22.0 で `write` をデフォルトスコープに追加。5.21.x までに認可済みのユーザーは再認可が必要）
- **リクエストボディ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `episode_id` | integer | 必須 | Annict エピソード ID（数値 annictId、正の整数）。モロヘイヤ内部で Relay グローバルノード ID に解決してから `createRecord` を呼ぶため、クライアントは数値 ID をそのまま送ればよい |
| `comment` | string | 任意 | 感想テキスト。長さの上限は API レイヤでは設けない（Annict 側のサーバーバリデーションに委ねる） |
| `rating_state` | string | 任意 | レーティング。`GREAT` / `GOOD` / `AVERAGE` / `BAD` のいずれか |

- **レスポンス**: `{record}` の JSON。`record` は Annict GraphQL の `Record` オブジェクト（`id`, `annictId`, `comment`, `ratingState`, `rating`, `createdAt`）
- **エラー**:
  - **422**（`Ginseng::ValidateError`）: リクエストバリデーション失敗（`episode_id` 不正など）、または Annict GraphQL `errors` が検証系（`extensions.code` が `ARGUMENT`/`VALIDATION`/`INVALID`/`UNPROCESSABLE`/`BAD_REQUEST` 系、もしくは message が `invalid`/`validation`/`argument`/`must be` に合致）
  - **403**（`Ginseng::AuthError`、本リポジトリの認証エラーは全て 403 で統一）: Annict 認証未設定、または Annict トークンの `write` スコープ不足・認可失効。Annict が HTTP 401/403 で返す場合・200 + GraphQL `errors`（`unauthorized`/`scope`/`token` 等）で返す場合の双方を 403 に正規化し、capsicum 側に「要（再）連携」を 403 一本で見せる
  - **404**（`Ginseng::NotFoundError`）: `episode_id` に対応する Annict エピソードがグローバルノード ID に解決できなかった（存在しない annictId 等）、または Annict GraphQL `errors` が not-found 系（`extensions.code` が `NOT_FOUND`、もしくは message が `not found`/`does not exist`/`no such` に合致）
  - **409 Conflict**（`Ginseng::ConflictError`）: 同一 `(account, episode_id)` への record 投稿が短時間（既定 30 秒、`/service/annict/record/idempotency/ttl`）に重複した。network blip 等のリトライによる重複 record を抑止する冪等性ロック。5.38.0〜 は本文に `code: duplicate_request` が付く（#4579）。⚠⚠ **待ってからそのまま送り直さないこと。**先の要求が成功していた場合、ロックは TTL まで残るので、TTL 後の送り直しは**二重の記録**になる（5.37.x 以前のこの節は「少し待ってからリトライする」と書いていたが誤り）。先の要求が失敗した場合はロックを即時解放するので、送り直してもそのまま通る。本 409 は期待動作なので個別に Sentry に流さない（info ログのみ）が、同一アカウントが 1 分間に `/service/annict/record/idempotency/alert_threshold` 件（既定 10）に達した場合のみ「リトライループ等の異常」として Sentry alert に昇格する（#4346）
  - **502 Bad Gateway**: 上記いずれにも分類されない Annict GraphQL `errors`（サーバー起因・不明）が返った／期待した構造の応答が得られなかった

**リクエスト例**:

```json
{
  "episode_id": 63162,
  "comment": "本日の朝実況。\n戯れで雪の城を造り始めたトワの元に、たくさんの仲間が集まってきた。",
  "rating_state": "GREAT"
}
```

**レスポンス例**:

```json
{
  "record": {
    "id": "gid://annict/Record/4141053",
    "annictId": 4141053,
    "comment": "本日の朝実況。...",
    "ratingState": "GREAT",
    "rating": null,
    "createdAt": "2026-05-07T12:00:00Z"
  }
}
```

### POST /mulukhiya/api/annict/review

Annict に作品全体の感想（review）を投稿する。劇場版のように episode に分かれていない作品は record の投稿先がなく review でしか感想を残せないため、record API（単話単位）の作品単位ペアとして用意する。capsicum エピソードブラウザの review 画面から呼び出すことを想定（capsicum #592）。

- **認証**: 必須（SNS アカウントのトークン → モロヘイヤが保持する Annict トークンに解決）
- **前提条件**: `/{controller}/features/annict` が `true` かつ、ユーザーが Annict OAuth で **`write` スコープ込みで認可済み**であること（record と同じ）
- **リクエストボディ**:

| 名前 | 型 | 必須 | 説明 |
|------|-----|------|------|
| `work_id` | integer | 必須 | Annict 作品 ID（数値 annictId、正の整数）。モロヘイヤ内部で Relay グローバルノード ID に解決してから `createReview` を呼ぶため、クライアントは数値 ID をそのまま送ればよい |
| `body` | string | 必須 | 感想本文。長さの上限は API レイヤでは設けない（Annict 側のサーバーバリデーションに委ねる） |
| `rating_overall_state` | string | 任意 | 総合レーティング。`GREAT` / `GOOD` / `AVERAGE` / `BAD` のいずれか |
| `rating_animation_state` | string | 任意 | 映像レーティング（同上の enum） |
| `rating_music_state` | string | 任意 | 音楽レーティング（同上の enum） |
| `rating_story_state` | string | 任意 | 物語レーティング（同上の enum） |
| `rating_character_state` | string | 任意 | キャラクターレーティング（同上の enum） |
| `share_twitter` | boolean | 任意 | Annict 連携先（X）への同時共有 |
| `share_facebook` | boolean | 任意 | Annict 連携先（Facebook）への同時共有 |

- **レスポンス**: `{review}` の JSON。`review` は Annict GraphQL の `Review` オブジェクト（`id`, `annictId`, `body`, `ratingOverallState`, `ratingAnimationState`, `ratingMusicState`, `ratingStoryState`, `ratingCharacterState`, `createdAt`）
- **エラー**: record API と同様（403 認証 / 404 work 未解決・not-found 系 / 422 バリデーション / 409 冪等性ロック / 502 不明）。409 の冪等性ロックは同一 `(account, work_id)` 単位で（`code: duplicate_request`・送り直しの扱いは record と同じ）、TTL は `/service/annict/review/idempotency/ttl`（既定 30 秒）、alert しきい値は `/service/annict/review/idempotency/alert_threshold`（既定 10）

**リクエスト例**:

```json
{
  "work_id": 7879,
  "body": "劇場版、文句なしの出来。\nラストの作画が圧巻だった。",
  "rating_overall_state": "GREAT",
  "share_twitter": false
}
```

**レスポンス例**:

```json
{
  "review": {
    "id": "gid://annict/Review/123",
    "annictId": 123,
    "body": "劇場版、文句なしの出来。...",
    "ratingOverallState": "GREAT",
    "ratingAnimationState": null,
    "ratingMusicState": null,
    "ratingStoryState": null,
    "ratingCharacterState": null,
    "createdAt": "2026-06-06T12:00:00Z"
  }
}
```

### GET /mulukhiya/api/program/works

Annict の作品をキーワード検索する。パラメータ・レスポンスの詳細は上記 P4 セクションを参照。

- **認証**: 必要（SNS のトークン。無ければ 403・#4865）。Annict はユーザーのトークンがあればそれを、なければお知らせボットのトークンを使う（いずれもない場合 403）
- **前提条件**: `/{controller}/features/annict` が `true` かつ Annict OAuth が設定済みであること

### GET /mulukhiya/api/program/works/:id/episodes

指定した作品のエピソード一覧を取得する。パラメータ・レスポンスの詳細は上記 P4 セクションを参照。

- **認証**: 必要（SNS のトークン。無ければ 403・#4865）。Annict はお知らせボットのトークンを使う（未設定の場合 403）
- **前提条件**: `/{controller}/features/annict` が `true` かつ Annict OAuth が設定済みであること

### GET /mulukhiya/api/tagging/dic/annict/episodes

お知らせボットが視聴中の全作品のエピソードを辞書形式で取得する。タグ付け補完に使用する。

- **認証**: 必要（鍵。`/service/annict/dictionary/keys` のどれかと一致しなければ 403・#4865。16 文字未満の鍵は設定にあっても無視する）。お知らせボットの Annict トークンが未設定の場合も 403
- **前提条件**: `/{controller}/features/annict` が `true`
- **パラメータ**:
  - `key`（必須）: 配る側が決めた鍵。取りに来る側は、辞書の URL に `?key=` で添える
- ⚠ **辞書を丸ごと誰でも取れる URL に置くのは、Annict の API 利用規約 第 6 条にあたる**（2026-10-26 の Annict 運営者の回答）。
  取得できる相手を、自分のサーバーと姉妹サーバーに絞る。鍵が 1 つも無ければ、誰も取れない。SNS のトークンでは通さない
- **キャッシュ**: 直近の成功結果を Redis に持つ（`/service/annict/dictionary/cache/*`）。
  - `fresh` 秒（既定 600）より新しければ、Annict を引かずにそれを返す
  - Annict の取得に失敗したときは、直近の成功結果を 200 で返す。返せる結果が無いときだけ、上流のエラーをそのまま返す
  - 失敗が続き、返している結果が `alert` 秒（既定 21600）より古くなるとアラートを出す

**レスポンス例**:

```json
{
  "みんなの絆！わんだふる〜！": ["24話"],
  "ふたりのプリキュア": ["23話"],
  "ひろがるスカイ！プリキュア 最終話": []
}
```
