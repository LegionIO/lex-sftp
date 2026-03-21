# frozen_string_literal: true

RSpec.describe Legion::Extensions::Sftp::Runners::Transfer do
  let(:runner)    { Object.new.extend(described_class) }
  let(:mock_sftp) { double('Net::SFTP::Session') }
  let(:mock_dir)  { double('Net::SFTP::Operations::Dir') }

  before do
    allow(runner).to receive(:connection).and_return(mock_sftp)
    allow(mock_sftp).to receive(:dir).and_return(mock_dir)
    # Transfer delegates to upload/download (FileOps) and list (Directory).
    # Stub those methods since Transfer is tested in isolation.
    allow(runner).to receive(:upload) do |local_path:, remote_path:, **|
      { success: true, local_path: local_path, remote_path: remote_path }
    end
    allow(runner).to receive(:download) do |remote_path:, local_path:, **|
      { success: true, remote_path: remote_path, local_path: local_path }
    end
    allow(runner).to receive(:list) do |remote_path:, **|
      { success: true, remote_path: remote_path, entries: [], count: 0 }
    end
  end

  describe '#batch_upload' do
    it 'uploads all files and returns aggregate result' do
      result = runner.batch_upload(
        files:      ['/local/ADT_A01.hl7', '/local/ORM_O01.hl7'],
        remote_dir: '/remote/inbound'
      )
      expect(result[:success]).to be true
      expect(result[:total]).to eq(2)
      expect(result[:succeeded]).to eq(2)
      expect(result[:failed]).to eq(0)
    end

    it 'constructs remote path using basename' do
      expect(runner).to receive(:upload).with(
        local_path:  '/local/ADT_A01.hl7',
        remote_path: '/remote/inbound/ADT_A01.hl7'
      ).and_return({ success: true, local_path: '/local/ADT_A01.hl7', remote_path: '/remote/inbound/ADT_A01.hl7' })
      runner.batch_upload(files: ['/local/ADT_A01.hl7'], remote_dir: '/remote/inbound')
    end

    it 'reports partial failure when some uploads fail' do
      call_count = 0
      allow(runner).to receive(:upload) do |local_path:, remote_path:, **|
        call_count += 1
        if call_count == 2
          { success: false, local_path: local_path, remote_path: remote_path, error: 'connection dropped' }
        else
          { success: true, local_path: local_path, remote_path: remote_path }
        end
      end
      result = runner.batch_upload(
        files:      ['/local/file1.hl7', '/local/file2.hl7', '/local/file3.hl7'],
        remote_dir: '/remote/inbound'
      )
      expect(result[:success]).to be false
      expect(result[:succeeded]).to eq(2)
      expect(result[:failed]).to eq(1)
    end

    it 'returns results array with individual outcomes' do
      result = runner.batch_upload(files: ['/local/a.hl7', '/local/b.hl7'], remote_dir: '/remote/inbound')
      expect(result[:results]).to be_an(Array)
      expect(result[:results].size).to eq(2)
    end

    it 'returns success false when all uploads fail' do
      allow(runner).to receive(:upload).and_return({ success: false, error: 'unreachable' })
      result = runner.batch_upload(files: ['/local/a.hl7'], remote_dir: '/remote/inbound')
      expect(result[:success]).to be false
    end
  end

  describe '#batch_download' do
    it 'downloads all files and returns aggregate result' do
      result = runner.batch_download(
        files:     ['/remote/outbound/result1.hl7', '/remote/outbound/result2.hl7'],
        local_dir: '/local/downloads'
      )
      expect(result[:success]).to be true
      expect(result[:total]).to eq(2)
      expect(result[:succeeded]).to eq(2)
    end

    it 'constructs local path using basename' do
      expect(runner).to receive(:download).with(
        remote_path: '/remote/outbound/result1.hl7',
        local_path:  '/local/downloads/result1.hl7'
      ).and_return({ success: true, remote_path: '/remote/outbound/result1.hl7', local_path: '/local/downloads/result1.hl7' })
      runner.batch_download(files: ['/remote/outbound/result1.hl7'], local_dir: '/local/downloads')
    end

    it 'reports partial failure when some downloads fail' do
      call_count = 0
      allow(runner).to receive(:download) do |remote_path:, local_path:, **|
        call_count += 1
        if call_count == 1
          { success: false, remote_path: remote_path, local_path: local_path, error: 'no such file' }
        else
          { success: true, remote_path: remote_path, local_path: local_path }
        end
      end
      result = runner.batch_download(
        files:     ['/remote/missing.hl7', '/remote/present.hl7'],
        local_dir: '/local/downloads'
      )
      expect(result[:succeeded]).to eq(1)
      expect(result[:failed]).to eq(1)
    end

    it 'returns success false when all downloads fail' do
      allow(runner).to receive(:download).and_return({ success: false, error: 'unreachable' })
      result = runner.batch_download(files: ['/remote/a.hl7'], local_dir: '/local/downloads')
      expect(result[:success]).to be false
    end
  end

  describe '#sync' do
    context 'upload direction' do
      it 'syncs local files to remote' do
        allow(Dir).to receive(:glob).and_return(['/local/dir/file1.hl7', '/local/dir/file2.hl7'])
        allow(File).to receive(:file?).and_return(true)
        result = runner.sync(local_dir: '/local/dir', remote_dir: '/remote/inbound', direction: :upload)
        expect(result[:success]).to be true
        expect(result[:direction]).to eq(:upload)
      end

      it 'includes local_dir and remote_dir in result' do
        allow(Dir).to receive(:glob).and_return([])
        allow(File).to receive(:file?).and_return(false)
        result = runner.sync(local_dir: '/local/edi', remote_dir: '/remote/edi', direction: :upload)
        expect(result[:local_dir]).to eq('/local/edi')
        expect(result[:remote_dir]).to eq('/remote/edi')
      end

      it 'defaults direction to upload when not specified' do
        allow(Dir).to receive(:glob).and_return([])
        allow(File).to receive(:file?).and_return(false)
        result = runner.sync(local_dir: '/local/edi', remote_dir: '/remote/edi')
        expect(result[:direction]).to eq(:upload)
      end
    end

    context 'download direction' do
      let(:entry_result) do
        {
          success:     true,
          remote_path: '/remote/outbound',
          entries:     [
            { name: 'result1.hl7', size: 512, mtime: 1_700_000_000, permissions: 0o644 },
            { name: 'result2.hl7', size: 1024, mtime: 1_700_000_100, permissions: 0o644 }
          ],
          count:       2
        }
      end

      it 'syncs remote files to local' do
        allow(runner).to receive(:list).and_return(entry_result)
        result = runner.sync(local_dir: '/local/downloads', remote_dir: '/remote/outbound', direction: :download)
        expect(result[:success]).to be true
        expect(result[:direction]).to eq(:download)
      end

      it 'skips dot entries during download sync' do
        dot_result = entry_result.merge(
          entries: [
            { name: '.', size: 0, mtime: 0, permissions: 0o755 },
            { name: '..', size: 0, mtime: 0, permissions: 0o755 },
            { name: 'result.hl7', size: 512, mtime: 1_700_000_000, permissions: 0o644 }
          ],
          count:   3
        )
        allow(runner).to receive(:list).and_return(dot_result)
        result = runner.sync(local_dir: '/local/downloads', remote_dir: '/remote/outbound', direction: :download)
        expect(result[:total]).to eq(1)
      end

      it 'returns failure when list fails' do
        allow(runner).to receive(:list).and_return({ success: false, error: 'no such directory' })
        result = runner.sync(local_dir: '/local/downloads', remote_dir: '/remote/missing', direction: :download)
        expect(result[:success]).to be false
      end
    end

    context 'unknown direction' do
      it 'returns failure hash' do
        result = runner.sync(local_dir: '/local', remote_dir: '/remote', direction: :sideways)
        expect(result[:success]).to be false
        expect(result[:error]).to include('sideways')
      end
    end
  end
end
