module Mulukhiya
  # 消して投稿し直す口（タグの追加・ナウプレの整理）で、アンケート付きの投稿を断る（PR #4956 の Codex P1）。
  # ⚠ 投稿し直す body はアンケートを持たないので、消した時点でアンケートが票ごと消える。
  class RepostPollGuardTest < TestCase
    FakeStatus = Struct.new(:poll)

    def setup
      @controller = APIController.new!
    end

    def test_rejects_status_with_poll
      error = assert_raise(Ginseng::ValidateError) do
        @controller.send(:reject_poll_repost!, FakeStatus.new({id: '1'}))
      end
      assert_equal(422, error.status)
    end

    def test_accepts_status_without_poll
      assert_nothing_raised {@controller.send(:reject_poll_repost!, FakeStatus.new(nil))}
    end
  end
end
