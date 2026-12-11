module Mulukhiya
  class MastodonService < Ginseng::Fediverse::MastodonService
    include Package
    include SNSMethods
    include SNSServiceMethods

    # 投稿し直す前に、消した投稿の添付が外れるのを待つ上限と間隔（秒・#4968）。
    ATTACHMENT_RELEASE_TIMEOUT = 5
    ATTACHMENT_RELEASE_INTERVAL = 0.1

    def nodeinfo
      return NodeInfo.instance.data if NodeInfo.instance.cached?
      return super.merge(metadata: {themeColor: theme_color})
    rescue => e
      e.log
      return {}
    end

    alias info nodeinfo

    alias toot post

    def theme_color
      return config['/mastodon/theme/color']
    end

    # 添付のある投稿（`only_media`）。テスト用アカウントの後始末（`clear_attachments`）が使う（#4938）。
    def media_statuses(account_id, params = {})
      uri = create_uri("/api/v1/accounts/#{account_id}/statuses")
      uri.query_values = {only_media: true, limit: params[:limit]}.compact
      return http.get(uri, {headers: create_headers(params[:headers])}).parsed_response.to_a
    end

    def repost(status, body, params = {})
      status = status_class[status] unless status.is_a?(status_class)
      values = status.payload
      body = {status_field.to_sym => body.to_s} unless body.is_a?(Hash)
      body = values.merge(body.deep_symbolize_keys)
      delete_status(status.id, params)
      wait_for_released_attachments(body[attachment_field.to_sym], params)
      response = post(body.compact, params)
      return response
    end

    # 消した投稿の添付が、新しい投稿へ付けられる状態になるまで待つ（#4968）。
    #
    # ⚠ Mastodon は削除の API を返したあと、**添付を投稿から外す処理を Sidekiq（`RemovalWorker`）で
    # 後から行う**。外れるまでの添付は `PostStatusService#validate_media!`（`status_id: nil` の絞り込み）に
    # 見つからず、投稿し直しが 422 になる。削除は済んでいるので、**投稿が消えたまま**になる
    # （2026-12-09 のデルムリン丼で 14 回中 10 回）。後処理は 0.07〜0.25 秒ほどかかり、
    # 削除の直後（17ms 後）の投稿はほぼ確実に追い越していた。
    #
    # `GET /api/v1/media/:id` は投稿から外れた添付しか返さない（外れるまでは 404）ので、それで待つ。
    # 待ちきれなかったときは、そのまま投稿し直す（従来どおりの結果になるだけ）。
    # ⚠ 待ちきれなかったことは warn で 1 行残す。待つ間の 404 は止めている（#4971）ので、
    # 残さないと、投稿し直しが 422 になったときに原因を辿る手がかりが無い。
    def wait_for_released_attachments(ids, params = {})
      ids = Array(ids).compact
      return true if ids.empty?
      deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + attachment_release_timeout
      pending = ids.dup
      loop do
        pending.reject! {|id| attachment_released?(id, params)}
        return true if pending.empty?
        if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
          logger.warn(
            message: 'attachments not released before repost',
            media_ids: pending,
            timeout: attachment_release_timeout,
          )
          return false
        end
        sleep(ATTACHMENT_RELEASE_INTERVAL)
      end
    end

    def attachment_release_timeout
      return ATTACHMENT_RELEASE_TIMEOUT
    end

    # ⚠ 外れるまでの 404 は想定どおりの答えなので、`quiet_statuses` でエラー行を止める（#4971）。
    # 止めないと、待つ間の問い合わせ 1 回ごとに `Bad response 404` の行が出る。
    def attachment_released?(id, params = {})
      http.get("/api/v1/media/#{id}", {
        headers: create_headers(params[:headers]),
        quiet_statuses: [404],
      })
      return true
    rescue Ginseng::GatewayError => e
      return false if e.respond_to?(:source_status) && e.source_status == 404
      # ⚠ 404 以外で待ちを打ち切る。投稿はもう消えているので、ここで例外を上げると投稿し直しまで届かない。
      e.log
      return true
    end

    def delete_scheduled_status(id)
      return http.delete("/api/v1/scheduled_statuses/#{id}", {
        headers: create_headers,
      })
    end

    def search_status_id(status)
      status = status.id if status.is_a?(status_class)
      return super
    end

    def search_attachment_id(attachment)
      attachment = attachment.id if attachment.is_a?(attachment_class)
      return super
    end

    # 自サーバーへの OAuth で使うコントローラ。Pleroma 系は差し替える（#4566）。
    def oauth_controller_class
      return MastodonController
    end

    def oauth_client
      return nil unless scopes = oauth_controller_class.oauth_scopes
      body = {
        client_name: oauth_controller_class.oauth_client_name,
        website: config['/package/url'],
        redirect_uris: oauth_callback_uri,
        scopes: scopes.join(' '),
      }
      unless client = oauth_client_storage[body]
        client = http.post('/api/v1/apps', {body:}).body
        oauth_client_storage[body] = client
      end
      return JSON.parse(client)
    end

    def oauth_uri(browser: nil)
      return oauth_uri_with_pkce(browser:)
    end

    def oauth_authorize_endpoint
      return '/oauth/authorize'
    end

    def oauth_authorize_params
      return nil unless oauth_client
      return {
        client_id: oauth_client['client_id'],
        scope: oauth_controller_class.oauth_scopes.join(' '),
      }
    end

    def oauth_token_request(code, code_verifier:, redirect_uri:)
      return nil unless oauth_client
      return http.post('/oauth/token', {
        headers: {'Content-Type' => 'application/x-www-form-urlencoded'},
        body: {
          'grant_type' => 'authorization_code',
          'code' => code,
          'redirect_uri' => redirect_uri,
          'client_id' => oauth_client['client_id'],
          'client_secret' => oauth_client['client_secret'],
          'code_verifier' => code_verifier,
        },
      })
    end

    def create_headers(headers = {})
      dest = super
      dest.delete_if {|k, _| k.to_s.downcase == 'cookie'}
      return dest
    end
  end
end
