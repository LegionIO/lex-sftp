# frozen_string_literal: true

require 'net/sftp'

module Legion
  module Extensions
    module Sftp
      module Helpers
        module Connection
          def connection(host: nil, user: 'sftp', port: 22, **)
            host ||= settings_dig(:host)
            user = settings_dig(:user) || user if user == 'sftp'
            conn_opts = build_connection_opts(port: port, **)
            Net::SFTP.start(host, user, **conn_opts)
          end

          private

          def build_connection_opts(port: 22, timeout: 30, **rest)
            opts = { port: port, timeout: timeout, non_interactive: true }
            opts[:password] = rest[:password] if rest[:password]
            opts[:keys]     = [rest[:key_path]] if rest[:key_path]
            opts[:key_data] = [rest[:key_data]] if rest[:key_data]
            opts
          end

          def settings_dig(key)
            return unless defined?(Legion::Settings)

            Legion::Settings.dig(:sftp, key)
          end

          include Legion::Extensions::Helpers::Lex if defined?(Legion::Extensions::Helpers) &&
                                                      Legion::Extensions::Helpers.const_defined?(:Lex)
        end
      end
    end
  end
end
