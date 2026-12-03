module Mulukhiya
  # Akkoma（Pleroma 系）のコントローラ（#4566）。API はほぼ Mastodon 互換なので
  # `MastodonController` を継承し、Pleroma 固有の口（絵文字リアクション）だけを足す。
  # ⚠ 名前は `pleroma`（2026-10-16 ユーザー判断）。gem の `PleromaService` と揃え、
  # Akkoma も `/api/v1/pleroma/*` を保っている。
  class PleromaController < MastodonController
    put '/api/:version/pleroma/statuses/:status_id/reactions/:emoji' do
      verify_token_integrity!
      reporter.response = sns.reaction(params[:status_id], params[:emoji])
      # 上流へ反映した後に流す（Misskey の `/api/notes/reactions/create` と同じ順・#4884）。
      # ⚠ パイプライン（`/handler/pipeline/pleroma/post_reaction`）が無いと、ここで落ちて 500 になる
      # （PR #4844 の Codex P1）。設定から消さない。
      Event.new(:post_reaction, {reporter:, sns:}).dispatch(params)
      @renderer.message = reporter.response.parsed_response
      @renderer.status = reporter.response.code
      return @renderer.to_s
    rescue Ginseng::GatewayError => e
      handle_gateway_error(e)
      return @renderer.to_s
    end

    delete '/api/:version/pleroma/statuses/:status_id/reactions/:emoji' do
      verify_token_integrity!
      reporter.response = sns.delete_reaction(params[:status_id], params[:emoji])
      @renderer.message = reporter.response.parsed_response
      @renderer.status = reporter.response.code
      return @renderer.to_s
    rescue Ginseng::GatewayError => e
      handle_gateway_error(e)
      return @renderer.to_s
    end

    # ALT 編集 (#4945)。⚠ **Akkoma は投稿の編集の `media_attributes` を読まない**（200 を返すが ALT は
    # 変わらない）。先に `PUT /api/v1/media/:id` で添付の説明を書き換え、そのあと投稿を編集すると、
    # 投稿の添付に反映される（dev29・Akkoma 3.20.1・2026-12-03。本文を変えない編集でも反映された）。
    # 編集の body は Mastodon と同じ復元（`restored_body`）を使い、`media_attributes` は送らない。
    def create_media_update_body(params)
      body = restored_body(params[:id])
      update_media_attributes!(params[:media_attributes], body[:media_ids])
      return body
    end

    def create_tag_update_body(params)
      body = super
      attributes = body.delete(:media_attributes)
      update_media_attributes!(attributes, body[:media_ids]) if attributes.present?
      return body
    end

    # ⚠ **その投稿の添付だけを書き換える。**`PUT /api/v1/media/:id` は投稿を問わないので、
    # 別の投稿の添付の id を混ぜられると、投稿の編集と関係なくそちらの説明が変わる。
    # ⚠ 添付を先に書き換えるので、あとの投稿の編集が失敗すると添付の説明だけが変わる。
    # もう一度編集すれば投稿に反映されるので、巻き戻しはしない。
    def update_media_attributes!(attributes, media_ids)
      attributes = attributes.values if attributes.is_a?(Hash)
      media_ids = Array(media_ids).map(&:to_s)
      Array(attributes).each do |attribute|
        attribute = attribute.to_h.deep_symbolize_keys
        id = attribute[:id].to_s
        raise Ginseng::ValidateError, "media #{id} is not attached" unless media_ids.member?(id)
        payload = attribute.slice(:description, :focus).compact
        next if payload.empty?
        sns.update_media(id, payload, {headers: upstream_headers})
      end
    end
  end
end
