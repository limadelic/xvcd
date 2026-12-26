require_relative '../spec_helper'
require_relative '../../book/pages'
require 'json'
require 'open3'

describe 'the answer to a command the book has no take for' do
  let(:theme) { File.expand_path('../../docs/theme', __dir__) }
  let(:helper) { File.expand_path('../helpers/say.js', __dir__) }
  let(:none) do
    'This command has no recorded output here. Type it in your own terminal.'
  end
  let(:screen) do
    'This command opens a full screen, so it has no recorded output here. ' \
      'Type it in your own terminal.'
  end

  let(:fronts) do
    text = File.read(File.expand_path('../../text/clear.md', __dir__))
    html = Book::Pages.html(text, front: true)
    html.scan(%r{<span class="front [^"]*">[^<]*</span>([^<\n]*)}).flatten
      .map(&:strip).reject(&:empty?)
  end

  def script(commands)
    files = %w[tape search shell].map { File.read("#{theme}/#{_1}.js") }
    call = "console.log(JSON.stringify(#{commands.to_json}.map(reply)))"
    ["const FRONTS = #{fronts.to_json};", File.read(helper), *files, call]
      .join("\n")
  end

  def reply(*commands)
    out, status = Open3.capture2('node', '-', stdin_data: script(commands))
    expect(status).to be_success
    JSON.parse(out).last
  end

  before do
    found = system('node', '-v', out: File::NULL, err: File::NULL)
    skip 'node is not on this machine' unless found
  end

  ['ruby -v', 'mkdir demo', '/color blue', '! dude local new'].each do |line|
    it "says so for #{line}, which the book shows with no take" do
      expect(reply(line)).to include('text' => none)
    end
  end

  it 'says the screen for dude yolo, which opens a whole screen' do
    expect(reply('dude yolo')).to include('text' => screen)
  end

  it 'says a word the book does not have is not a command' do
    expect(reply('ruby -x')).to include(
      'text' => 'dude: command not found: ruby'
    )
    expect(reply('banana')).to include(
      'text' => 'dude: command not found: banana'
    )
  end

  it 'goes on to the next file as before' do
    expect(reply('next')).to include(
      'text' => 'This is the end of Part 1. Type home to go to the start.'
    )
  end

  it 'still searches for a /word that is no line of the book' do
    expect(reply('/word')).to include('prompt' => '/word', 'added' => 0)
  end

  it 'says the line for a book command with no search open' do
    expect(reply('git init')).to include('text' => none)
  end

  it 'opens the first hit for a book command in an open search' do
    expect(reply('/git', 'git init')).not_to include('text' => none)
  end
end
