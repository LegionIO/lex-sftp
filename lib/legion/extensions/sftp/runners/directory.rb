# frozen_string_literal: true

module Legion
  module Extensions
    module Sftp
      module Runners
        module Directory
          include Legion::Extensions::Sftp::Helpers::Connection

          def list(remote_path:, **)
            sftp = connection(**)
            entries = sftp.dir.entries(remote_path).map do |entry|
              {
                name:        entry.name,
                longname:    entry.longname,
                size:        entry.attributes.size,
                mtime:       entry.attributes.mtime,
                permissions: entry.attributes.permissions
              }
            end
            { success: true, remote_path: remote_path, entries: entries, count: entries.size }
          rescue StandardError => e
            { success: false, remote_path: remote_path, error: e.message }
          end

          def mkdir(remote_path:, **)
            sftp = connection(**)
            sftp.mkdir!(remote_path)
            { success: true, remote_path: remote_path }
          rescue StandardError => e
            { success: false, remote_path: remote_path, error: e.message }
          end

          def rmdir(remote_path:, **)
            sftp = connection(**)
            sftp.rmdir!(remote_path)
            { success: true, remote_path: remote_path }
          rescue StandardError => e
            { success: false, remote_path: remote_path, error: e.message }
          end

          def entries(remote_path:, pattern: nil, **)
            result = list(remote_path: remote_path, **)
            return result unless result[:success]

            filtered = if pattern
                         result[:entries].select { |e| File.fnmatch(pattern, e[:name]) }
                       else
                         result[:entries]
                       end
            { success: true, remote_path: remote_path, entries: filtered, count: filtered.size, pattern: pattern }
          end

          include Legion::Extensions::Helpers::Lex if defined?(Legion::Extensions::Helpers) &&
                                                      Legion::Extensions::Helpers.const_defined?(:Lex)
        end
      end
    end
  end
end
