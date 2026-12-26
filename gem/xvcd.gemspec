require_relative 'lib/xvcd/version'

Gem::Specification.new do |spec|
  spec.name = 'xvcd'
  spec.version = Xvcd::VERSION
  spec.authors = ['limadelic']
  spec.summary = "The Dude's Guide to Extreme Vibe Coding, " \
                 'with a real shell in the page.'
  spec.homepage = 'https://xvcd.org/'
  spec.required_ruby_version = '>= 3.3'
  spec.files = Dir['{bin,lib}/**/*'].select { File.file?(_1) }
  spec.bindir = 'bin'
  spec.executables = ['xvcd']
  spec.metadata = {
    'source_code_uri' => 'https://github.com/limadelic/xvcd',
    'rubygems_mfa_required' => 'true'
  }
end
