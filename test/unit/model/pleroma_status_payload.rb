module Mulukhiya
  # Akkoma の投稿を消して投稿し直す（`repost`・#4946）ときの body。
  #
  # ⚠ 眼目は**添付を引き継ぐ**こと。`StatusMethods#payload` は本文・返信先・CW・公開範囲しか
  # 持たないので、上書きが無いと投稿し直した投稿から添付が外れる。
  # ⚠ API の応答（`data`）を差し込んで組む。上流には繋がない。
  class PleromaStatusPayloadTest < TestCase
    def create_status(data)
      status = Pleroma::Status.new('BD3M693XRMkGVXw4ps')
      status.instance_variable_set(:@data, data)
      return status
    end

    def base_data
      return {
        id: 'BD3M693XRMkGVXw4ps',
        content: '<p>本文</p>',
        pleroma: {content: {'text/plain': '本文'}},
        spoiler_text: 'CW',
        visibility: 'unlisted',
        in_reply_to_id: 'BD3AAAA',
        media_attachments: [{id: '622398'}, {id: '622399'}],
      }
    end

    def test_media_ids_are_kept_in_order
      payload = create_status(base_data).payload

      assert_equal(['622398', '622399'], payload[:media_ids])
    end

    def test_other_fields
      payload = create_status(base_data).payload

      assert_equal('本文', payload[:status])
      assert_equal('CW', payload[:spoiler_text])
      assert_equal('unlisted', payload[:visibility])
      assert_equal('BD3AAAA', payload[:in_reply_to_id])
    end

    def test_without_attachments
      payload = create_status(base_data.merge(media_attachments: [])).payload

      assert_false(payload.key?(:media_ids))
    end
  end
end
