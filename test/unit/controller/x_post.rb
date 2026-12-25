require 'rack/test'

module Mulukhiya
  # `GET /x/post` の認証と入力の確認 (#4980)。X にも Redis にも繋がない。
  class XPostControllerTest < TestCase
    include Rack::Test::Methods

    class FakeService
      attr_accessor :token

      def account
        return token == 'valid' ? Object.new : nil
      end
    end

    class XPostProbeController < APIController
      set :raise_errors, false
      set :show_exceptions, false

      def sns_class
        return FakeService
      end
    end

    class FakeStorage
      def get(id)
        return id == '20' ? {'url' => URL, 'text' => '本文'} : {'url' => nil}
      end
    end

    ENV_LOCALHOST = {'HTTP_HOST' => 'localhost', input: ''}.freeze
    URL = 'https://x.com/jack/status/20'.freeze

    def setup
      XPostService.instance_variable_set(:@storage, FakeStorage.new)
    end

    def teardown
      super
      XPostService.instance_variable_set(:@storage, nil)
    end

    def app
      return XPostProbeController
    end

    def test_requires_account
      get('/x/post', {url: URL}, ENV_LOCALHOST)

      assert_equal(403, last_response.status)
    end

    def test_returns_post
      get('/x/post', {url: "#{URL}?s=61"}, authorized)

      assert_equal(200, last_response.status)
      assert_equal({'url' => URL, 'text' => '本文'}, JSON.parse(last_response.body))
    end

    # 取れなかった投稿も 404 にしない。
    def test_returns_null_for_missing_post
      get('/x/post', {url: 'https://x.com/jack/status/1'}, authorized)

      assert_equal(200, last_response.status)
      assert_equal({'url' => nil}, JSON.parse(last_response.body))
    end

    def test_rejects_other_url
      get('/x/post', {url: 'https://example.com/'}, authorized)

      assert_equal(422, last_response.status)
      assert_not_empty(JSON.parse(last_response.body).dig('errors', 'url'))
    end

    private

    def authorized
      return ENV_LOCALHOST.merge('HTTP_AUTHORIZATION' => 'Bearer valid')
    end
  end
end
