require 'open3'

describe 'the specs that run git' do
  let(:guide) { File.expand_path('..', __dir__) }

  def files(repo)
    Dir.glob("#{repo}/**/*", File::FNM_DOTMATCH).select { File.file?(_1) }
      .to_h { [_1, File.binread(_1)] }
  end

  def repo(dir)
    system('git', 'init', '-q', dir, exception: true)
    git = File.join(dir, '.git')
    index = File.join(git, 'index')
    { 'GIT_DIR' => git, 'GIT_WORK_TREE' => dir, 'GIT_INDEX_FILE' => index }
  end

  it 'leave alone the repo that the environment names' do
    Dir.mktmpdir do |dir|
      env = repo(dir)
      before = files(dir)
      command = %w[bundle exec rspec spec/book/edition_spec.rb]
      output, status = Open3.capture2e(env, *command, chdir: guide)

      expect(status).to be_success, output
      expect(files(dir)).to eq before
    end
  end
end
