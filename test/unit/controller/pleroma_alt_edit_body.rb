module Mulukhiya
  # Akkoma（Pleroma 系）の ALT 編集 (#4945)。
  #
  # ⚠ Akkoma は投稿の編集の `media_attributes` を読まないので、先に `PUT /api/v1/media/:id` で
  # 添付の説明を書き換え、投稿の編集の body からは `media_attributes` を外す。
  # 復元（本文・CW・閲覧注意・`media_ids`）は Mastodon と同じ（`alt_edit_body.rb`）。
  class PleromaAltEditBodyTest < TestCase
    class SnsDouble
      attr_reader :updated
      attr_accessor :account

      def initialize(status)
        @status = status
        @updated = []
        @account = Struct.new(:api_id).new('owner')
      end

      def fetch_status_source(_id, _params = {})
        return {'text' => '本文', 'spoiler_text' => ''}
      end

      def fetch_status(_id, _params = {})
        return @status
      end

      def update_media(id, payload, params = {})
        @updated.push([id, payload, params[:headers]])
      end
    end

    def setup
      @sns = SnsDouble.new({
        'sensitive' => false,
        'account' => {'id' => 'owner'},
        'media_attachments' => [{'id' => '111'}, {'id' => '222'}],
      })
      @controller = PleromaController.new!
      @controller.instance_variable_set(:@headers, {
        'Authorization' => 'Bearer x',
        'X-Mulukhiya-Purpose' => 'media_update',
      })
      @controller.instance_variable_set(:@sns, @sns)
    end

    def test_media_is_updated_before_status
      body = @controller.create_media_update_body({
        id: '1',
        media_attributes: [{id: '222', description: 'ゴメちゃん'}],
      })

      assert_equal([['222', {description: 'ゴメちゃん'}]], @sns.updated.map {|v| v.first(2)})
      assert_nil(body[:media_attributes])
      assert_equal(['111', '222'], body[:media_ids])
      assert_equal('本文', body[:status])
    end

    # ginseng-fediverse の form 形式（`media_attributes[0][id]=...`）で来ても読む。
    def test_hash_form
      @controller.create_media_update_body({
        id: '1',
        media_attributes: {'0' => {'id' => '111', 'description' => 'A', 'focus' => '0.0,0.5'}},
      })

      assert_equal([['111', {description: 'A', focus: '0.0,0.5'}]], @sns.updated.map {|v| v.first(2)})
    end

    # 内部の Purpose を上流へ持ち出さない（`upstream_headers`）。
    def test_purpose_is_not_forwarded
      @controller.create_media_update_body({id: '1', media_attributes: [{id: '111', description: 'A'}]})

      assert_false(@sns.updated.first.last.key?('X-Mulukhiya-Purpose'))
    end

    # 別の投稿の添付は書き換えない。
    def test_foreign_media_is_refused
      assert_raise(Ginseng::ValidateError) do
        @controller.create_media_update_body({id: '1', media_attributes: [{id: '999', description: 'A'}]})
      end
      assert_empty(@sns.updated)
    end

    # 2 件目に添付でない id が混ざっても、1 件目を書き換えない（5.50.0 のリリース前レビュー）。
    def test_all_ids_are_checked_before_update
      assert_raise(Ginseng::ValidateError) do
        @controller.create_media_update_body({
          id: '1',
          media_attributes: [{id: '111', description: 'A'}, {id: '999', description: 'B'}],
        })
      end
      assert_empty(@sns.updated)
    end

    # 形の違う要求は 422（500 にしない・5.50.0 のリリース前レビュー）。
    def test_malformed_attributes
      assert_raise(Ginseng::ValidateError) do
        @controller.create_media_update_body({id: '1', media_attributes: ['111']})
      end
      assert_empty(@sns.updated)
    end

    # 他人の投稿の添付は書き換えない（上流の確かめだけに頼らない・5.50.0 のリリース前レビュー）。
    def test_foreign_status_is_refused
      @sns.account = Struct.new(:api_id).new('someone')
      assert_raise(Ginseng::AuthError) do
        @controller.create_media_update_body({id: '1', media_attributes: [{id: '111', description: 'A'}]})
      end
      assert_empty(@sns.updated)
    end

    # 説明も焦点も無ければ添付は書き換えない。
    def test_nothing_to_update
      @controller.create_media_update_body({id: '1', media_attributes: [{id: '111'}]})

      assert_empty(@sns.updated)
    end

    def test_tag_body
      body = @controller.create_status_update_body('tag', {
        id: '1',
        status: '本文 #新タグ',
        media_attributes: [{id: '111', description: 'A'}],
      })

      assert_equal('本文 #新タグ', body[:status])
      assert_nil(body[:media_attributes])
      assert_equal([['111', {description: 'A'}]], @sns.updated.map {|v| v.first(2)})
    end

    def test_tag_body_without_media
      body = @controller.create_status_update_body('tag', {id: '1', status: '本文 #新タグ'})

      assert_equal('本文 #新タグ', body[:status])
      assert_empty(@sns.updated)
    end
  end
end
