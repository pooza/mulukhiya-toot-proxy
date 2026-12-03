module Mulukhiya
  # Akkoma の投稿を消して投稿し直す（`repost`・#4946）ときの body。
  #
  # ⚠ 眼目は**添付を引き継ぐ**こと。`StatusMethods#payload` は本文・返信先・CW・公開範囲しか
  # 持たないので、上書きが無いと投稿し直した投稿から添付が外れる。
  # ⚠ API の応答（`data`）を差し込んで組む。上流には繋がない。
  # ⚠ 項目名はその環境のコントローラで決まる（CI の Misskey 系では `text`・`fileIds`）。決め打ちしない。
  class PleromaStatusPayloadTest < TestCase
    class ServiceDouble
      def initialize(source)
        @source = source
      end

      def fetch_status_source(_id, _params = {})
        raise Ginseng::GatewayError, 'Bad response 404' unless @source
        return {'text' => @source}
      end
    end

    def create_status(data, source: "本文\n\n#タグ")
      status = Pleroma::Status.new('BD3M693XRMkGVXw4ps')
      status.instance_variable_set(:@data, data)
      status.service = ServiceDouble.new(source)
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
      assert_true(create_status(base_data).repostable?)
      assert_false(create_status(base_data, source: nil).repostable?)
    end

    # アンケートの有無（消して投稿し直す口で断るのに使う・PR #4956 の Codex P1）。
    def test_poll
      assert_nil(create_status(base_data).poll)
      assert_not_nil(create_status(base_data.merge(poll: {id: '1', options: []})).poll)
    end

    # ⚠ `text/plain` は改行を落とすので、`/source` の本文を使う（本文と末尾のタグの切り分けのため）。
    # ⚠ `parser` は DB を引くので、切り分けそのものは dev29 で確かめた（#4946）。
    def test_text_comes_from_source
      assert_equal("本文\n\n#タグ", create_status(base_data).text)
    end

    # `/source` が読めなければ従来の `text/plain` に戻る。
    def test_text_falls_back_to_plain
      assert_equal('本文#タグ', create_status(base_data, source: nil).text)
    end
  end
end
