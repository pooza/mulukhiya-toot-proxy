module Mulukhiya
  class XPostURITest < TestCase
    def test_id
      [
        'https://x.com/jack/status/20',
        'https://twitter.com/jack/status/20',
        'http://www.twitter.com/jack/statuses/20/',
        'https://mobile.x.com/jack/status/20?s=20&t=abc#top',
        'https://X.com/i/status/20',
        'https://x.com/i/web/status/20',
        'https://x.com/jack/status/20/photo/1',
        'https://x.com/jack/status/0020',
      ].each do |url|
        assert_equal('20', XPostURI.parse(url).id, url)
        assert_equal('https://x.com/i/status/20', XPostURI.parse(url).canonical, url)
      end
    end

    def test_id_of_others
      [
        'https://x.com/jack',
        'https://x.com/jack/status/',
        'https://x.com/jack/status/20abc',
        'https://x.com/jack/status/0',
        "https://x.com/jack/status/#{'9' * 21}",
        'https://example.com/jack/status/20',
        'https://x.com.example.com/jack/status/20',
        'https://x.com@example.com/jack/status/20',
        'https://example.com/?u=https://x.com/jack/status/20',
        'ftp://x.com/jack/status/20',
        'x.com/jack/status/20',
      ].each do |url|
        assert_nil(XPostURI.parse(url).id, url)
        assert_nil(XPostURI.parse(url).canonical, url)
      end
    end
  end
end
