module Mulukhiya
  module Pleroma
    # ⚠ **DB ではなく API で読む**（v4 と同じ）。Akkoma の投稿は `objects` / `activities` の
    # JSON にあり、Mastodon の `statuses` のような表が無い。
    class Status
      include Package
      include StatusMethods
      include SNSMethods

      attr_reader :id
      attr_writer :service

      def initialize(id)
        @id = id
      end

      def service
        @service ||= PleromaService.new
        return @service
      end

      def values
        return data
      end

      def acct
        unless @acct
          name = data.dig(:account, :acct)
          @acct = Acct.new("@#{name}")
          @acct = Acct.new("@#{name}@#{Environment.domain_name}") unless @acct.host
        end
        return @acct
      end

      def local?
        return acct.host == Environment.domain_name
      end

      def visibility
        return data[:visibility]
      end

      alias visibility_name visibility

      def date
        return Time.parse(data[:created_at]).getlocal
      end

      def account
        @account ||= Account.get(acct:)
        return @account
      end

      def updatable_by?(target)
        target = Account[target] unless target.is_a?(Account)
        return account&.id == target&.id
      end

      # ⚠ `content` は描画済みの HTML。素の本文は `/source` から読む（#4946）。
      # ⚠⚠ **`pleroma.content['text/plain']` は改行を落とす**（`本文\n\n#タグ` が `本文#タグ` になる）。
      # 本文と末尾のタグの切り分け（`parser.body` / `footer_tags`）が壊れ、タグを足し直すと前のタグが
      # 本文に吸い込まれていた（dev29・2026-12-03）。Akkoma の `/source` は見える投稿なら誰のものでも読める。
      # 読めなければ従来の `text/plain` に戻る。
      def text
        @text ||= source_text || data.dig(:pleroma, :content, :'text/plain') || data[:content]
        return @text
      end

      def source_text
        @source_text = fetch_source_text unless defined?(@source_text)
        return @source_text
      end

      # 消して投稿し直してよいか。⚠ **`/source` が読めないときは断る**（PR #4956 の Codex P2）。
      # 読めないときの `text/plain` は改行を落としているので、それで投稿し直すと改行が戻らず、
      # 末尾のタグも本文に吸い込まれる。表示だけなら `text/plain` で足りるので `text` の戻り先は残す。
      def repostable?
        return source_text.present?
      end

      def uri
        @uri ||= create_status_uri(data[:url] || data[:uri])
        return @uri
      end

      alias public_uri uri

      # ⚠ ID は API の表記（base62 の FlakeId）。Akkoma の投稿の URL は `/notice/<ID>`。
      def self.create_uri(type, params)
        service = PleromaService.new
        params[:id] ||= params[:status_id]
        case type.to_sym
        in :public
          return service.create_uri("/notice/#{params[:id]}")
        in :webui
          return service.create_uri("/mulukhiya/app/status/#{params[:id]}")
        end
      end

      def attachments
        return data[:media_attachments] || []
      end

      # 投稿し直す（`repost`・#4946）ときの body。⚠ **添付を引き継ぐ。**`StatusMethods#payload` は
      # 本文・返信先・CW・公開範囲しか持たないので、これが無いと投稿し直した投稿から添付が外れる。
      # Akkoma は投稿を消しても添付が残り、同じ ID を付け直せる（dev29・2026-12-03）。
      # ⚠ **閲覧注意も引き継ぐ**（PR #4956 の Codex P2）。CW の無い閲覧注意の添付が、注意なしで出直していた。
      def payload
        payload = super
        payload[attachment_field.to_sym] = attachments.map {|v| v[:id].to_s} if attachments.present?
        payload[:sensitive] = data[:sensitive] ? true : false
        return payload
      end

      def poll
        return data[:poll]
      end

      def to_md
        return uri.to_md
      rescue => e
        e.log
        template = Template.new('status_clipping.md')
        template[:account] = account.to_h
        template[:status] = TootParser.new(text).to_md
        template[:url] = uri.to_s
        return template.to_s
      end

      def self.[](id)
        return new(id)
      end

      # 投稿が消されたと分かる上流の応答（5.47.0 のリリース前レビュー）。→ `Account#status_entry`
      DELETED_SOURCE_STATUSES = [404, 410].freeze

      # 読み込みの失敗が「消された投稿」によるものか。それ以外（停止・失効・タイムアウト）は false。
      def self.deleted_error?(error)
        return false unless error.is_a?(Ginseng::GatewayError)
        return DELETED_SOURCE_STATUSES.member?(error.source_status)
      end

      private

      def fetch_source_text
        return service.fetch_status_source(id)['text']
      rescue => e
        e.log(id:)
        return nil
      end
    end
  end
end
