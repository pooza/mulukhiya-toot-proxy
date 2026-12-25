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

    ENV_LOCALHOST = {'HTTP_HOST' => 'localhost', input: ''}.freeze
    URL = 'https://x.com/jack/status/20'.freeze

    def app
      return XPostProbeController
    end

    def test_requires_account
      get('/x/post', {url: URL}, ENV_LOCALHOST)

      assert_equal(403, last_response.status)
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
