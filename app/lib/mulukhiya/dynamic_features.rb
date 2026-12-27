module Mulukhiya
  # /about レスポンスの features に動的合流させる機能フラグの登録簿 (#4348)。
  #
  # サーバーレベルの静的 features (`/{controller}/features/*` の sub_hash) に対し、
  # 以下の実行時状態を合流させる:
  #   - annict_linked    : リクエストの SNS アカウント単位の Annict 連携状態 (#4338)
  #   - annict_review    : Annict 感想投稿エンドポイント `POST /annict/review` (#4342)
  #                        が稼働可能か (= サーバーが annict? を満たすか)。#4342 未デプロイの
  #                        バージョンではキー自体が無く capsicum は false 判定できる (#4433)。
  #                        capsicum の review 投稿ボタン出し分けに使う (pooza/capsicum#677)
  #   - compose_templates : 投稿テンプレート CRUD `/compose/templates` (#4457) が使えるか。
  #                        サーバー設定を要さず、デプロイされていれば常に利用可能なので
  #                        presence ベース (true 固定)。未デプロイのバージョンではキー自体が
  #                        無く capsicum は false 判定して導線を出さない (pooza/capsicum#767)
  #   - media_catalog    : /{controller}/data 配下の機能フラグ。discovery を features
  #                        に一本化するため合流 (#4343)
  #   - media_update     : ALT 編集 (`PUT /statuses/:id` の media_update purpose) が
  #                        この構成で通るか (#4636)。判定は刺している ginseng-fediverse
  #                        の版で決まり、モロヘイヤの版番号では代用できない。capsicum の
  #                        ALT 編集導線の出し分けに使う (pooza/capsicum#999)
  #   - program_editable : 番組表エディタ (livecure かつ auto_update 無効) で書き込み
  #                        API が利用可能か。WebUI の UI 出し分けに使う (#4272)
  #   - word_suggest     : 読み付き単語サジェスト (#4397)。word_suggest/urls が設定
  #                        されているか。capsicum の UI 出し分けに使う。フラグの正本を
  #                        URL 設定の有無に一本化し二重管理を避ける
  #   - nowplaying_resolver : ナウプレ enrich (#4382)。メタデータ → 共有 URL 解決
  #                        エンドポイントの可否。capsicum が enrich を試みるか判定に使う
  #   - nowplaying_url_resolver : ナウプレ enrich の逆方向 (#4415)。共有 URL → メタ解決
  #                        エンドポイントの可否。capsicum の Share 経路 enrich 判定に使う
  #   - spotify_enabled  : Spotify user OAuth (#4337) がサーバーで有効か。Developer
  #                        Dashboard 登録 + user_oauth_enabled を満たすか。capsicum が
  #                        連携導線を出すか判定に使う
  #   - spotify_linked   : リクエストの SNS アカウント単位の Spotify 連携状態 (#4337)
  #   - user_handler_config : 利用者向けのハンドラーの切り替え (`GET /handler/list` と
  #                        `POST /handler/config`・#4195 / #4196) が使えるか (#4936)。
  #                        サーバー設定を要さないので compose_templates と同じ presence
  #                        ベース (true 固定)。capsicum の切り替え画面の入口の出し分けに
  #                        使う (pooza/capsicum#1398)
  #   - x_post           : X の投稿の投稿者名と本文を返す `GET /x/post` (#4980) が使えるか。
  #                        サーバー設定を要さないので presence ベース (true 固定)。
  #                        capsicum がカードを差し替えるかの判定に使う (pooza/capsicum#1476)
  #
  # 新しい動的フラグを増やす際は REGISTRY に 1 行追加する。
  class DynamicFeatures
    include Package

    REGISTRY = {
      'annict_linked' => ->(sns) {sns.account&.annict_linked? || false},
      'annict_review' => ->(_sns) {Environment.controller_class.annict?},
      'compose_templates' => ->(_sns) {true},
      'media_catalog' => ->(_sns) {Environment.controller_class.media_catalog?},
      'media_update' => ->(_sns) {Environment.controller_class.media_update?},
      'program_editable' => lambda {|_sns|
        Environment.controller_class.livecure? && !Program.instance.auto_update?
      },
      'word_suggest' => ->(_sns) {PronunciationDictionary.new.enabled?},
      'nowplaying_resolver' => ->(_sns) {NowplayingResolver.enabled?},
      'nowplaying_url_resolver' => ->(_sns) {NowplayingUrlResolver.enabled?},
      'spotify_enabled' => ->(_sns) {SpotifyUserService.config?},
      'spotify_linked' => ->(sns) {sns.account&.spotify_linked? || false},
      'user_handler_config' => ->(_sns) {true},
      'x_post' => ->(_sns) {true},
    }.freeze

    def initialize(sns)
      @sns = sns
    end

    def to_h
      return REGISTRY.transform_values {|resolver| resolver.call(@sns)}
    end
  end
end
