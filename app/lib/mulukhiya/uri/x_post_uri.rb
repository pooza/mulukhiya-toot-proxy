module Mulukhiya
  # X（x.com / twitter.com）の投稿の URL (#4980)。
  #
  # ⚠ **取り出すのは投稿の ID だけ。**ユーザー名の部分は違っていても X が同じ投稿へ案内するので、
  # 当てにしない。`/photo/1` や `/i/web/status/` の付いた URL は oEmbed が 404 を返すため、
  # 問い合わせには `canonical` の形を使う（2026-12-26 に実測）。
  class XPostURI < Ginseng::URI
    include Package

    HOSTS = [
      'x.com', 'www.x.com', 'mobile.x.com',
      'twitter.com', 'www.twitter.com', 'mobile.twitter.com'
    ].freeze
    PATTERN = %r{\A/(?:i/web|\w+)/status(?:es)?/0*([1-9][0-9]{0,19})(?:/|\z)}

    def id
      return nil unless ['http', 'https'].member?(scheme.to_s.downcase)
      return nil unless HOSTS.member?(host.to_s.downcase)
      return path.to_s[PATTERN, 1]
    end

    def canonical
      return nil unless id
      return "https://x.com/i/status/#{id}"
    end
  end
end
