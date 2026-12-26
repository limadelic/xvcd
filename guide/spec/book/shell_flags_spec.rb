require_relative '../spec_helper'
require 'json'
require 'open3'

describe 'the flags of the shell commands' do
  let(:theme) { File.expand_path('../../docs/theme', __dir__) }
  let(:helpers) { File.expand_path('../helpers', __dir__) }

  before do
    found = system('node', '-v', out: File::NULL, err: File::NULL)
    skip 'node is not on this machine' unless found
  end

  def js(name)
    File.read(File.join(theme, "#{name}.js"))
  end

  def helper(name)
    File.read(File.join(helpers, "#{name}.js"))
  end

  def answer(line)
    code = [helper('shell'), js('tape'), js('shell'), js('theme')]
    code << "type('#{line}')" << 'console.log(JSON.stringify(result()))'
    out, status = Open3.capture2('node', '-', stdin_data: code.join("\n"))
    expect(status).to be_success
    JSON.parse(out)['last'].delete_prefix("dude:~$ #{line}")
  end

  it 'lists the contents for ls -la as for ls' do
    expect(answer('ls -la')).to eq(answer('ls'))
    expect(answer('ls -la')).not_to include('No such file')
  end

  it 'lists the contents for ls -l and ls -a as for ls' do
    expect(answer('ls -l')).to eq(answer('ls'))
    expect(answer('ls -a')).to eq(answer('ls'))
  end

  it 'lists one folder for ls -la with a name as for ls with the name' do
    expect(answer('ls -la one')).to eq(answer('ls one'))
  end

  it 'still says a name is not there for ls -la with a wrong name' do
    missing = 'ls: nowhere: No such file or directory'
    expect(answer('ls -la nowhere')).to eq(missing)
  end

  it 'searches a flag of grep as a word' do
    expect(answer('grep --model')).to include('--model')
  end

  it 'takes a flag of cd as no word' do
    expect(answer('cd -l')).to eq('')
  end

  it 'takes a flag of cat as no word' do
    expect(answer('cat -n')).to eq('usage: cat file')
  end

  it 'takes a lone dash of cd as a word' do
    expect(answer('cd -')).to eq('cd: no such directory: -')
  end

  it 'keeps a lone dash of cat as a word' do
    expect(answer('cat -')).to eq('cat: -: No such file or directory')
  end
end
