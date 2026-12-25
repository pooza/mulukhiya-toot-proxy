module Mulukhiya
  class XPostContractTest < TestCase
    def setup
      @contract = XPostContract.new
    end

    def test_accepts_post_url
      assert_empty(@contract.call(url: 'https://x.com/jack/status/20?s=61').errors)
    end

    def test_rejects_others
      [
        {},
        {url: ''},
        {url: ['https://x.com/jack/status/20']},
        {url: 'https://x.com/jack'},
        {url: 'https://example.com/jack/status/20'},
        {url: 'http://[broken'},
        {url: "https://x.com/jack/status/20?#{'a' * XPostContract::MAX_URL_SIZE}"},
      ].each do |params|
        assert_false(@contract.call(params).errors.empty?, params.to_s[0..80])
      end
    end
  end
end
