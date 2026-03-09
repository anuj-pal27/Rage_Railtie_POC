# lib/rage/logger_extension.rb
require_relative "extension"

class LoggerExtension < Rage::Extension
  before_configuration do
    puts "[LoggerExtension] Setting defaults before config..."
  end

  after_initialize do
    puts "[LoggerExtension] App ready! Logger is now active."
  end
end