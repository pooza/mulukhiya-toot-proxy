require 'webmock/test_unit'

module Mulukhiya
  # `GET /x/post` の本体 (#4980)。Redis も外への通信も要らない。
  class XPostServiceTest < TestCase
    OEMBED = %r{\Ahttps://publish\.x\.com/oembed\?}
    HTML = <<~HTML.freeze
      <blockquote class="twitter-tweet" data-dnt="true"><p lang="ja" dir="ltr">13年前なんですね！<br><br>A &amp; B &lt;C&gt; <a href="https://t.co/B5B4zrAanx">https://t.co/B5B4zrAanx</a> より</p>&mdash; 投稿者 (@Example) <a href="https://x.com/Example/status/20?ref_src=twsrc%5Etfw">December 20, 2026</a></blockquote>

    HTML

    class FakeStorage
      attr_reader :entries, :failures

      def initialize(entries = {})
        @entries = entries
        @failures = []
      end

      def get(id)
        return @entries[id]
      end

      def set(id, value)
        @entries[id] = value
      end

      def remember_failure(id)
        @failures.push(id)
      end
    end

    def setup
      WebMock.disable_net_connect!
      @original_validator = RemoteHost.validator
      RemoteHost.validator = ->(_host) {'93.184.216.34'}
      @storage = FakeStorage.new
      @slots = Concurrent::Semaphore.new(1)
      @service = XPostService.new(storage: @storage, slots: @slots)
      @alerts = alerts = []
      @service.define_singleton_method(:alert) {|error, _values| alerts.push(error.class)}
    end

    def teardown
      super
      RemoteHost.validator = @original_validator
      WebMock.reset!
      WebMock.allow_net_connect!
    end

    def test_resolve
      stub_oembed
      result = @service.resolve('https://twitter.com/wrong/status/20/photo/1?s=61')

      assert_equal({
        url: 'https://x.com/Example/status/20',
        author_name: '投稿者',
        author_url: 'https://x.com/Example',
        text: "13年前なんですね！\n\nA & B <C> https://t.co/B5B4zrAanx より",
      }, result)
      assert_equal({'20' => result}, @storage.entries)
      assert_requested(:get, 'https://publish.x.com/oembed',
        query: {url: 'https://x.com/i/status/20', omit_script: 1, dnt: true})
    end

    # 画像だけの投稿など、本文が無くても投稿者名は返す。
    def test_resolve_without_text
      stub_oembed(html: '<blockquote class="twitter-tweet"></blockquote>')

      assert_equal('', @service.resolve('https://x.com/a/status/20')[:text])
    end

    def test_cached_result_is_not_refetched
      @storage.entries['20'] = {'url' => nil}

      assert_equal({'url' => nil}, @service.resolve('https://x.com/a/status/20'))
      assert_not_requested(:get, OEMBED)
    end

    # 消えた投稿・遮断・X の障害。1 回で諦めて、覚える。鳴らさない。
    def test_failure_is_cached_without_retry
      [
        {status: 404, body: '<html></html>'},
        {status: 403, body: ''},
        {status: 429, body: ''},
        {status: 500, body: ''},
      ].each_with_index do |response, i|
        WebMock.reset!
        stub = stub_request(:get, OEMBED).to_return(response)

        assert_equal({url: nil}, @service.resolve("https://x.com/a/status/#{i + 1}"), response.to_s)
        assert_requested(stub, times: 1)
      end
      assert_equal(('1'..'4').to_a, @storage.failures)
      assert_empty(@storage.entries)
      assert_empty(@alerts)
    end

    # 応答の形が変わったら、覚えたうえで鳴らす。空の本文として成功扱いにしない。
    def test_unexpected_response_is_alerted
      post = {url: 'https://x.com/a/status/1', author_name: 'a', html: HTML}
      [
        '<html></html>',
        '[]',
        {url: 'https://x.com/a', title: '', html: '<a></a>'}.to_json,
        post.except(:url).to_json,
        post.merge(html: '<div><p>本文</p></div>').to_json,
      ].each_with_index do |body, i|
        WebMock.reset!
        stub_request(:get, OEMBED).to_return(status: 200, body:)

        assert_equal({url: nil}, @service.resolve("https://x.com/a/status/#{i + 1}"), body)
        assert_equal(i + 1, @alerts.size, body)
      end
      assert_equal(('1'..'5').to_a, @storage.failures)
      assert_empty(@storage.entries)
    end

    # 403 は X に遮断されたときの応答でもあるので、記録に残す。404 は残さない。
    def test_only_missing_post_is_quiet
      assert_true(@service.send(:unavailable?, gateway_error(404)))
      assert_false(@service.send(:unavailable?, gateway_error(403)))
    end

    # ⚠⚠ 混んでいるときは待たせず、覚えもしない。空けば取りに行ける。
    def test_busy_is_neither_waited_nor_cached
      stub_oembed
      @slots.acquire

      assert_equal({url: nil, retryable: true}, @service.resolve('https://x.com/a/status/20'))
      assert_not_requested(:get, OEMBED)
      assert_empty(@storage.failures)
      @slots.release

      assert_equal('投稿者', @service.resolve('https://x.com/a/status/20')[:author_name])
    end

    # 取得の成否や例外によらず、枠を返す。
    def test_slot_is_released
      stub_request(:get, OEMBED).to_return(status: 500)
      @service.resolve('https://x.com/a/status/20')

      assert_equal(1, @slots.available_permits)

      stub_oembed
      @storage.define_singleton_method(:set) {|*| raise 'boom'}
      assert_raise(RuntimeError) {@service.resolve('https://x.com/a/status/21')}

      assert_equal(1, @slots.available_permits)
    end

    # 混んでいても、覚えている投稿は返す。
    def test_cached_result_is_returned_while_busy
      @slots.acquire
      @storage.entries['20'] = {'url' => nil}

      assert_equal({'url' => nil}, @service.resolve('https://x.com/a/status/20'))
    end

    def test_timeout_is_cached
      stub_request(:get, OEMBED).to_timeout

      assert_equal({url: nil}, @service.resolve('https://x.com/a/status/20'))
      assert_equal(['20'], @storage.failures)
    end

    # 締切は名前解決も含めた取得全体に掛かる。
    def test_slow_dns_is_bounded_by_the_deadline
      @service.define_singleton_method(:timeout) {0.2}
      RemoteHost.validator = lambda do |_host|
        sleep(2)
        next '93.184.216.34'
      end
      start = Process.clock_gettime(Process::CLOCK_MONOTONIC)

      assert_equal({url: nil}, @service.resolve('https://x.com/a/status/20'))
      assert_operator(Process.clock_gettime(Process::CLOCK_MONOTONIC) - start, :<, 1)
    end

    # 転送先が内部のホストなら追わない。
    def test_redirect_to_internal_host_is_blocked
      RemoteHost.validator = ->(host) {host == 'publish.x.com' ? '93.184.216.34' : nil}
      stub_request(:get, OEMBED).to_return(status: 302, headers: {'Location' => 'http://127.0.0.1:9200/'})
      internal = stub_request(:get, 'http://127.0.0.1:9200/').to_return(status: 200, body: '{}')

      assert_equal({url: nil}, @service.resolve('https://x.com/a/status/20'))
      assert_not_requested(internal)
    end

    def test_other_url_is_not_requested
      assert_equal({url: nil}, @service.resolve('https://example.com/a/status/20'))
      assert_not_requested(:get, OEMBED)
      assert_empty(@storage.failures)
    end

    private

    def gateway_error(status)
      error = Ginseng::GatewayError.new("Bad response #{status}")
      error.response = Struct.new(:code).new(status)
      return error
    end

    def stub_oembed(html: HTML)
      return stub_request(:get, OEMBED).to_return(
        status: 200,
        body: {
          url: 'https://x.com/Example/status/20',
          author_name: '投稿者',
          author_url: 'https://x.com/Example',
          html:,
        }.to_json,
        headers: {'Content-Type' => 'application/json; charset=utf-8'},
      )
    end
  end
end
