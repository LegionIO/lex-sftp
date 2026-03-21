# frozen_string_literal: true

require 'bundler/setup'

# Stub Legion framework modules so the extension loads standalone
module Legion
  module Extensions
    module Helpers; end
  end
end

require 'legion/extensions/sftp'

RSpec.configure do |config|
  config.example_status_persistence_file_path = '.rspec_status'
  config.disable_monkey_patching!
  config.expect_with :rspec do |c|
    c.syntax = :expect
  end
end
