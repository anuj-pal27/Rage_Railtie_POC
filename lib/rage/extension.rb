# lib/rage/extension.rb
module Rage
    class Extension
      @registered_extensions = []
  
      class << self
        attr_reader :registered_extensions
  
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