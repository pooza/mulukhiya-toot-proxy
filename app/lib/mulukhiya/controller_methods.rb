module Mulukhiya
  module ControllerMethods
    # ALT 編集が通るために必要な ginseng-fediverse の最低版 (#4636)。
    #
    # 1.8.29 までは `update_status` だけが `create_headers` を通しておらず、
    # モロヘイヤ自身の上流 PUT が `X-Mulukhiya` を名乗らない。nginx の
    # `$status_put_backend` map のキーが `PUT::` に落ちて **405** になる (#4621)。
    # pooza/ginseng-fediverse#254 で是正され 1.8.30 で入った。
    MEDIA_UPDATE_FEDIVERSE_VERSION = Gem::Version.new('1.8.30')

    def self.included(base)
      base.extend(ClassMethods)
    end

    module ClassMethods
      def name
        return to_s.split('::').last.sub(/Controller$/, '').underscore
      end

      def display_name
        return config["/#{name}/display_name"] rescue name
      end

      def webhook?
        return config["/#{name}/features/webhook"] == true rescue false
      end

      def media_catalog?
        return config["/#{name}/data/media_catalog"] == true rescue false
      end

      # ALT 編集 (`PUT /api/:version/statuses/:id` の `media_update` purpose) が
      # **この構成で実際に通るか** (#4636)。capsicum の導線出し分けに使う
      # (pooza/capsicum#999)。
      #
      # 通るには **2 つの前提**が要り、**どちらもモロヘイヤの版番号では判定できない**:
      #
      # 1. **nginx 側の経路** … `$status_put_backend` map が Purpose を含む 3 要素キーへ
      #    是正されていること (#4474)。⚠ **サーバーごとに乖離する**（ステージング 3 台は
      #    未是正のまま = pooza/chubo2#188）。モロヘイヤからは観測できないので
      #    **`capabilities/media_update` の明示的な opt-in** として受ける。既定は false
      # 2. **刺している ginseng-fediverse の版** … 1.8.29 までは `update_status` だけが
      #    `create_headers` を通しておらず、モロヘイヤ自身の上流 PUT が `X-Mulukhiya` を
      #    名乗らないため、1. が是正済みでも map のキーが `PUT::` に落ちて 405 になる
      #    (#4621)。同じ 5.34.0 でもピン次第で動いたり動かなかったりする
      #
      # ⚠ **「分からない」は false へ倒す。**壊れる側の代償が
      # 「投稿から添付が全部外れ CW も消える」(#4589) なので、判定できない構成では
      # 導線を出させない。
      def media_update?
        return false unless config["/#{name}/capabilities/media_update"] == true
        version = Gem.loaded_specs['ginseng-fediverse']&.version
        return false unless version
        return version >= MEDIA_UPDATE_FEDIVERSE_VERSION
      rescue Ginseng::ConfigError
        return false
      end

      def favorite_tags?
        return config["/#{name}/data/favorite_tags"] == true rescue false
      end

      def feed?
        return config["/#{name}/features/feed"] == true rescue false
      end

      def oauth_callback?
        return config["/#{name}/oauth/callback/enable"] == true rescue false
      end

      def piefed?
        return Handler.search(/piefed/).present?
      end

      def max_length
        return sns_class.new.max_post_text_length
      end

      def announcement?
        return config["/#{name}/features/announcement"] == true rescue false
      end

      def streaming?
        return config["/#{name}/capabilities/streaming"] == true rescue false
      end

      def account_timeline?
        return config["/#{name}/data/account_timeline"] == true rescue false
      end

      def repost?
        return config["/#{name}/capabilities/repost"] == true rescue false
      end

      def reaction?
        return config["/#{name}/capabilities/reaction"] == true rescue false
      end

      def futured_tag?
        return config["/#{name}/data/futured_tag"] == true rescue false
      end

      def channel?
        return config["/#{name}/capabilities/channel"] == true rescue false
      end

      def decoration?
        return config["/#{name}/capabilities/decoration"] == true rescue false
      end

      def local_post?
        return config["/#{name}/capabilities/local_post"] == true rescue false
      end

      def annict?
        return false unless config["/#{name.underscore}/features/annict"] == true
        return false unless AnnictService.config?
        return true
      rescue Ginseng::ConfigError
        return false
      end

      def livecure?
        return true if Program.instance.yaml_exist?
        return false unless config['/program/urls'].any?
        return true
      rescue Ginseng::ConfigError
        return false
      end

      def dbms_name
        return config["/#{name}/dbms"]
      end

      def dbms_class
        return "Mulukhiya::#{dbms_name.camelize}".constantize
      rescue NameError
        return nil
      end

      def parser_name
        return config["/#{name}/status/parser"]
      end

      def parser_class
        return "Mulukhiya::#{parser_name.camelize}Parser".constantize
      rescue NameError
        return nil
      end

      def oauth_webui_uri
        return Ginseng::URI.parse(config["/#{name.underscore}/oauth/webui/url"]) rescue nil
      end

      def oauth_scopes
        return config["/#{name}/oauth/scopes"].to_set
      rescue
        return Set[]
      end

      def oauth_client_name
        return nil unless oauth_scopes.present?
        return Package.name
      end

      def status_field
        return config["/parser/#{parser_name}/fields/body"]
      end

      def visibility_field
        return config["/parser/#{parser_name}/fields/visibility"]
      end

      def reply_to_field
        return config["/parser/#{parser_name}/fields/reply_to"]
      end

      def poll_field
        return config["/parser/#{parser_name}/fields/poll/root"]
      end

      def poll_options_field
        return config["/parser/#{parser_name}/fields/poll/options"]
      end

      def spoiler_field
        return config["/parser/#{parser_name}/fields/spoiler"]
      end

      def chat_field
        return config["/#{name}/chat/field"] rescue nil
      end

      def attachment_field
        return config["/parser/#{parser_name}/fields/attachment"]
      end

      def visible_users_field
        return config["/parser/#{parser_name}/fields/visible_users"] rescue nil
      end

      def status_key
        return config["/#{name}/status/key"]
      end

      def status_label
        return config["/#{name}/status/label"]
      end

      def reblog_label
        return config["/#{name}/status/reblog_label"]
      end

      def bookmark_label
        return config["/#{name}/status/bookmark_label"]
      end

      def status_delete_limit
        return config["/#{name}/status/delete/limit"] rescue nil
      end

      def default_image_type
        return config["/#{name}/attachment/types/image"] rescue nil
      end

      def default_video_type
        return config["/#{name}/attachment/types/video"] rescue nil
      end

      def default_audio_type
        return config["/#{name}/attachment/types/audio"] rescue nil
      end

      def video_codecs
        return config["/#{name}/attachment/video_codecs"] rescue nil
      end

      def visibility_name(name)
        return parser_class.visibility_name(name)
      end

      def schema
        return Config.load_file("schema/controller/#{name}")
      end

      def webhook_entries
        return Environment.access_token_class.webhook_entries
      end
    end
  end
end
