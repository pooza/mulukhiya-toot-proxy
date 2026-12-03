module Mulukhiya
  class NowplayingHandler < Handler
    def initialize(params = {})
      super
      @uris = {}
      @tracks = {}
      @lines = {}
      reporter.temp[:track_uris] ||= []
    end

    def handle_pre_toot(payload, params = {})
      self.payload = payload
      return unless parser.nowplaying?
      return if parser.command?
      status_lines.each do |line|
        push(line)
        handle_line(line)
      end
      parser.text = payload[text_field] = @lines.values.join("\n")
    rescue => e
      errors.push(class: e.class.to_s, message: e.message, payload:)
    end

    def handle_line(line)
      return unless matches = line.strip.match(/^#nowplaying[[:blank:]]+(.*)$/i)
      @recent_keyword = matches[1]
      return unless updatable?(@recent_keyword)
      update(@recent_keyword)
    rescue => e
      errors.push(class: e.class.to_s, message: e.message, keyword:)
    end

    def create_uri(keyword)
      raise Ginseng::ImplementError, "'#{__method__}' not implemented"
    end

    def updatable?(keyword)
      return false unless uri = create_uri(keyword)
      return false if uri.track.nil? && uri.album.nil?
      @uris[keyword] = uri
      return true
    rescue Addressable::URI::InvalidURIError
      return false
    rescue => e
      errors.push(class: e.class.to_s, message: e.message, keyword:)
      return false
    end

    def update(keyword)
      return unless uri = @uris[keyword]
      push("#{track_prefix} #{uri.track_name.escape_toot}") if uri.track_name
      push("#{album_prefix} #{uri.album_name.escape_toot}") if uri.album_name
      push("#{artist_prefix} #{uri.artists.map(&:escape_toot).join(', ')}")
      result.push(url: uri.to_s, title: uri.title, artists: uri.artists)
    end

    def verbose?
      return false
    end

    # ナウプレの行（URL・曲名・アーティスト・アルバム）を除く。
    # ⚠ 行末の改行を落としてからつなぐ (#4957)。`each_line` は改行を残すので、そのまま
    # `join("\n")` すると残した行の間に空行が増えていた。
    def self.trim(body)
      lines = body.each_line(chomp: true)
        .grep_v(Regexp.new("^#{config['/nowplaying/album/prefix']} "))
        .grep_v(Regexp.new("^#{config['/nowplaying/artist/prefix']} "))
        .grep_v(Regexp.new("^#{config['/nowplaying/track/prefix']} "))
        .reject do |line|
          uri = Ginseng::URI.parse(line)
          uri.absolute? && uri.host && config['/nowplaying/domains'].any? do |d|
            uri.host.end_with?(d)
          end
        end
      return lines.join("\n")
    end

    private

    def track_prefix
      return config['/nowplaying/track/prefix']
    end

    def album_prefix
      return config['/nowplaying/album/prefix']
    end

    def artist_prefix
      return config['/nowplaying/artist/prefix']
    end

    def push(line)
      line.chomp!
      key = rand.to_s if line.empty?
      key ||= [line, @recent_keyword].join("\n").sha256
      @lines[key] = line
    end
  end
end
