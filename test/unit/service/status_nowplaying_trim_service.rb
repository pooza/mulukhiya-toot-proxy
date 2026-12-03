module Mulukhiya
  # ナウプレの整理（`DELETE /status/nowplaying`）で投稿し直す本文 (#4957)。
  #
  # ⚠ 以前は、もとの末尾のタグが消え、残した行の間に空行が増えていた。
  class StatusNowplayingTrimServiceTest < TestCase
    class FakeTag
      def initialize(name)
        @name = name
      end

      def to_hashtag
        return "##{@name}"
      end
    end

    FakeParser = Struct.new(:body, :footer_tags)
    FakeStatus = Struct.new(:parser)

    class FakeSns
      attr_reader :received_status, :received_body

      def repost(status, body)
        @received_status = status
        @received_body = body
        return {id: 42}
      end
    end

    BODY = [
      '#nowplaying 曲',
      'https://music.apple.com/jp/album/x/1?i=2',
      "#{Config.instance['/nowplaying/track/prefix']} 曲",
      "#{Config.instance['/nowplaying/artist/prefix']} 歌手",
      '感想の行',
      '二行目',
    ].join("\n").freeze

    def setup
      @sns = FakeSns.new
      @service = StatusNowplayingTrimService.new(@sns)
    end

    def create_status(body, tags = [])
      return FakeStatus.new(FakeParser.new(body, tags.map {|v| FakeTag.new(v)}))
    end

    def test_trim_keeps_line_breaks
      assert_equal("#nowplaying 曲\n感想の行\n二行目", NowplayingHandler.trim(BODY))
    end

    def test_footer_tags_are_restored
      @service.call(create_status(BODY, ['プリキュア', 'キュアスタ']))

      assert_equal("#nowplaying 曲\n感想の行\n二行目\n\n#プリキュア #キュアスタ", @sns.received_body)
    end

    def test_without_footer_tags
      @service.call(create_status(BODY))

      assert_equal("#nowplaying 曲\n感想の行\n二行目", @sns.received_body)
    end

    def test_returns_sns_repost_result
      status = create_status(BODY)

      assert_equal({id: 42}, @service.call(status))
      assert_same(status, @sns.received_status)
    end
  end
end
