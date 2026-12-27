module Mulukhiya
  class MisskeyServiceTest < TestCase
    def setup
      WebMock.disable_net_connect!
      @service = MisskeyService.new('https://misskey.test', 'test_token_abc123')
    end

    def test_parse_aid
      result = MisskeyService.parse_aid('00000000abcdefgh')

      assert_kind_of(Time, result)
      assert_equal(2000, result.getutc.year)
      assert_equal(1, result.getutc.month)
      assert_equal(1, result.getutc.day)
    end

    def test_create_aid_format
      aid = MisskeyService.create_aid

      assert_equal(16, aid.length)
      assert_match(/\A[0-9a-z]{16}\z/, aid)
    end

    def test_create_aid_roundtrip
      time = Time.parse('2026-04-22T00:00:00Z')
      aid = MisskeyService.create_aid(time)
      parsed = MisskeyService.parse_aid(aid)

      assert_in_delta(time.to_f, parsed.to_f, 1.0)
    end

    def test_create_aid_uniqueness
      aids = Array.new(1000) {MisskeyService.create_aid}

      assert_equal(1000, aids.uniq.size)
    end

    def test_create_headers
      headers = @service.create_headers({'Cookie' => 'session=abc123'})

      assert_kind_of(Hash, headers)
      refute(headers.any? {|k, _| k.to_s.downcase == 'cookie'})
    end

    def test_draft
      stub_request(:post, %r{misskey\.test/api/notes/drafts/create})
        .to_return(status: 200, body: fixture('misskey_draft.json'), headers: {'Content-Type' => 'application/json'})

      @service.draft('テスト下書き')

      assert_requested(:post, %r{misskey\.test/api/notes/drafts/create})
    end

    def test_update_draft
      stub_request(:post, %r{misskey\.test/api/notes/drafts/update})
        .to_return(status: 200, body: fixture('misskey_draft.json'), headers: {'Content-Type' => 'application/json'})

      @service.update_draft({draftId: 'test_draft_001', text: '更新テスト'})

      assert_requested(:post, %r{misskey\.test/api/notes/drafts/update})
    end

    def test_theme_color_from_api
      stub_request(:post, %r{misskey\.test/api/meta})
        .to_return(status: 200, body: '{"themeColor":"#86b300"}', headers: {'Content-Type' => 'application/json'})

      color = @service.theme_color

      assert_equal('#86b300', color)
    end

    def test_theme_color_fallback
      stub_request(:post, %r{misskey\.test/api/meta})
        .to_return(status: 500, body: '{}')

      color = @service.theme_color

      assert_equal(config['/misskey/theme/color'], color)
    end

    def test_fetch_avatar_decorations
      stub_request(:post, %r{misskey\.test/api/get-avatar-decorations})
        .to_return(status: 200, body: '[{"id":"deco1","name":"実況1","description":"","url":"https://example.com/1.png","roleIdsThatCanBeUsedThisDecoration":[]}]', headers: {'Content-Type' => 'application/json'})

      result = @service.fetch_avatar_decorations

      assert_kind_of(Array, result)
      assert_equal('deco1', result.first['id'])
    end

    def test_fetch_account_detail
      stub_request(:post, %r{misskey\.test/api/i$})
        .to_return(status: 200, body: '{"id":"user1","avatarDecorations":[{"id":"deco1"}]}', headers: {'Content-Type' => 'application/json'})

      result = @service.fetch_account_detail

      assert_kind_of(Hash, result)
      assert_equal([{'id' => 'deco1'}], result['avatarDecorations'])
    end

    def test_update_account
      stub_request(:post, %r{misskey\.test/api/i/update})
        .to_return(status: 200, body: '{"id":"user1","avatarDecorations":[]}', headers: {'Content-Type' => 'application/json'})

      @service.update_account(avatarDecorations: [])

      assert_requested(:post, %r{misskey\.test/api/i/update})
    end

    def test_parse_emoji_palette_entries_with_string
      raw = [
        [
          {'server' => 'misskey.test'},
          [
            {'id' => 'p1', 'name' => 'パレ1', 'emojis' => ['smile', 'heart']},
            {'id' => 'p2', 'name' => 'パレ2'},
            'noise',
          ],
        ],
      ].to_json

      entries = @service.send(:parse_emoji_palette_entries, raw)

      assert_equal(2, entries.size)
      assert_equal({id: 'p1', name: 'パレ1', emojis: ['smile', 'heart']}, entries[0])
      assert_equal({id: 'p2', name: 'パレ2', emojis: []}, entries[1])
    end

    def test_register_sw_subscription_dedup_on_key_rotation
      return unless Environment.misskey? && account

      endpoint = "https://push.test/#{SecureRandom.hex(8)}"
      cleanup = -> {Misskey::SwSubscription.where(userId: account.id, endpoint:).delete}
      cleanup.call
      begin
        first = @service.register_sw_subscription(account, {
          endpoint:, auth: 'auth_a', publickey: 'key_a', sendReadMessage: true
        })
        second = @service.register_sw_subscription(account, {
          endpoint:, auth: 'auth_b', publickey: 'key_b', sendReadMessage: false
        })

        assert_equal(:subscribed, first[:state])
        assert_equal(:already_subscribed, second[:state])
        rows = Misskey::SwSubscription.where(userId: account.id, endpoint:).all

        assert_equal(1, rows.size)
        assert_equal('auth_b', rows.first.auth)
        assert_equal('key_b', rows.first.publickey)
        refute(rows.first.sendReadMessage)
      ensure
        cleanup.call
      end
    end

    def test_register_sw_subscription_consolidates_preexisting_duplicates
      return unless Environment.misskey? && account

      endpoint = "https://push.test/#{SecureRandom.hex(8)}"
      cleanup = -> {Misskey::SwSubscription.where(userId: account.id, endpoint:).delete}
      cleanup.call
      begin
        # pre-fix の鍵ローテ蓄積を模し、同一 (userId, endpoint) に複数行を直接作る。
        2.times do |i|
          Misskey::SwSubscription.create(
            id: MisskeyService.create_aid, userId: account.id, endpoint:,
            auth: "old_#{i}", publickey: "oldkey_#{i}", sendReadMessage: true
          )
        end
        result = @service.register_sw_subscription(account, {
          endpoint:, auth: 'auth_new', publickey: 'key_new', sendReadMessage: false
        })

        assert_equal(:already_subscribed, result[:state])
        rows = Misskey::SwSubscription.where(userId: account.id, endpoint:).all

        assert_equal(1, rows.size)
        assert_equal('auth_new', rows.first.auth)
        assert_equal('key_new', rows.first.publickey)
      ensure
        cleanup.call
      end
    end

    def test_register_sw_subscription_keeps_lowest_id_canonical
      return unless Environment.misskey? && account

      # canonical 選択が order(:id) で決定化されていること（#4420）。既存重複行の
      # うち最小 id 行が残り、同時 register 間で相互削除が起きないことを担保する。
      endpoint = "https://push.test/#{SecureRandom.hex(8)}"
      cleanup = -> {Misskey::SwSubscription.where(userId: account.id, endpoint:).delete}
      cleanup.call
      begin
        ids = Array.new(3) do |i|
          Misskey::SwSubscription.create(
            id: MisskeyService.create_aid, userId: account.id, endpoint:,
            auth: "old_#{i}", publickey: "oldkey_#{i}", sendReadMessage: true
          ).id
        end
        @service.register_sw_subscription(account, {
          endpoint:, auth: 'auth_new', publickey: 'key_new', sendReadMessage: false
        })
        rows = Misskey::SwSubscription.where(userId: account.id, endpoint:).all

        assert_equal(1, rows.size)
        assert_equal(ids.min, rows.first.id)
      ensure
        cleanup.call
      end
    end

    # Misskey 2026.12.1 でキャッシュの名前が変わった (#4988)。`del` は存在しないキーでも
    # 成功するので、消すキーそのものを見ないと空振りに気づけない。
    def test_invalidate_sw_subscription_cache_deletes_both_generations
      assert_equal([
        'misskey.test:kvcache:userSwSubscriptions:v2:user1',
        'misskey.test:kvcache:userSwSubscriptions:user1',
      ], invalidated_keys('misskey.test'))
      assert_equal([
        'kvcache:userSwSubscriptions:v2:user1',
        'kvcache:userSwSubscriptions:user1',
      ], invalidated_keys(nil))
    end

    def test_parse_emoji_palette_entries_with_nil
      assert_equal([], @service.send(:parse_emoji_palette_entries, nil))
    end

    def test_parse_emoji_palette_entries_with_malformed
      assert_equal([], @service.send(:parse_emoji_palette_entries, '{}'))
      assert_equal([], @service.send(:parse_emoji_palette_entries, '[]'))
    end

    private

    def invalidated_keys(prefix)
      keys = []
      redis = Object.new
      redis.define_singleton_method(:del) {|key| keys.push(key)}
      original = MisskeyService.instance_variable_get(:@sns_redis)
      MisskeyService.instance_variable_set(:@sns_redis, redis)
      @service.define_singleton_method(:sns_redis_prefix) {prefix}
      @service.send(:invalidate_sw_subscription_cache, 'user1')
      return keys
    ensure
      MisskeyService.instance_variable_set(:@sns_redis, original)
    end
  end
end
