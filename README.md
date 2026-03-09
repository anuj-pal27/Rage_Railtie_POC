# Rage Extension System — POC

A proof-of-concept implementation of a Railtie-like extension system for the [Rage framework](https://github.com/rage-rb/rage).

---

## What This Is

Rails has a concept called **Railties** — a system that lets external gems automatically hook into the framework's boot lifecycle. This POC builds the same idea for Rage.

The goal is to allow gems like `rage-sentry`, `rage-devise`, etc. to plug into Rage without any manual wiring by the user.

---

## How It Works

When the Rage app boots, it runs through a lifecycle:

```
App starts
    ↓
before_configuration hooks run   ← extensions set their defaults here
    ↓
App config is applied
    ↓
after_initialize hooks run       ← extensions start their services here
    ↓
Rage is ready to serve requests
```

Any extension just needs to inherit from `Rage::Extension` and define its hooks — **no manual registration needed**.

---

## File Structure

```
my_rage_app/
├── config/
│   └── application.rb          ← hooks extension into Rage boot
├── lib/
│   └── rage/
│       ├── extension.rb        ← Rage::Extension base class
│       └── logger_extension.rb ← dummy POC extension
```

---

## Core: `Rage::Extension` Base Class

```ruby
# lib/rage/extension.rb
module Rage
  class Extension
    @registered_extensions = []

    class << self
      attr_reader :registered_extensions

      # Ruby calls this automatically when a class inherits from Rage::Extension
      # This is how extensions self-register — no manual signup needed!
      def inherited(subclass)
        puts "[Rage] Extension registered: #{subclass.name}"
        @registered_extensions << subclass
      end

      def run_before_configuration!
        registered_extensions.each(&:run_before_configuration!)
      end

      def run_after_initialize!
        registered_extensions.each(&:run_after_initialize!)
      end
    end

    def self.before_configuration(&block)
      @before_hooks ||= []
      @before_hooks << block
    end

    def self.after_initialize(&block)
      @after_hooks ||= []
      @after_hooks << block
    end

    def self.run_before_configuration!
      (@before_hooks || []).each(&:call)
    end

    def self.run_after_initialize!
      (@after_hooks || []).each(&:call)
    end
  end
end
```

**Key Ruby concept used:** The `inherited` hook — Ruby calls this automatically whenever a class is subclassed. This is how extensions register themselves without any manual code.

---

## Dummy Extension: `LoggerExtension`

This simulates what a real `rage-logger` gem would look like.

```ruby
# lib/rage/logger_extension.rb
require_relative "extension"

class LoggerExtension < Rage::Extension

  # Runs BEFORE app config is applied
  # Good for: setting default values early
  before_configuration do
    puts "[LoggerExtension] Setting defaults before config..."
  end

  # Runs AFTER app is fully initialized
  # Good for: starting services, attaching middleware
  after_initialize do
    puts "[LoggerExtension] App ready! Logger is now active."
  end

end
```

---

## Hooking Into Rage Boot

```ruby
# config/application.rb
require_relative "../lib/rage/extension"
require_relative "../lib/rage/logger_extension"

Rage::Extension.run_before_configuration!
Rage::Extension.run_after_initialize!
```

---

## Running the App

```bash
# Install dependencies
bundle install

# Start the server
rage s
```

### Expected output

```
[Rage] Extension registered: LoggerExtension
[LoggerExtension] Setting defaults before config...
[LoggerExtension] App ready! Logger is now active.
INFO: Listening on port 3000
INFO: Starting up Iodine...
```

---

## What This POC Proves

| Feature | Status |
|---|---|
| `Rage::Extension` base class | ✅ |
| Auto-registration via Ruby's `inherited` hook | ✅ |
| `before_configuration` lifecycle hook | ✅ |
| `after_initialize` lifecycle hook | ✅ |
| Works inside a real Rage application | ✅ |

---

## Key Ruby Concepts Used

| Concept | Where |
|---|---|
| `inherited` hook | Auto-registers extensions when defined |
| `class << self` | Defines class-level methods on `Rage::Extension` |
| `&block` / closures | Stores hook logic to run later during boot |

---

## Inspiration

This is inspired by [Rails Railties](https://api.rubyonrails.org/classes/Rails/Railtie.html) — the system Rails uses to let gems hook into its boot lifecycle.

The Rage issue this addresses: building a similar architecture so the Ruby ecosystem can create drop-in integrations for Rage.
