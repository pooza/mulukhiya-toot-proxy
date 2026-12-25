module Mulukhiya
  # X の投稿の投稿者名と本文 (#4980)。鍵は投稿の ID。
  #
  # ⚠ `IsCatStorage` と同じく、読み書きとも 1 コマンド・再送なし。画面の表示のために
  # 呼ばれるので、Redis の障害中に再送で待たせない。
  class XPostStorage < Redis
    def get(id)
      return nil unless entry = redis.call('GET', create_key(id))
      return JSON.parse(entry)
    rescue => e
      e.log(id:)
      return nil
    end

    def set(id, value)
      redis.call('SET', create_key(id), value.to_json, 'EX', ttl.to_i)
    rescue => e
      e.log(id:)
    end

    # 取れなかった投稿（削除済み・非公開・X の障害）。寿命は成功より短い。
    def remember_failure(id)
      redis.call('SET', create_key(id), {url: nil}.to_json, 'EX', failure_ttl.to_i)
    rescue => e
      e.log(id:)
    end

    def ttl
      return config['/service/x/post/cache/ttl']
    end

    def failure_ttl
      return config['/service/x/post/cache/failure_ttl']
    end

    def prefix
      return 'x_post'
    end
  end
end
