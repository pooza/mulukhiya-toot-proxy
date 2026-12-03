module Mulukhiya
  # どのハンドラを利用者の設定で止められるか (#4952)。
  #
  # 仕組みの前提になっているもの（デフォルトハッシュタグ・アップロードの変換・サーバーの bot など）は
  # 止めさせない。⚠ 既定（`/handler/default/toggleable`）は false で、止められてよいものにだけ
  # `toggleable: true` と書く。新しいハンドラを足したら、このテストのどちらかの表に載せる。
  # ⚠ インスタンスは作らない（`new` は SNS を介して DB を触る）。設定はクラスから読む。
  class HandlerToggleablePolicyTest < TestCase
    TOGGLEABLE = [
      'amazon_url',
      'itunes_image',
      'itunes_url',
      'itunes_url_nowplaying',
      'media_tag',
      'peer_tube_url_nowplaying',
      'piefed_bookmark',
      'piefed_clipping_command',
      'reply_reaction',
      'result_notification',
      'shortened_url',
      'spotify_image',
      'spotify_url_nowplaying',
      'url_normalize',
      'webhook_image',
      'you_tube_image',
      'you_tube_url_nowplaying',
    ].freeze

    FIXED = [
      'announcement_mention',
      'audio_format_convert',
      'channel_notification',
      'default_tag',
      'dictionary_tag',
      'emoji_spacing',
      'group_tag',
      'image_copyright',
      'image_format_convert',
      'image_resize',
      'invalid_command',
      'line_alert',
      'mail_alert',
      'mention_visibility',
      'post_announce',
      'remote_tag',
      'removal_rule_tag',
      'scheduled_status_save',
      'slack_alert',
      'spoiler',
      'tagging',
      'user_config_command',
      'user_tag',
      'video_format_convert',
      'welcome_mention',
    ].freeze

    def handler_class(name)
      return "Mulukhiya::#{name.camelize}Handler".constantize
    end

    def test_default_is_fixed
      assert_false(config['/handler/default/toggleable'])
    end

    def test_toggleable
      TOGGLEABLE.each do |name|
        assert_true(handler_class(name).handler_config(:toggleable), name)
      end
    end

    def test_fixed
      FIXED.each do |name|
        assert_false(handler_class(name).handler_config(:toggleable), name)
      end
    end

    # 足したハンドラがどちらにも載っていないと、ここで落ちる。
    def test_all_classified
      dir = File.join(Mulukhiya.dir, 'app/lib/mulukhiya/handler')
      names = Dir.glob(File.join(dir, '*_handler.rb')).map {|v| File.basename(v, '_handler.rb')}

      assert_equal(names.sort, (TOGGLEABLE + FIXED).sort)
    end

    # ⚠ サーバー全体で無効なものは先に NotFoundError になるので除く。
    def test_user_toggleable_rejects_fixed
      FIXED.each do |name|
        next if (config["/handler/#{name}/disable"] rescue nil) == true
        assert_raise(Ginseng::ValidateError, name) {Handler.user_toggleable(name, FIXED)}
      end
    end
  end
end
