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
      @service = XPostService.new(storage: @storage)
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

    # 削除済み・非公開・X の障害・想定外の応答。どれも 1 回で諦めて、覚える。
    def test_failure_is_cached_without_retry
      [
        {status: 404, body: '<html></html>'},
        {status: 403, body: ''},
        {status: 429, body: ''},
        {status: 500, body: ''},
        {status: 200, body: '<html></html>'},
        {status: 200, body: {url: 'https://x.com/a', title: '', html: '<a></a>'}.to_json},
        {status: 200, body: '[]'},
      ].each_with_index do |response, i|
        WebMock.reset!
        stub = stub_request(:get, OEMBED).to_return(response)

        assert_equal({url: nil}, @service.resolve("https://x.com/a/status/#{i + 1}"), response.to_s)
        assert_requested(stub, times: 1)
      end
      assert_equal(('1'..'7').to_a, @storage.failures)
      assert_empty(@storage.entries)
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
