# frozen_string_literal: true

module Legion
  module Extensions
    module Sftp
      module Runners
        module FileOps
          include Legion::Extensions::Sftp::Helpers::Connection

          def upload(local_path:, remote_path:, **)
            sftp = connection(**)
            sftp.upload!(local_path, remote_path)
            { success: true, local_path: local_path, remote_path: remote_path }
          rescue StandardError => e
            { success: false, local_path: local_path, remote_path: remote_path, error: e.message }
          end

          def download(remote_path:, local_path:, **)
            sftp = connection(**)
            sftp.download!(remote_path, local_path)
            { success: true, remote_path: remote_path, local_path: local_path }
          rescue StandardError => e
            { success: false, remote_path: remote_path, local_path: local_path, error: e.message }
          end

          def delete(remote_path:, **)
            sftp = connection(**)
            sftp.remove!(remote_path)
            { success: true, remote_path: remote_path }
          rescue StandardError => e
            { success: false, remote_path: remote_path, error: e.message }
          end

          def rename(old_path:, new_path:, **)
            sftp = connection(**)
            sftp.rename!(old_path, new_path)
            { success: true, old_path: old_path, new_path: new_path }
          rescue StandardError => e
            { success: false, old_path: old_path, new_path: new_path, error: e.message }
          end

          def stat(remote_path:, **)
            sftp = connection(**)
            attrs = sftp.stat!(remote_path)
            {
              success:     true,
              remote_path: remote_path,
              size:        attrs.size,
              mtime:       attrs.mtime,
              permissions: attrs.permissions
            }
          rescue StandardError => e
            { success: false, remote_path: remote_path, error: e.message }
          end

          include Legion::Extensions::Helpers::Lex if defined?(Legion::Extensions::Helpers) &&
                                                      Legion::Extensions::Helpers.const_defined?(:Lex)
        end
      end
    end
  end
end
