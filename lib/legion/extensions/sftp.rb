# frozen_string_literal: true

require 'legion/extensions/sftp/version'
require 'legion/extensions/sftp/helpers/connection'
require 'legion/extensions/sftp/runners/file_ops'
require 'legion/extensions/sftp/runners/directory'
require 'legion/extensions/sftp/runners/transfer'
require 'legion/extensions/sftp/client'

module Legion
  module Extensions
    module Sftp
      extend Legion::Extensions::Core if Legion::Extensions.const_defined? :Core
    end
  end
end
