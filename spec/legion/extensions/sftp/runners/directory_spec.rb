# frozen_string_literal: true

RSpec.describe Legion::Extensions::Sftp::Runners::Directory do
  let(:runner)    { Object.new.extend(described_class) }
  let(:mock_sftp) { double('Net::SFTP::Session') }
  let(:mock_dir)  { double('Net::SFTP::Operations::Dir') }

  before do
    allow(runner).to receive(:connection).and_return(mock_sftp)
    allow(mock_sftp).to receive(:dir).and_return(mock_dir)
  end

  def make_entry(name, size: 512, mtime: 1_700_000_000, permissions: 0o644)
    attrs    = double('attrs', size: size, mtime: mtime, permissions: permissions)
    longname = "-rw-r--r-- 1 ftpuser ftpgroup #{size} Jan 01 00:00 #{name}"
    double('entry', name: name, longname: longname, attributes: attrs)
  end

  describe '#list' do
    it 'returns directory entries' do
      entries = [make_entry('ADT_A01_20240101.hl7'), make_entry('ORM_O01_20240101.hl7')]
      allow(mock_dir).to receive(:entries).with('/remote/inbound').and_return(entries)
      result = runner.list(remote_path: '/remote/inbound')
      expect(result[:success]).to be true
      expect(result[:count]).to eq(2)
      expect(result[:entries].first[:name]).to eq('ADT_A01_20240101.hl7')
    end

    it 'includes entry attributes' do
      entries = [make_entry('bundle.json', size: 2048, mtime: 1_700_100_000, permissions: 0o644)]
      allow(mock_dir).to receive(:entries).with('/remote/fhir').and_return(entries)
      result = runner.list(remote_path: '/remote/fhir')
      entry = result[:entries].first
      expect(entry[:size]).to eq(2048)
      expect(entry[:mtime]).to eq(1_700_100_000)
      expect(entry[:permissions]).to eq(0o644)
    end

    it 'returns failure hash on error' do
      allow(mock_dir).to receive(:entries).and_raise(RuntimeError, 'no such directory')
      result = runner.list(remote_path: '/remote/missing')
      expect(result[:success]).to be false
      expect(result[:error]).to eq('no such directory')
    end

    it 'includes remote_path in result' do
      allow(mock_dir).to receive(:entries).with('/remote/inbound').and_return([])
      result = runner.list(remote_path: '/remote/inbound')
      expect(result[:remote_path]).to eq('/remote/inbound')
    end
  end

  describe '#mkdir' do
    it 'creates directory and returns success hash' do
      allow(mock_sftp).to receive(:mkdir!).with('/remote/outbound/2024')
      result = runner.mkdir(remote_path: '/remote/outbound/2024')
      expect(result[:success]).to be true
      expect(result[:remote_path]).to eq('/remote/outbound/2024')
    end

    it 'returns failure hash on error' do
      allow(mock_sftp).to receive(:mkdir!).and_raise(RuntimeError, 'directory exists')
      result = runner.mkdir(remote_path: '/remote/existing')
      expect(result[:success]).to be false
      expect(result[:error]).to eq('directory exists')
    end
  end

  describe '#rmdir' do
    it 'removes directory and returns success hash' do
      allow(mock_sftp).to receive(:rmdir!).with('/remote/archive/2023')
      result = runner.rmdir(remote_path: '/remote/archive/2023')
      expect(result[:success]).to be true
      expect(result[:remote_path]).to eq('/remote/archive/2023')
    end

    it 'returns failure hash on error' do
      allow(mock_sftp).to receive(:rmdir!).and_raise(RuntimeError, 'directory not empty')
      result = runner.rmdir(remote_path: '/remote/nonempty')
      expect(result[:success]).to be false
      expect(result[:error]).to eq('directory not empty')
    end
  end

  describe '#entries' do
    before do
      entries = [
        make_entry('ADT_A01.hl7'),
        make_entry('ORM_O01.hl7'),
        make_entry('bundle.json')
      ]
      allow(mock_dir).to receive(:entries).with('/remote/inbound').and_return(entries)
    end

    it 'returns all entries when no pattern given' do
      result = runner.entries(remote_path: '/remote/inbound')
      expect(result[:count]).to eq(3)
    end

    it 'filters entries by pattern' do
      result = runner.entries(remote_path: '/remote/inbound', pattern: '*.hl7')
      expect(result[:count]).to eq(2)
      expect(result[:entries].map { |e| e[:name] }).to include('ADT_A01.hl7', 'ORM_O01.hl7')
    end

    it 'includes pattern in result' do
      result = runner.entries(remote_path: '/remote/inbound', pattern: '*.json')
      expect(result[:pattern]).to eq('*.json')
    end

    it 'returns failure hash when list fails' do
      allow(mock_dir).to receive(:entries).and_raise(RuntimeError, 'access denied')
      result = runner.entries(remote_path: '/remote/inbound')
      expect(result[:success]).to be false
    end
  end
end
