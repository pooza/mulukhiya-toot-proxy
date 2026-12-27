module Mulukhiya
  class MisskeyService < Ginseng::Fediverse::MisskeyService
    include Package
    include SNSMethods
    include SNSServiceMethods

    # Misskey の `PushNotificationService` が購読の一覧を置く `RedisKVCache` の名前 (#4988)。
    # 前が 2026.12.1 以降、後が 2026.12.0 まで。版を見ずに両方消す。
    SW_SUBSCRIPTION_CACHES = ['userSwSubscriptions:v2', 'userSwSubscriptions'].freeze

    def nodeinfo
      return NodeInfo.instance.data if NodeInfo.instance.cached?
      return super.merge(metadata: {themeColor: theme_color})
    rescue => e
      e.log
      return {}
    end

    alias info nodeinfo

    alias note post

    def theme_color
      @theme_color ||= fetch_meta_theme_color || config['/misskey/theme/color']
      return @theme_color
    end

    def draft(body, params = {})
      body = {text: body.to_s} unless body.is_a?(Hash)
      body = body.deep_symbolize_keys
      body[:replyId] = params.dig(:reply, :id) if params[:reply]
      body.delete(:text) unless body[:text].present?
      body.delete(:cw) unless body[:cw].present?
      body.delete(:fileIds) unless body[:fileIds].present?
      body[:i] ||= token
      return http.post('/api/notes/drafts/create', {
        body: body.compact,
        headers: create_headers(params[:headers]),
      })
    end

    def update_draft(body, params = {})
      body = {text: body.to_s} unless body.is_a?(Hash)
      body = body.deep_symbolize_keys
      body[:replyId] = params.dig(:reply, :id) if params[:reply]
      body.delete(:text) unless body[:text].present?
      body.delete(:cw) unless body[:cw].present?
      body.delete(:fileIds) unless body[:fileIds].present?
      body[:i] ||= token
      return http.post('/api/notes/drafts/update', {
        body: body.compact,
        headers: create_headers(params[:headers]),
      })
    end

    def repost(status, body, params = {})
      status = status_class[status] unless status.is_a?(status_class)
      values = status.payload
      body = {status_field.to_sym => body.to_s} unless body.is_a?(Hash)
      body = values.merge(body.deep_symbolize_keys)
      body[:renoteId] = status.renoteId
      response = post(body.compact, params)
      delete_status(status.id, params)
      return response
    end

    def oauth_client_id
      return create_uri('/mulukhiya/app/home').to_s
    end

    def oauth_uri(browser: nil)
      return oauth_uri_with_pkce(browser:)
    end

    def oauth_authorize_endpoint
      if (metadata = oauth_server_metadata) && metadata['authorization_endpoint']
        return URI.parse(metadata['authorization_endpoint']).path
      end
      return '/oauth/authorize'
    end

    def oauth_authorize_params
      scopes = MisskeyController.oauth_scopes
      return nil if scopes.empty?
      return {
        client_id: oauth_client_id,
        scope: scopes.join(' '),
      }
    end

    def oauth_token_endpoint
      if (metadata = oauth_server_metadata) && metadata['token_endpoint']
        return URI.parse(metadata['token_endpoint']).path
      end
      return '/oauth/token'
    end

    def oauth_token_request(code, code_verifier:, redirect_uri:)
      return http.post(oauth_token_endpoint, {
        headers: {'Content-Type' => 'application/x-www-form-urlencoded'},
        body: {
          'grant_type' => 'authorization_code',
          'code' => code,
          'redirect_uri' => redirect_uri,
          'code_verifier' => code_verifier,
          'client_id' => oauth_client_id,
        },
      })
    end

    def fetch_avatar_decorations
      response = http.post('/api/get-avatar-decorations', {
        body: {},
        headers: create_headers,
      })
      return response.parsed_response
    end

    def emoji_palettes(account)
      row = Postgres.first(:emoji_palettes, {account_id: account.id})
      assignments = emoji_palette_assignments_for(account)
      return {
        palettes: parse_emoji_palette_entries(row&.dig(:value)),
        palette_for_reaction: assignments['emojiPaletteForReaction'],
        palette_for_main: assignments['emojiPaletteForMain'],
      }
    end

    def fetch_account_detail
      return http.post('/api/i', {
        body: {i: token},
        headers: create_headers,
      }).parsed_response
    end

    def update_account(params = {})
      body = params.deep_symbolize_keys
      body[:i] ||= token
      return http.post('/api/i/update', {
        body: body.compact,
        headers: create_headers,
      })
    end

    def create_headers(headers = {})
      dest = super
      dest.delete_if {|k, _| k.to_s.downcase == 'cookie'}
      return dest
    end

    def register_sw_subscription(account, params)
      # endpoint は配信先を一意に指すアドレスなので (userId, endpoint) で dedup する。
      # auth / publickey は端末側で再生成され得る（再インストール・鍵ローテ等）ため
      # キーに含めず、再登録時は既存行を UPDATE で置換して行を増やさない (#4408)。
      send_read_message = params[:sendReadMessage] == true
      # 同一 (userId, endpoint) への同時 register で read-then-write が交錯すると、
      # 互いの canonical を stale と見なして相互削除し購読が一時消失する窓がある。
      # 行取得〜集約/新規作成を 1 トランザクションに括り、SELECT ... FOR UPDATE で
      # 対象行を order(:id) 順に先取りロックする。これで canonical を並行 register
      # 間で決定化しつつ、canonical が無変更で UPDATE されない場合でも SELECT 時点で
      # ロック済みとなり、unregister との重なりで購読が消失する窓を塞ぐ (#4420)。
      result = Misskey::SwSubscription.db.transaction do
        rows = locked_sw_subscriptions(account, params)
        if rows.any?
          subscription = consolidate_sw_subscriptions(rows, params, send_read_message)
          next {subscription:, state: :already_subscribed}
        end
        subscription = create_sw_subscription(account, params, send_read_message)
        {subscription:, state: :subscribed}
      end
      invalidate_sw_subscription_cache(account.id)
      return result
    end

    def unregister_sw_subscription(account, params)
      # pre-fix の鍵ローテ蓄積で複数行残り得るため endpoint 単位で全行削除する。
      # 同時 register との交錯を避けるためトランザクション内で FOR UPDATE 取得→削除する。
      # register と同じ order(:id) 順にロックを取り、ロック順不一致による ABBA
      # デッドロックを避ける (#4420)。
      removed = Misskey::SwSubscription.db.transaction do
        rows = locked_sw_subscriptions(account, params)
        next nil if rows.empty?
        rows.each(&:delete)
        rows.first
      end
      return nil unless removed
      invalidate_sw_subscription_cache(account.id)
      return removed
    end

    def self.parse_aid(aid)
      return Time.at((aid[0..7].to_i(36) / 1000) + 946_684_800, in: 'UTC').getlocal
    end

    def self.create_aid(time = Time.now)
      @aid_mutex ||= Mutex.new
      @aid_node ||= SecureRandom.random_number(36**4).to_s(36).rjust(4, '0')
      ms = ((time.to_f * 1000).to_i - 946_684_800_000)
      counter = @aid_mutex.synchronize do
        @aid_counter = ((@aid_counter || -1) + 1) % (36**4)
      end
      return '%{time}%{node}%{counter}' % {
        time: ms.to_s(36).rjust(8, '0'),
        node: @aid_node,
        counter: counter.to_s(36).rjust(4, '0'),
      }
    end

    def self.sns_redis
      @sns_redis ||= Ginseng::Redis::Service.new(url: Config.instance['/misskey/redis/dsn'])
      return @sns_redis
    end

    def self.sns_redis_health
      sns_redis.get('1')
      return {status: 'OK'}
    rescue => e
      return {error: e.message, status: 'NG'}
    end

    private

    def sw_subscriptions(account, params)
      # canonical 選択（consolidate の先頭行）を並行リクエスト間で決定化するため
      # order(:id) を必ず付す。無序だと同時 register が別々の行を canonical に
      # 選び相互削除する余地が残る (#4420)。
      return Misskey::SwSubscription.where(
        userId: account.id,
        endpoint: params[:endpoint],
      ).order(:id)
    end

    # トランザクション内で対象行を id 昇順に FOR UPDATE ロックして配列で返す。
    # register / unregister が同一のロック順で全対象行を先取りするため、
    # 相互削除・ロック順不一致デッドロック・無変更 canonical 未ロックの窓を塞ぐ。
    # 必ず db.transaction ブロック内から呼ぶこと (#4420)。
    def locked_sw_subscriptions(account, params)
      return sw_subscriptions(account, params).for_update.all
    end

    # pre-fix の鍵ローテ蓄積で同一 (userId, endpoint) に複数行ある場合、先頭を
    # canonical として残し他を削除する。1 行しか更新しないと残った重複行が
    # Misskey の購読キャッシュ再構築後も配信され、再登録後も重複プッシュが
    # 続くため、再登録経路で必ず全行を 1 行へ集約する (#4408 Codex P1)。
    def consolidate_sw_subscriptions(rows, params, send_read_message)
      canonical, *stale = rows
      # unregister は行を id 昇順に削除するため、集約側も canonical（rows は
      # order(:id) 済みなので最小 id）を先に UPDATE してから stale を削除し、
      # 両経路のロック取得順を id 昇順に統一する。逆順（stale 削除→canonical
      # 更新）だと同時 register↔unregister で ABBA デッドロックの余地が生じる
      # (#4420 リリース前レビュー指摘)。
      replace_sw_subscription(canonical, params, send_read_message)
      stale.each(&:delete)
      return canonical
    end

    def create_sw_subscription(account, params, send_read_message)
      return Misskey::SwSubscription.create(
        id: self.class.create_aid,
        userId: account.id,
        endpoint: params[:endpoint],
        auth: params[:auth],
        publickey: params[:publickey],
        sendReadMessage: send_read_message,
      )
    end

    def replace_sw_subscription(row, params, send_read_message)
      changed =
        row.auth != params[:auth] ||
        row.publickey != params[:publickey] ||
        row.sendReadMessage != send_read_message
      return unless changed
      row.update(
        auth: params[:auth],
        publickey: params[:publickey],
        sendReadMessage: send_read_message,
      )
    end

    def invalidate_sw_subscription_cache(user_id)
      prefix = sns_redis_prefix
      SW_SUBSCRIPTION_CACHES.each do |name|
        key = ['kvcache', name, user_id].join(':')
        key = "#{prefix}:#{key}" if prefix
        self.class.sns_redis.del(key)
      end
    rescue => e
      # SNS-Redis の一過性の断で Sentry を鳴らさない。キャッシュは self-rebuild
      # するので削除失敗の実害が薄く、alert に値しない。
      e.log(user_id:)
    end

    def sns_redis_prefix
      explicit = config['/misskey/redis/prefix'] rescue nil
      return explicit if explicit
      return Ginseng::URI.parse(config['/misskey/url']).host rescue nil
    end

    def fetch_meta_theme_color
      response = http.post('/api/meta', {body: {}})
      return response.parsed_response&.dig('themeColor')
    rescue
      return nil
    end

    def parse_emoji_palette_entries(value)
      value = JSON.parse(value) if value.is_a?(String)
      return [] unless value.is_a?(Array) && value.first.is_a?(Array) && value.first[1].is_a?(Array)
      return value.first[1].grep(Hash).map do |p|
        {id: p['id'], name: p['name'], emojis: p['emojis'] || []}
      end
    end

    def emoji_palette_assignments_for(account)
      row = Postgres.first(:emoji_palette_assignments, {account_id: account.id})
      return {} unless row
      value = row[:value]
      value = JSON.parse(value) if value.is_a?(String)
      prefs = value['preferences'] || {}
      return {
        'emojiPaletteForReaction' => prefs['emojiPaletteForReaction']&.dig(0, 1),
        'emojiPaletteForMain' => prefs['emojiPaletteForMain']&.dig(0, 1),
      }
    rescue
      return {}
    end
  end
end
