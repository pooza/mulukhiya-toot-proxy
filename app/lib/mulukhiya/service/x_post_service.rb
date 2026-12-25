module Mulukhiya
  # `GET /x/post` の本体 (#4980・pooza/capsicum#1476)。
  #
  # X は、認めたボット以外には OGP の無いページを返すので、プレビューカードが「X」だけになる。
  # User-Agent は装わず、公式の oEmbed（認証・流量の制限なし）から投稿者名と本文を取る。
  # 画像は oEmbed では取れない。
  #
  # ⚠ **失敗も覚える。**タイムラインに出るたびに呼ばれるので、消えた投稿や X の障害で
  # 毎回待たされないようにする。画面の装飾なので再送もしない。
  class XPostService
    include Package

    MAX_BYTES = 256 * 1024

    # 削除済み・非公開の投稿への応答。異常ではないので、エラーとしてログに残さない。
    UNAVAILABLE_STATUSES = [403, 404].freeze

    def initialize(storage: XPostStorage.new, http: nil)
      @storage = storage
      @http = http || create_http
    end

    # 取れなければ `{url: nil}` を返す（`NowplayingUrlResolver#resolve` と同じ形）。
    def resolve(uri)
      uri = XPostURI.parse(uri.to_s)
      return {url: nil} unless id = uri.id
      if cached = @storage.get(id)
        return cached
      end
      if post = fetch(uri)
        @storage.set(id, post)
        return post
      end
      @storage.remember_failure(id)
      return {url: nil}
    end

    private

    # ⚠ 締切は名前解決と転送を含む取得全体に 1 つ。HTTP の `timeout` は 1 回の待ちの上限でしかない。
    def fetch(uri)
      return Timeout.timeout(timeout) do
        response = @http.get(create_request_uri(uri), {
          headers: {'Accept' => 'application/json'},
          host_validator: RemoteHost.unpinned_validator,
          max_bytes: MAX_BYTES,
          quiet_statuses: UNAVAILABLE_STATUSES,
        })
        next parse(JSON.parse(response.body))
      end
    rescue => e
      e.log(id: uri.id) unless unavailable?(e)
      return nil
    end

    def unavailable?(error)
      return false unless error.is_a?(Ginseng::GatewayError)
      return UNAVAILABLE_STATUSES.member?(error.source_status)
    end

    def create_request_uri(uri)
      request_uri = Ginseng::URI.parse(config['/service/x/urls/oembed'])
      request_uri.query_values = {url: uri.canonical, omit_script: 1, dnt: true}
      return request_uri
    end

    def parse(body)
      author_name = body['author_name'].presence
      raise Ginseng::GatewayError, 'Unexpected oEmbed response' unless author_name && body['html']
      return {
        url: body['url'],
        author_name:,
        author_url: body['author_url'],
        text: extract_text(body['html']),
      }
    end

    # 本文は blockquote の直下の p。その後ろに投稿者名と日付のリンクが続くので、全体の文字は使わない。
    # ⚠ X は画像・リンクを t.co などの短縮 URL の文字列で本文に残す。そのまま返す。
    def extract_text(html)
      return '' unless paragraph = html.nokogiri.at_css('blockquote > p')
      paragraph.css('br').each {|br| br.replace("\n")}
      return paragraph.text.strip
    end

    def timeout
      return config['/service/x/post/timeout']
    end

    def create_http
      http = HTTP.new
      http.timeout = timeout
      http.retry_limit = 1
      return http
    end
  end
end
