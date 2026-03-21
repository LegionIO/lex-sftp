# frozen_string_literal: true

RSpec.describe Legion::Extensions::Sftp::Client do
  describe '#initialize' do
    it 'stores opts' do
      client = described_class.new(host: 'sftp.example.com', user: 'upload')
      expect(client.opts).to include(host: 'sftp.example.com', user: 'upload')
    end

    it 'accepts empty opts' do
      client = described_class.new
      expect(client.opts).to eq({})
    end

    it 'stores password auth opts' do
      client = described_class.new(host: 'sftp.example.com', user: 'ftpuser', password: 'secret')
      expect(client.opts[:password]).to eq('secret')
    end

    it 'stores key_path auth opts' do
      client = described_class.new(host: 'sftp.example.com', key_path: '/home/user/.ssh/id_rsa')
      expect(client.opts[:key_path]).to eq('/home/user/.ssh/id_rsa')
    end
  end

  describe '#settings' do
    it 'returns options hash' do
      client = described_class.new(host: 'sftp.example.com')
      expect(client.settings).to eq({ options: { host: 'sftp.example.com' } })
    end
  end

  describe 'runner methods' do
    let(:client) { described_class.new(host: 'sftp.example.com', user: 'ftpuser') }

    it 'responds to file_ops methods' do
      expect(client).to respond_to(:upload, :download, :delete, :rename, :stat)
    end

    it 'responds to directory methods' do
      expect(client).to respond_to(:list, :mkdir, :rmdir, :entries)
    end

    it 'responds to transfer methods' do
      expect(client).to respond_to(:batch_upload, :batch_download, :sync)
    end

    it 'responds to connection method' do
      expect(client).to respond_to(:connection)
    end
  end

  describe '#connection' do
    it 'passes stored opts to Net::SFTP.start' do
      client    = described_class.new(host: 'sftp.example.com', user: 'ftpuser', port: 22)
      mock_sftp = double('Net::SFTP::Session')
      expect(Net::SFTP).to receive(:start)
        .with('sftp.example.com', 'ftpuser', hash_including(port: 22))
        .and_return(mock_sftp)
      result = client.connection
      expect(result).to eq(mock_sftp)
    end

    it 'allows overriding opts at call time' do
      client    = described_class.new(host: 'sftp.example.com', user: 'ftpuser')
      mock_sftp = double('Net::SFTP::Session')
      expect(Net::SFTP).to receive(:start)
        .with('sftp2.example.com', 'ftpuser', hash_including(port: 22))
        .and_return(mock_sftp)
      client.connection(host: 'sftp2.example.com')
    end
  end
end
