module Mulukhiya
  # Misskey の listener がチャンネルへの接続を文字列の JSON で送ること（#4976）。
  # ⚠ 通信しない。`Faye::WebSocket::Client#send` は Hash だと何も送らずに `false` を返すので、
  # Hash のまま渡すと、接続できているのにイベントだけが来なくなる。
  class MisskeyListenerTest < TestCase
    def setup
      @sent = sent = []
      Faye::WebSocket::Client.define_singleton_method(:new) do |*|
        client = Object.new
        client.define_singleton_method(:send) {|message| sent.push(message)}
        client
      end
      sns = Struct.new(:streaming_uri, :streaming_headers, :streaming_protocols).new(
        URI.parse('wss://example.com/streaming'), {}, []
      )
      Class.new(MisskeyListener) {define_method(:info_agent_service) {sns}}.new
    end

    # 特異メソッドを消せば `Class#new` に戻る。
    def teardown
      Faye::WebSocket::Client.singleton_class.send(:remove_method, :new)
      super
    end

    def test_connect_channels
      assert_equal([String], @sent.map(&:class).uniq)
      assert_equal(
        [['main', 'main'], ['homeTimeline', 'home'], ['localTimeline', 'local']],
        @sent.map {|v| JSON.parse(v)['body'].values_at('channel', 'id')},
      )
      assert_equal(['connect'], @sent.map {|v| JSON.parse(v)['type']}.uniq)
    end
  end
end
