module Mulukhiya
  # 消して投稿し直す口（タグの追加・ナウプレの整理）で、アンケート付きの投稿を断る（PR #4956 の Codex P1）。
  # ⚠ 投稿し直す body はアンケートを持たないので、消した時点でアンケートが票ごと消える。
  class RepostPollGuardTest < TestCase
    FakeStatus = Struct.new(:poll, :source_ok) do
      def repost_error
        return nil if source_ok
        return InternalGatewayError.new('internal fetch failed (fetch_status_source): empty source')
      end
    end

    def setup
      @controller = APIController.new!
    end

    def test_rejects_status_with_poll
      error = assert_raise(Ginseng::ValidateError) do
        @controller.send(:reject_poll_repost!, FakeStatus.new({id: '1'}, true))
      end
      assert_equal(422, error.status)
    end

    def test_rejects_status_without_source
      error = assert_raise(InternalGatewayError) do
        @controller.send(:reject_poll_repost!, FakeStatus.new(nil, false))
      end
      assert_equal(502, error.status)
      assert_equal('internal fetch failed', error.client_message)
    end

    def test_accepts_status_without_poll
      assert_nothing_raised {@controller.send(:reject_poll_repost!, FakeStatus.new(nil, true))}
    end
  end
end
