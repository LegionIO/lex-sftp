# frozen_string_literal: true

require_relative 'helpers/connection'
require_relative 'runners/file_ops'
require_relative 'runners/directory'
require_relative 'runners/transfer'

module Legion
  module Extensions
    module Sftp
      class Client
        include Helpers::Connection
        include Runners::FileOps
        include Runners::Directory
        include Runners::Transfer

        attr_reader :opts

        def initialize(**opts)
          @opts = opts
        end

        def settings
          { options: @opts }
        end

        def connection(**override)
          super(**@opts, **override)
        end
      end
    end
  end
end
