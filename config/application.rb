require "bundler/setup"
require "rage"
Bundler.require(*Rage.groups)

require "rage/all"

Rage.configure do
  # use this to add settings that are constant across all environments
end

require "rage/setup"

require_relative "../lib/rage/extension"
require_relative "../lib/rage/logger_extension"

Rage::Extension.run_before_configuration!

# (after_initialize would go after Rage fully boots)
Rage::Extension.run_after_initialize!