module Mulukhiya
  # 「削除してタグつけ」の投稿し直しが、消した投稿の添付が外れるのを待つこと（#4968）。
  #
  # Mastodon は削除の API を返したあと、添付を投稿から外す処理を Sidekiq で後から行う。
  # 外れる前に投稿し直すと 422 になり、削除は済んでいるので投稿が消えたままになる。
  class MastodonRepostAttachmentWaitTest < TestCase
    # 呼ばれた順を記録する http のスタブ。添付は `pending` 回だけ 404 を返す。
    class FakeHTTP
      Response = Struct.new(:code, :body)

      attr_reader :calls, :get_options

      def initialize(pending: 0, error_code: 404)
        @pending = pending
        @error_code = error_code
        @calls = []
        @get_options = []
      end

      def delete(uri, *)
        @calls.push([:delete, uri.to_s])
        return Response.new(200, '{}')
      end

      def post(uri, *)
        @calls.push([:post, uri.to_s])
        return Response.new(200, '{}')
      end

      def get(uri, options = {})
        @calls.push([:get, uri.to_s])
        @get_options.push(options)
        return Response.new(200, '{}') unless @pending.positive?
        @pending -= 1
        error = Ginseng::GatewayError.new("Bad response #{@error_code}")
        error.response = Response.new(@error_code, '{}')
        raise error
      end
    end

    # 投稿の代わり。`status_class` もこれに差し替えて、DB を引かずに済ませる。
    FakeStatus = Struct.new(:id, :payload)

    # ⚠ `attachment_field` は動いているコントローラの設定から引くので、Misskey 系の CI では `fileIds` になる。
    # このサービスが動くのは Mastodon・Pleroma 系（どちらも `media_ids`）だけなので、ここで固定する。
    def setup
      @service = MastodonService.new('https://mastodon.test', 'test_token_abc123')
      @service.define_singleton_method(:status_class) {FakeStatus}
      @service.define_singleton_method(:attachment_field) {'media_ids'}
    end

    def repost(http, payload)
      @service.instance_variable_set(:@http, http)
      return @service.repost(FakeStatus.new('111', payload), 'body #tag')
    end

    def actions(http)
      return http.calls.map(&:first)
    end

    def test_waits_until_attachments_are_released
      http = FakeHTTP.new(pending: 2)
      repost(http, {media_ids: ['501']})

      assert_equal([:delete, :get, :get, :get, :post], actions(http))
      assert(http.calls.select {|v| v.first == :get}.all? {|v| v.last.end_with?('/api/v1/media/501')})
    end

    # 外れるまでの 404 は想定どおりなので、エラー行を止めるよう頼んでいること（#4971）。
    def test_quiets_expected_not_found
      http = FakeHTTP.new(pending: 1)
      repost(http, {media_ids: ['501']})

      assert(http.get_options.all? {|v| v[:quiet_statuses] == [404]})
    end

    def test_waits_for_every_attachment
      http = FakeHTTP.new(pending: 1)
      repost(http, {media_ids: ['501', '502']})

      assert_equal(:delete, actions(http).first)
      assert_equal(:post, actions(http).last)
      assert(http.calls.any? {|v| v.last.end_with?('/api/v1/media/502')})
    end

    def test_no_wait_without_attachments
      http = FakeHTTP.new(pending: 2)
      repost(http, {})

      assert_equal([:delete, :post], actions(http))
    end

    # 待ちきれなかったら warn を 1 行残し、投稿し直しまでは届かせる。
    def test_gives_up_with_warning
      warnings = []
      fake_logger = Object.new
      fake_logger.define_singleton_method(:warn) {|v| warnings.push(v)}
      @service.define_singleton_method(:logger) {fake_logger}
      @service.define_singleton_method(:attachment_release_timeout) {0}
      http = FakeHTTP.new(pending: 1000)
      repost(http, {media_ids: ['501']})

      assert_equal(:post, actions(http).last)
      assert_equal(1, warnings.size)
      assert_equal(['501'], warnings.first[:media_ids])
    end

    # 待ちきれたときは warn を出さない。
    def test_no_warning_when_released
      warnings = []
      fake_logger = Object.new
      fake_logger.define_singleton_method(:warn) {|v| warnings.push(v)}
      @service.define_singleton_method(:logger) {fake_logger}
      repost(FakeHTTP.new(pending: 1), {media_ids: ['501']})

      assert_empty(warnings)
    end

    # 404 以外の失敗で待ちを打ち切り、投稿し直しまでは届かせる（投稿はもう消えている）。
    def test_other_errors_do_not_stop_reposting
      http = FakeHTTP.new(pending: 5, error_code: 500)
      repost(http, {media_ids: ['501']})

      assert_equal([:delete, :get, :post], actions(http))
    end
  end
end
