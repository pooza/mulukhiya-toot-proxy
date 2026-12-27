module Mulukhiya
  class XPostContract < Contract
    MAX_URL_SIZE = 2048

    params do
      required(:url).filled(:string, max_size?: MAX_URL_SIZE)
    end

    rule(:url) do
      id = XPostURI.parse(value.to_s)&.id rescue nil
      key.failure('X（x.com / twitter.com）の投稿の URL を指定してください。') unless id
    end
  end
end
