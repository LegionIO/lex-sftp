# frozen_string_literal: true

module Legion
  module Extensions
    module Sftp
      module Runners
        module Transfer
          include Legion::Extensions::Sftp::Helpers::Connection

          def batch_upload(files:, remote_dir:, **)
            results = files.map do |local_path|
              filename    = File.basename(local_path)
              remote_path = "#{remote_dir}/#{filename}"
              upload(local_path: local_path, remote_path: remote_path, **)
            end
            succeeded = results.count { |r| r[:success] }
            failed    = results.count { |r| !r[:success] }
            { success: failed.zero?, results: results, succeeded: succeeded, failed: failed, total: files.size }
          end

          def batch_download(files:, local_dir:, **)
            results = files.map do |remote_path|
              filename   = File.basename(remote_path)
              local_path = File.join(local_dir, filename)
              download(remote_path: remote_path, local_path: local_path, **)
            end
            succeeded = results.count { |r| r[:success] }
            failed    = results.count { |r| !r[:success] }
            { success: failed.zero?, results: results, succeeded: succeeded, failed: failed, total: files.size }
          end

          def sync(local_dir:, remote_dir:, direction: :upload, **)
            case direction.to_sym
            when :upload
              sync_upload(local_dir: local_dir, remote_dir: remote_dir, **)
            when :download
              sync_download(local_dir: local_dir, remote_dir: remote_dir, **)
            else
              { success: false, error: "unknown direction: #{direction}" }
            end
          end

          private

          def sync_upload(local_dir:, remote_dir:, **)
            files = Dir.glob(File.join(local_dir, '*')).select { |f| File.file?(f) }
            result = batch_upload(files: files, remote_dir: remote_dir, **)
            result.merge(direction: :upload, local_dir: local_dir, remote_dir: remote_dir)
          end

          def sync_download(local_dir:, remote_dir:, **)
            dir_result = list(remote_path: remote_dir, **)
            return dir_result unless dir_result[:success]

            remote_files = dir_result[:entries]
                           .reject { |e| e[:name].start_with?('.') }
                           .map { |e| "#{remote_dir}/#{e[:name]}" }
            result = batch_download(files: remote_files, local_dir: local_dir, **)
            result.merge(direction: :download, local_dir: local_dir, remote_dir: remote_dir)
          end

          include Legion::Extensions::Helpers::Lex if defined?(Legion::Extensions::Helpers) &&
                                                      Legion::Extensions::Helpers.const_defined?(:Lex)
        end
      end
    end
  end
end
