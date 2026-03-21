# frozen_string_literal: true

require_relative 'lib/legion/extensions/sftp/version'

Gem::Specification.new do |spec|
  spec.name          = 'lex-sftp'
  spec.version       = Legion::Extensions::Sftp::VERSION
  spec.authors       = ['Esity']
  spec.email         = ['matthewdiverson@gmail.com']

  spec.summary       = 'LEX::SFTP'
  spec.description   = 'LEX::SFTP — SFTP file transfer for LegionIO (healthcare HL7, EDI, FHIR)'
  spec.homepage      = 'https://github.com/LegionIO/lex-sftp'
  spec.license       = 'MIT'
  spec.required_ruby_version = '>= 3.4'

  spec.metadata['homepage_uri']        = spec.homepage
  spec.metadata['source_code_uri']     = 'https://github.com/LegionIO/lex-sftp'
  spec.metadata['documentation_uri']   = 'https://github.com/LegionIO/lex-sftp'
  spec.metadata['changelog_uri']       = 'https://github.com/LegionIO/lex-sftp'
  spec.metadata['bug_tracker_uri']     = 'https://github.com/LegionIO/lex-sftp/issues'
  spec.metadata['rubygems_mfa_required'] = 'true'

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    `git ls-files -z`.split("\x0").reject { |f| f.match(%r{^(test|spec|features)/}) }
  end

  spec.require_paths = ['lib']

  spec.add_dependency 'net-sftp', '~> 4.0'
end
