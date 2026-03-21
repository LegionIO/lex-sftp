# frozen_string_literal: true

RSpec.describe Legion::Extensions::Sftp::Helpers::Connection do
  let(:runner) { Object.new.extend(described_class) }
  let(:mock_sftp) { double('Net::SFTP::Session') }

  describe '#connection' do
    it 'calls Net::SFTP.start with host and user' do
      expect(Net::SFTP).to receive(:start)
        .with('sftp.example.com', 'ftpuser', hash_including(port: 22))
        .and_return(mock_sftp)
      result = runner.connection(host: 'sftp.example.com', user: 'ftpuser')
      expect(result).to eq(mock_sftp)
    end

    it 'passes password when provided' do
      expect(Net::SFTP).to receive(:start)
        .with('sftp.example.com', 'ftpuser', hash_including(password: 'secret'))
        .and_return(mock_sftp)
      runner.connection(host: 'sftp.example.com', user: 'ftpuser', password: 'secret')
    end

    it 'passes keys when key_path is provided' do
      expect(Net::SFTP).to receive(:start)
        .with('sftp.example.com', 'ftpuser', hash_including(keys: ['/home/user/.ssh/id_rsa']))
        .and_return(mock_sftp)
      runner.connection(host: 'sftp.example.com', user: 'ftpuser', key_path: '/home/user/.ssh/id_rsa')
    end

    it 'passes key_data when provided' do
      expect(Net::SFTP).to receive(:start)
        .with('sftp.example.com', 'ftpuser', hash_including(key_data: ['-----BEGIN RSA PRIVATE KEY-----']))
        .and_return(mock_sftp)
      runner.connection(host: 'sftp.example.com', user: 'ftpuser', key_data: '-----BEGIN RSA PRIVATE KEY-----')
    end

    it 'uses default port 22' do
      expect(Net::SFTP).to receive(:start)
        .with('sftp.example.com', 'ftpuser', hash_including(port: 22))
        .and_return(mock_sftp)
      runner.connection(host: 'sftp.example.com', user: 'ftpuser')
    end

    it 'uses custom port when specified' do
      expect(Net::SFTP).to receive(:start)
        .with('sftp.example.com', 'ftpuser', hash_including(port: 2222))
        .and_return(mock_sftp)
      runner.connection(host: 'sftp.example.com', user: 'ftpuser', port: 2222)
    end

    it 'uses default timeout 30' do
      expect(Net::SFTP).to receive(:start)
        .with('sftp.example.com', 'ftpuser', hash_including(timeout: 30))
        .and_return(mock_sftp)
      runner.connection(host: 'sftp.example.com', user: 'ftpuser')
    end

    it 'uses custom timeout when specified' do
      expect(Net::SFTP).to receive(:start)
        .with('sftp.example.com', 'ftpuser', hash_including(timeout: 60))
        .and_return(mock_sftp)
      runner.connection(host: 'sftp.example.com', user: 'ftpuser', timeout: 60)
    end

    it 'sets non_interactive to true' do
      expect(Net::SFTP).to receive(:start)
        .with('sftp.example.com', 'ftpuser', hash_including(non_interactive: true))
        .and_return(mock_sftp)
      runner.connection(host: 'sftp.example.com', user: 'ftpuser')
    end

    it 'does not include password key when no password given' do
      expect(Net::SFTP).to receive(:start) do |_host, _user, **opts|
        expect(opts).not_to have_key(:password)
        mock_sftp
      end
      runner.connection(host: 'sftp.example.com', user: 'ftpuser')
    end
  end
end
