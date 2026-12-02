module Mulukhiya
  # ナウプレの整理（`DELETE /status/nowplaying`）で投稿し直す本文を組む (#4957)。
  #
  # ⚠ **もとの末尾のタグを付け直す。**モロヘイヤ自身の投稿は `X-Mulukhiya` 付きで SNS へ直接届き、
  # ハンドラーを通らないので、本文（`parser.body`）だけで投稿し直すと、デフォルトタグ・辞書のタグ・
  # 利用者のタグがどれも消えていた。形はタグの追加（`StatusTagAddService`）と揃える。
  class StatusNowplayingTrimService
    include Package

    def initialize(sns)
      @sns = sns
    end

    def call(status)
      return @sns.repost(status, create_body(status))
    end

    def create_body(status)
      body = NowplayingHandler.trim(status.parser.body)
      tags = status.parser.footer_tags.map(&:to_hashtag)
      return body if tags.empty?
      return [body, '', tags.join(' ')].join("\n")
    end
  end
end
