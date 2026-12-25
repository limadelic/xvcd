require_relative '../spec_helper'
require 'json'
require 'open3'

describe 'the shell of the matrix text' do
  def read(file)
    File.read(File.expand_path(file, __dir__))
  end

  def scripts
    %w[tape shell theme].map { |name| read("../../docs/theme/#{name}.js") }
  end

  def play(*moves)
    finish = 'settled().then(() => console.log(JSON.stringify(result())))'
    code = [read('../helpers/shell.js'), *scripts, *moves, finish].join("\n")
    JSON.parse(Open3.capture2('node', '-', stdin_data: code).first)
  end

  %w[exit classic blue].each do |word|
    it "goes to the paper book of the same text and topic on #{word}" do
      expect(play("type('next')", "type('#{word}')")).to include(
        'page' => 'matrix.html', 'hash' => '#one',
        'theme' => 'classic', 'saved' => 'classic'
      )
    end
  end

  context 'after paper, matrix, paper and matrix' do
    let(:turns) { %w[paper() matrix() paper() matrix()] }

    it 'still plays the tapes, each in its turn' do
      expect(play(*turns, "type('dude ls')")['last']).to end_with('one dude')
      last = play("type('dude ls')", *turns, "type('dude new')")['last']
      expect(last).to end_with('two dudes')
    end

    it 'still reads the next file' do
      expect(play(*turns, "type('next')")['last']).to include('First')
      again = play("type('next')", *turns, "type('next')")
      expect(again).to include('hash' => '#two', 'theme' => 'matrix')
    end

    it 'starts at the page the paper shows' do
      turn = "location.hash = '#two'"
      expect(play('paper()', turn, 'matrix()')['last']).to include('Second')
    end
  end
end
