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

    # 消えた投稿への応答。異常ではないので、エラーとしてログに残さない。
    # ⚠ 403 は入れない。X がこちらを遮断したときの応答でもあるので、記録に残す。
    UNAVAILABLE_STATUSES = [404].freeze

    # X へ同時に取りに行く数の上限（プロセスごと）。
    #
    # ⚠ puma のスレッドは既定で 5 本。X が応答しないと 1 件ごとに締切まで塞がるので、
    # 上限が無いと、タイムラインの表示だけで投稿まで待たせる（5.52.0 のリリース前レビュー）。
    MAX_FETCHES = 2
    SLOTS = Concurrent::Semaphore.new(MAX_FETCHES)

    # Redis の接続プールを要求ごとに作らないよう、使い回す。
    def self.storage
      @storage ||= XPostStorage.new
      return @storage
    end

    def initialize(storage: self.class.storage, http: nil, slots: SLOTS)
      @storage = storage
      @slots = slots
      @http = http || create_http
    end

    # 取れなければ `{url: nil}` を返す（`NowplayingUrlResolver#resolve` と同じ形）。
    # 混んでいて取りに行かなかったときは `retryable` を添え、覚えない。
    def resolve(uri)
      uri = XPostURI.parse(uri.to_s)
      return {url: nil} unless id = uri.id
      if cached = @storage.get(id)
        return cached
      end
      return {url: nil, retryable: true} unless @slots.try_acquire
      begin
        return fetch_and_remember(uri)
      ensure
        @slots.release
      end
    end

    private

    def fetch_and_remember(uri)
      if post = fetch(uri)
        @storage.set(uri.id, post)
        return post
      end
      @storage.remember_failure(uri.id)
      return {url: nil}
    end

    # ⚠ X との通信の失敗は log 止め。それ以外（応答の形が変わった・こちらの不具合）は、全部の投稿が
    # 取れなくなっても利用者には `{url: nil}` としか見えないので、鳴らす。
    #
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
    rescue Ginseng::GatewayError, Timeout::Error => e
      e.log(id: uri.id) unless unavailable?(e)
      return nil
    rescue => e
      alert(e, id: uri.id)
      return nil
    end

    def unavailable?(error)
      return false unless error.is_a?(Ginseng::GatewayError)
      return UNAVAILABLE_STATUSES.member?(error.source_status)
    end

    # 同じ型の失敗は、窓のあいだ 1 回だけ鳴らす（`ControllerErrorMethods#throttled_alert` と同じ考え方）。
    def alert(error, values)
      key = [ControllerErrorMethods::ALERT_THROTTLE_KEY_PREFIX, error.class, self.class].join('/')
      acquired = AlertThrottle.acquire(key, ControllerErrorMethods::ALERT_THROTTLE_SECONDS)
      return error.alert(values) if acquired
      return error.log(values.merge(throttled: true))
    end

    def create_request_uri(uri)
      request_uri = Ginseng::URI.parse(config['/service/x/urls/oembed'])
      request_uri.query_values = {url: uri.canonical, omit_script: 1, dnt: true}
      return request_uri
    end

    def parse(body)
      required = ['url', 'author_name', 'html']
      unless body.is_a?(Hash) && required.all? {|key| body[key].present?}
        raise Ginseng::Error, 'Unexpected oEmbed response'
      end
      return {
        url: body['url'],
        author_name: body['author_name'],
        author_url: body['author_url'],
        text: extract_text(body['html']),
      }
    end

    # 本文は blockquote の直下の p。その後ろに投稿者名と日付のリンクが続くので、全体の文字は使わない。
    # ⚠ X は画像・リンクを t.co などの短縮 URL の文字列で本文に残す。そのまま返す。
    # ⚠ p が無いのは本文の無い投稿。blockquote ごと無ければ X が形を変えているので、空の本文として
    # 覚えずに失敗にする。
    def extract_text(html)
      quote = html.nokogiri.at_css('blockquote')
      raise Ginseng::Error, 'Unexpected oEmbed HTML' unless quote
      return '' unless paragraph = quote.at_css('> p')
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
