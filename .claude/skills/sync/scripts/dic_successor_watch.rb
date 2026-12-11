# MeCab 形式の dic.json の後継を追う（sync スキルの 6-5）。3 本の出力の件数を出す。
# 使い方: ruby .claude/skills/sync/scripts/dic_successor_watch.rb
require 'json'
require 'open3'

BASELINE = {'tags' => 2408, 'pron' => 2409}.freeze # 2026-11-29

# dic.json は 2026-12-12 に止めた（nginx が 410）。410 のままなら 🟢、それ以外は 🔴。
status = Open3.capture3('curl', '-s', '-o', '/dev/null', '-w', '%{http_code}', '--max-time', '60',
  'https://precure.ml/api/dic/v1/dic.json').first
puts "dic.json\t#{status}（2026-12-12 に停止・基準 410） #{status == '410' ? '🟢' : '🔴 410 でない'}"

BASELINE.each do |name, baseline|
  url = "https://precure.ml/api/dic/v1/#{name}.json"
  body, _, status = Open3.capture3('curl', '-sfL', '--max-time', '60', url)
  raise 'fetch failed' unless status.success?
  data = JSON.parse(body)
  mark = data.size < baseline ? '🔴 基準より減った' : '🟢'
  related = data.is_a?(Hash) ? " / 関連タグのある語 #{data.values.count {|v| !v.empty?}}" : ''
  puts "#{name}.json\t#{data.size}（基準 #{baseline}）#{related} #{mark}"
rescue => e
  puts "#{name}.json\t🔴 読めない: #{e.message[0, 100]}"
end
