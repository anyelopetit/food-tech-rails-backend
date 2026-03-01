require 'json'

module SeedHelper
  def self.read_json(filename)
    return nil if filename.nil?
    path = Rails.root.join('db', 'seeds', 'data', filename)
    JSON.parse(File.read(path))
  rescue Errno::ENOENT
    puts "⚠️ Warning: File not found: #{filename}"
    nil
  end

  def self.config
    @config ||= read_json('config.json')
  end
end

puts "🌱 Starting database seed from JSON files..."

# Ensure we have the config
unless SeedHelper.config
  puts "❌ Error: config.json not found in db/seeds/data!"
  exit(1)
end

# Find and evaluate all seed scripts in order
seed_files = Dir[Rails.root.join('db', 'seeds', '*.rb')].sort
if seed_files.empty?
  puts "⚠️ No seed script files found in db/seeds/"
else
  seed_files.each do |file|
    puts "\n▶️ Running #{File.basename(file)}..."
    load file
  end
end

puts "\n🎉 Database seed completed successfully!"
