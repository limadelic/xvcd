require 'tmpdir'
require_relative '../../book/edition'

RSpec.describe Book::Edition do
  let(:env) do
    {
      'GIT_AUTHOR_NAME' => 'fixture', 'GIT_COMMITTER_NAME' => 'fixture',
      'GIT_AUTHOR_EMAIL' => 'fixture@example.com',
      'GIT_COMMITTER_EMAIL' => 'fixture@example.com',
      'GIT_AUTHOR_DATE' => '2026-01-02T10:00:00',
      'GIT_COMMITTER_DATE' => '2026-01-02T10:00:00'
    }
  end

  it 'gives the date of the last commit of the folder' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'a.md'), 'a')
      git = ['git', '-C', dir, '-c', 'commit.gpgsign=false']
      system(env, *git, 'init', '-q')
      system(env, *git, 'add', 'a.md')
      system(env, *git, 'commit', '-qm', 'Add a')

      expect(described_class.new(dir).date).to eq '2026-01-02'
    end
  end
end
