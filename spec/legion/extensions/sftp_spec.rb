# frozen_string_literal: true

RSpec.describe Legion::Extensions::Sftp do
  it 'has a version number' do
    expect(Legion::Extensions::Sftp::VERSION).not_to be_nil
  end

  it 'version is a string' do
    expect(Legion::Extensions::Sftp::VERSION).to be_a(String)
  end

  it 'version matches semver format' do
    expect(Legion::Extensions::Sftp::VERSION).to match(/\A\d+\.\d+\.\d+\z/)
  end
end
