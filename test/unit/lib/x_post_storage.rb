module Mulukhiya
  # ⚠ Redis には繋がない。書き込むコマンドと、障害中に再送しないことをダブルで見る。
  class XPostStorageTest < TestCase
    def setup
      @storage = XPostStorage.new
      @calls = []
    end

    def test_ttl
      assert_operator(@storage.failure_ttl, :<, @storage.ttl)
      # X で消された投稿を 1 日を超えて持ち続けない。
      assert_operator(@storage.ttl, :<, 86_400)
    end

    def test_set_expires
      stub_redis(-> {'OK'})
      @storage.set('20', {url: 'https://x.com/jack/status/20'})
      @storage.remember_failure('21')

      assert_equal(['EX', @storage.ttl], @calls[0].last(2))
      assert_equal([{url: nil}.to_json, 'EX', @storage.failure_ttl], @calls[1].last(3))
    end

    def test_get
      stub_redis(-> {{url: 'https://x.com/jack/status/20', text: '本文'}.to_json})

      assert_equal({'url' => 'https://x.com/jack/status/20', 'text' => '本文'}, @storage.get('20'))
    end

    def test_get_missing
      stub_redis(-> {})

      assert_nil(@storage.get('20'))
    end

    def test_does_not_retry
      stub_redis(-> {raise RedisClient::CannotConnectError, 'Connection refused'})

      assert_nil(@storage.get('20'))
      assert_nothing_raised do
        @storage.set('20', {url: nil})
        @storage.remember_failure('20')
      end
      assert_equal(['GET', 'SET', 'SET'], @calls.map(&:first))
    end

    private

    def stub_redis(response)
      calls = @calls
      redis = Object.new
      redis.define_singleton_method(:call) do |*args|
        calls.push(args)
        next response.call
      end
      @storage.define_singleton_method(:redis) {redis}
    end
  end
end
