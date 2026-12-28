require_relative '../spec_helper'
require_relative '../../book/pages'
require 'cgi'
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
    front = %r{<span class="front [^"]*">([^<]*)</span>(.*?)}m
    stop = %r{(?=</code>|<span class="front|\z)}
    found = html.scan(/#{front}#{stop}/)
    found.map { |text, rest| [CGI.unescapeHTML(text), siblings(rest)] }
  end

  def siblings(rest)
    piece = %r{<span class="([^"]*)">([^<]*)</span>|([^<]+)}
    rest.scan(piece).map do |cls, span, text|
      cls ? [CGI.unescapeHTML(span), cls] : [CGI.unescapeHTML(text), '']
    end
  end

  def script(commands, lines = fronts)
    files = %w[tape search shell].map { File.read("#{theme}/#{_1}.js") }
    call = "console.log(JSON.stringify(#{commands.to_json}.map(reply)))"
    ["const FRONTS = #{lines.to_json};", File.read(helper), *files, call]
      .join("\n")
  end

  def reply(*commands, lines: fronts)
    out, status = Open3.capture2(
      'node', '-',
      stdin_data: script(commands, lines)
    )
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

  describe 'a line with a word span behind the front' do
    let(:lines) do
      first = [[' ls ', ''], ['-la', 'word'], ["\n", '']]
      first += [['>', 'front session'], [' ruby -v', '']]
      [['dude:~$', first], ['>', [[' ruby -v', '']]]]
    end

    it 'gives the whole first line as said, flags included' do
      expect(reply('ls -la', lines: lines)).to include('text' => none)
    end

    it 'gives the second line of the same block as said too' do
      expect(reply('ruby -v', lines: lines)).to include('text' => none)
    end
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
