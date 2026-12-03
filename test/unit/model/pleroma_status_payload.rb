module Mulukhiya
  # Akkoma の投稿を消して投稿し直す（`repost`・#4946）ときの body。
  #
  # ⚠ 眼目は**添付を引き継ぐ**こと。`StatusMethods#payload` は本文・返信先・CW・公開範囲しか
  # 持たないので、上書きが無いと投稿し直した投稿から添付が外れる。
  # ⚠ API の応答（`data`）を差し込んで組む。上流には繋がない。
  # ⚠ 項目名はその環境のコントローラで決まる（CI の Misskey 系では `text`・`fileIds`）。決め打ちしない。
  class PleromaStatusPayloadTest < TestCase
    class ServiceDouble
      attr_reader :calls

      def initialize(source, content_type)
        @source = source
        @content_type = content_type
        @calls = 0
      end

      def fetch_status_source(_id, _params = {})
        @calls += 1
        raise Ginseng::GatewayError, 'Bad response 404' unless @source
        return {'text' => @source, 'content_type' => @content_type}
      end
    end

    def create_status(data, source: "本文\n\n#タグ", content_type: 'text/plain')
      status = Pleroma::Status.new('BD3M693XRMkGVXw4ps')
      status.instance_variable_set(:@data, data)
      status.service = ServiceDouble.new(source, content_type)
      return status
    end

    def base_data
      return {
        id: 'BD3M693XRMkGVXw4ps',
        content: '<p>本文</p>',
        pleroma: {content: {'text/plain': '本文#タグ'}},
        spoiler_text: 'CW',
        visibility: 'unlisted',
        in_reply_to_id: 'BD3AAAA',
        sensitive: true,
        media_attachments: [{id: '622398'}, {id: '622399'}],
      }
    end

    def test_media_ids_are_kept_in_order
      status = create_status(base_data)

      assert_equal(['622398', '622399'], status.payload[status.attachment_field.to_sym])
    end

    # ⚠ `StatusMethods#payload` は API の応答をその環境の項目名で切り出すので、データも同じ名前で組む。
    def test_other_fields
      probe = create_status(base_data)
      data = base_data.merge(
        probe.spoiler_field.to_sym => 'CW',
        probe.visibility_field.to_sym => 'unlisted',
        probe.reply_to_field.to_sym => 'BD3AAAA',
      )
      status = create_status(data)
      payload = status.payload

      assert_equal("本文\n\n#タグ", payload[status.status_field.to_sym])
      assert_equal('CW', payload[status.spoiler_field.to_sym])
      assert_equal('unlisted', payload[status.visibility_field.to_sym])
      assert_equal('BD3AAAA', payload[status.reply_to_field.to_sym])
    end

    # 閲覧注意を引き継ぐ（PR #4956 の Codex P2）。
    def test_sensitive
      assert_true(create_status(base_data).payload[:sensitive])
      assert_false(create_status(base_data.merge(sensitive: false)).payload[:sensitive])
    end

    def test_without_attachments
      status = create_status(base_data.merge(media_attachments: []))

      assert_false(status.payload.key?(status.attachment_field.to_sym))
    end

    # 素の本文が読めないときは投稿し直さない（PR #4956 の Codex P2）。
    def test_repostable
      assert_nil(create_status(base_data).repost_error)
      assert_kind_of(InternalGatewayError, create_status(base_data, source: nil).repost_error)
    end

    # アンケートの有無（消して投稿し直す口で断るのに使う・PR #4956 の Codex P1）。
    def test_poll
      assert_nil(create_status(base_data).poll)
      assert_not_nil(create_status(base_data.merge(poll: {id: '1', options: []})).poll)
    end

    # ⚠ `text/plain` は改行を落とすので、投稿し直す本文は `/source` を使う（本文と末尾のタグの切り分けのため）。
    def test_payload_text_comes_from_source
      status = create_status(base_data)

      assert_equal("本文\n\n#タグ", status.payload[status.status_field.to_sym])
    end

    # 表示用の `text` は `/source` を引かない（5.50.0 のリリース前レビュー）。
    def test_text_does_not_fetch_source
      status = create_status(base_data)

      assert_equal('本文#タグ', status.text)
      assert_equal(0, status.service.calls)
    end

    # 書式を引き継ぐ（5.50.0 のリリース前レビュー）。
    def test_content_type
      assert_equal('text/markdown', create_status(base_data, content_type: 'text/markdown').payload[:content_type])
    end

    # 本文が空（添付だけ）でも投稿し直せる。
    def test_empty_source_is_repostable
      assert_nil(create_status(base_data, source: '').repost_error)
    end
  end
end
