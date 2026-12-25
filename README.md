# mulukhiya-toot-proxy

![release](https://img.shields.io/github/v/release/pooza/mulukhiya-toot-proxy.svg)

各種ActivityPub対応サーバーへの投稿に対して、内容の更新等を行うプロキシ。通称「モロヘイヤ」。
詳細は[wiki](https://github.com/pooza/mulukhiya-toot-proxy/wiki)にて。

## 対応サーバー

- [Mastodon](https://github.com/tootsuite/mastodon)
- [Misskey](https://github.com/syuilo/misskey)
- [Akkoma](https://akkoma.dev/AkkomaGang/akkoma)（5.43.0以降。主な機能がそろうのは5.50.0以降）

開発元の本番サーバーでは使っていないが、リリースごとに検証環境のAkkomaで動作を確認している。注目のタグとアバターデコレーションには対応していない。Akkoma以外のPleroma系サーバーでは動作を確認していない。詳細は[docs/pleroma.md](docs/pleroma.md)を参照。

## ブランチ

| ブランチ | バージョン | 状態 |
| --- | --- | --- |
| `main` | 5.x | 安定版（デフォルト） |
| `develop` | 5.x | 開発 |
| `v4` | 4.x | メンテナンス |

利用者は `main` を使用。開発は `develop` で行い、リリース時に `main` へマージする。

### 4.x系を利用中の場合（旧 master）

```bash
git branch -m master v4
git fetch origin
git branch -u origin/v4 v4
```

### 5.x系に移行する場合（旧 develop）

```bash
git branch -m develop main
git fetch origin
git branch -u origin/main main
```

5.xへの移行には追加の設定変更が必要。[アップグレードガイド](https://github.com/pooza/mulukhiya-toot-proxy/wiki/4.x-%E2%86%92-5.0-%E3%82%A2%E3%83%83%E3%83%97%E3%82%B0%E3%83%AC%E3%83%BC%E3%83%89%E3%82%AC%E3%82%A4%E3%83%89)を参照。

## 導入前提

- Ruby >= 4.0.2
- PostgreSQL（SNS側のDB参照用）
- Redis 7+
- nginx（リバースプロキシ）
- libvips（画像処理）
- ffmpeg（メディア変換）

### OS別パッケージ

#### FreeBSD

```bash
pkg install ruby vips ffmpeg redis postgresql16-client nginx
```

#### RHEL / AlmaLinux / Rocky Linux

```bash
sudo dnf install -y epel-release
sudo dnf install -y --nogpgcheck https://mirrors.rpmfusion.org/free/el/rpmfusion-free-release-$(rpm -E %rhel).noarch.rpm
sudo dnf install -y gcc make redhat-rpm-config vips-devel libidn-devel postgresql-devel ffmpeg redis jemalloc
```

#### Debian / Ubuntu

```bash
sudo apt install gcc make libvips-dev libidn11-dev libpq-dev ffmpeg redis-server nginx
```

## アーキテクチャ

クライアントからの投稿リクエストをインターセプトし、ハンドラパイプラインで加工してからSNS APIに転送する。

```mermaid
sequenceDiagram
    participant C as クライアント
    participant N as nginx
    participant M as mulukhiya
    participant S as SNS

    C->>N: POST /api/v1/statuses
    N->>N: X-Mulukhiya ヘッダ判定
    N->>M: プロキシ転送 (port 3008)
    M->>M: トークン検証
    M->>M: pre_toot ハンドラパイプライン
    Note right of M: 本文加工・タグ追加・URL処理等
    M->>S: 加工済みリクエストを転送
    S-->>M: 投稿結果
    M->>M: アカウント整合性検証
    M->>M: post_toot ハンドラパイプライン
    Note right of M: 通知・転送等
    M-->>N: レスポンス
    N-->>C: レスポンス
```

- nginxがURLパターン（`/api/v1/statuses`, `/api/v1/media` 等）でリクエストをmulukhiyaに振り分け
- **pre_toot**: 投稿前にハンドラが本文・メディアを加工（URL正規化、NowPlaying、タグ付け等）
- **post_toot**: 投稿後にハンドラが後処理を実行（通知送信、PieFed転送等）
- `X-Mulukhiya`ヘッダによるループ防止（mulukhiyaからSNSへの転送時にnginxが直接SNSにルーティング）

### 設計方針

1. **本体改造を最小化する** — モロヘイヤの存在意義は、Mastodon / Misskey 本体へのパッチを増やさずにふるまいを足すこと。本体側の DB スキーマ変更は原則として行わない。パッチが増えるほど upstream 追従の工数と衝突リスクが膨らむ
2. **SNS の状態ストアには SELECT しかしない** — モロヘイヤは SNS の PostgreSQL を直読みするが、書き込まない（SNS の Redis も同様）。スキーマの所有者は SNS 側であり、SNS 自身のマイグレーションが与り知らない書き込みを外から入れると、アップグレード時の整合が壊れる

現時点の例外は Misskey の `sw_subscription` のみ（`/api/sw/register` が重複行を溜め、それを修復する API が存在しないため）。**2 つの方針が衝突した場合は、本体改造のほうを採る** — 本体を触らずに済ませる代償がモロヘイヤ側の非 SELECT では、目的と手段が逆転するため。

詳細は [docs/CLAUDE.md](docs/CLAUDE.md) を参照。

## 機能の概略

投稿本文に対して、

- 各種短縮URLを戻し、本来のリンク先を明らかにする
- 日本語を含んだURLを適切にエンコードし、クリックできるようにする
- Amazonの商品URLからノイズを除去する
- ハッシュタグ `#nowplaying` を含んでいたら、曲情報やサムネイルを挿入
- サーバーのテーマと関係あるワードを含んでいたら、ハッシュタグを追加
- アニメ実況支援。実況中の番組と関連したハッシュタグを追加
- デフォルトハッシュタグを追加

アップロードされたメディアファイルについて、

- 画像ファイルを上限ピクセルまで縮小
- WebPに変換し、ファイルサイズを小さくする
- サーバーが本来受け付けないメディアファイルを変換
- メディアタイプに応じた `#image` `#video` `#audio` 等のタグを本文に挿入

その他、

- webhook（Slack Incoming Webhook下位互換）
- 新規登録者へのウェルカムメッセージ
- ハッシュタグのRSSフィード / カスタムRSSフィード
- お知らせの念押し投稿
- [Annict](https://annict.com/)からの視聴記録取得・投稿
- ブックマーク（Mastodon では「保存」、Misskey では「お気に入り」）した公開投稿の[PieFed](https://join.piefed.social)転送

## セットアップ

```bash
git clone https://github.com/pooza/mulukhiya-toot-proxy.git
cd mulukhiya-toot-proxy
bundle install
cp config/sample/mastodon/local.yaml config/local.yaml  # Misskeyの場合は misskey/、Akkomaの場合は pleroma/
vi config/local.yaml  # SNSのURL、PostgreSQL DSN等を設定
```

- nginx設定: `config/sample/{mastodon,misskey,pleroma}/mulukhiya.nginx`
- サービス起動スクリプト: `config/sample/{ubuntu,rhel,freebsd}/`
- 設定の詳細: [config/sample/README.md](config/sample/README.md)

## ディレクトリ構成

```text
app/lib/mulukhiya/
  controller/     # SNS別コントローラ (Mastodon, Misskey, Pleroma系)
  handler/        # 投稿処理ハンドラ
  service/        # SNS APIクライアント
  listener/       # WebSocket/Streamingリスナー
  model/          # SNS別モデル
  worker/         # Sidekiqワーカー
config/
  application.yaml  # メイン設定
  sample/           # サンプル設定・起動スクリプト
views/              # Slimテンプレート + Vue.js
test/               # テスト
```
