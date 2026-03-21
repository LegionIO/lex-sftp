# frozen_string_literal: true

RSpec.describe Legion::Extensions::Sftp::Runners::FileOps do
  let(:runner)    { Object.new.extend(described_class) }
  let(:mock_sftp) { double('Net::SFTP::Session') }

  before do
    allow(runner).to receive(:connection).and_return(mock_sftp)
  end

  describe '#upload' do
    it 'uploads file and returns success hash' do
      allow(mock_sftp).to receive(:upload!).with('/local/hl7_message.hl7', '/remote/inbound/hl7_message.hl7')
      result = runner.upload(local_path: '/local/hl7_message.hl7', remote_path: '/remote/inbound/hl7_message.hl7')
      expect(result[:success]).to be true
      expect(result[:local_path]).to eq('/local/hl7_message.hl7')
      expect(result[:remote_path]).to eq('/remote/inbound/hl7_message.hl7')
    end

    it 'returns failure hash on error' do
      allow(mock_sftp).to receive(:upload!).and_raise(RuntimeError, 'connection refused')
      result = runner.upload(local_path: '/local/file.hl7', remote_path: '/remote/file.hl7')
      expect(result[:success]).to be false
      expect(result[:error]).to eq('connection refused')
    end

    it 'includes both paths in failure hash' do
      allow(mock_sftp).to receive(:upload!).and_raise(RuntimeError, 'permission denied')
      result = runner.upload(local_path: '/local/file.hl7', remote_path: '/remote/file.hl7')
      expect(result[:local_path]).to eq('/local/file.hl7')
      expect(result[:remote_path]).to eq('/remote/file.hl7')
    end
  end

  describe '#download' do
    it 'downloads file and returns success hash' do
      allow(mock_sftp).to receive(:download!).with('/remote/outbound/results.hl7', '/local/results.hl7')
      result = runner.download(remote_path: '/remote/outbound/results.hl7', local_path: '/local/results.hl7')
      expect(result[:success]).to be true
      expect(result[:remote_path]).to eq('/remote/outbound/results.hl7')
      expect(result[:local_path]).to eq('/local/results.hl7')
    end

    it 'returns failure hash on error' do
      allow(mock_sftp).to receive(:download!).and_raise(RuntimeError, 'no such file')
      result = runner.download(remote_path: '/remote/missing.hl7', local_path: '/local/missing.hl7')
      expect(result[:success]).to be false
      expect(result[:error]).to eq('no such file')
    end
  end

  describe '#delete' do
    it 'deletes file and returns success hash' do
      allow(mock_sftp).to receive(:remove!).with('/remote/archive/old_edi.x12')
      result = runner.delete(remote_path: '/remote/archive/old_edi.x12')
      expect(result[:success]).to be true
      expect(result[:remote_path]).to eq('/remote/archive/old_edi.x12')
    end

    it 'returns failure hash on error' do
      allow(mock_sftp).to receive(:remove!).and_raise(RuntimeError, 'permission denied')
      result = runner.delete(remote_path: '/remote/locked.hl7')
      expect(result[:success]).to be false
      expect(result[:error]).to eq('permission denied')
    end
  end

  describe '#rename' do
    it 'renames file and returns success hash' do
      allow(mock_sftp).to receive(:rename!).with('/remote/inbound/file.tmp', '/remote/inbound/file.hl7')
      result = runner.rename(old_path: '/remote/inbound/file.tmp', new_path: '/remote/inbound/file.hl7')
      expect(result[:success]).to be true
      expect(result[:old_path]).to eq('/remote/inbound/file.tmp')
      expect(result[:new_path]).to eq('/remote/inbound/file.hl7')
    end

    it 'returns failure hash on error' do
      allow(mock_sftp).to receive(:rename!).and_raise(RuntimeError, 'destination exists')
      result = runner.rename(old_path: '/remote/a.hl7', new_path: '/remote/b.hl7')
      expect(result[:success]).to be false
      expect(result[:error]).to eq('destination exists')
    end
  end

  describe '#stat' do
    let(:mock_attrs) do
      double('Net::SFTP::Protocol::V01::Attributes', size: 1024, mtime: 1_700_000_000, permissions: 0o644)
    end

    it 'returns file attributes' do
      allow(mock_sftp).to receive(:stat!).with('/remote/fhir_bundle.json').and_return(mock_attrs)
      result = runner.stat(remote_path: '/remote/fhir_bundle.json')
      expect(result[:success]).to be true
      expect(result[:size]).to eq(1024)
      expect(result[:mtime]).to eq(1_700_000_000)
      expect(result[:permissions]).to eq(0o644)
    end

    it 'returns failure hash on error' do
      allow(mock_sftp).to receive(:stat!).and_raise(RuntimeError, 'no such file')
      result = runner.stat(remote_path: '/remote/missing.json')
      expect(result[:success]).to be false
      expect(result[:error]).to eq('no such file')
    end

    it 'includes remote_path in result' do
      allow(mock_sftp).to receive(:stat!).with('/remote/fhir_bundle.json').and_return(mock_attrs)
      result = runner.stat(remote_path: '/remote/fhir_bundle.json')
      expect(result[:remote_path]).to eq('/remote/fhir_bundle.json')
    end
  end
end
