# frozen_string_literal: true

# Moves accounts from themes that are gone to Bolha UI 2 and its closest colour:
#   bundle exec rails runner /path/to/migrate-1.x.rb            only counts
#   APPLY=1 bundle exec rails runner /path/to/migrate-1.x.rb    changes the accounts
# Run it after the upgrade. Accounts on any other theme are not touched.
COLORS = {
  'bolha-ui' => 'yellow',
  'bolha-ui-gcn' => 'red',
  # Tangerine UI, for servers that are replacing it
  'tangerineui' => 'orange',
  'tangerineui-cherry' => 'cherry',
  'tangerineui-lagoon' => 'lagoon',
  'tangerineui-purple' => 'purple',
  'tangerineui-granite' => 'graphite',
}.freeze

abort 'This Mastodon does not have Bolha UI 2: run install.sh first.' unless Themes.instance.names.include?('bolha-ui') && Themes.instance.available_theme_colors('bolha-ui').include?('yellow')

counts = Hash.new(0)

User.where('settings LIKE ?', '%"theme":%').find_each do |user|
  theme = user.settings['theme']
  color = COLORS[theme]
  next if color.nil?

  # Already on Bolha UI 2: keep the colour the person picked.
  next if theme == 'bolha-ui' && Themes.instance.available_theme_colors('bolha-ui').include?(user.settings['web.theme_color'])

  counts["#{theme} -> bolha-ui #{color}"] += 1
  next unless ENV['APPLY'] == '1'

  user.settings['theme'] = 'bolha-ui'
  user.settings['web.theme_color'] = color
  user.save!(validate: false)
end

counts.sort.each { |change, count| puts "#{change}: #{count}" }
puts counts.empty? ? 'Nothing to do.' : (ENV['APPLY'] == '1' ? 'Done.' : 'Nothing changed: run again with APPLY=1.')
