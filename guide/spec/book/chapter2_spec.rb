require_relative '../spec_helper'
require_relative '../../book/plan'
require 'json'

describe 'Chapter 2 on the Matrix page' do
  let(:matrix) do
    Book::Plan.new(File.expand_path('../../index_matrix.yml', __dir__))
  end
  let(:text) { File.read(File.expand_path('../../text/matrix.md', __dir__)) }
  let(:shell) do
    File.read(File.expand_path('../../docs/theme/shell.js', __dir__))
  end

  it 'has Chapter 2 with its topics in the Matrix plan' do
    expect(matrix.chapters['Chapter 2: Bar']).to eq(
      ['Brain', 'Sun and moon', 'Models']
    )
  end

  it 'keeps the topics of Chapter 2 in the switch' do
    expect(matrix.topics).to include('Brain', 'Sun and moon', 'Models')
  end

  it 'puts Chapter 2 after Chapter 1 in the Matrix text' do
    chapter1 = text.index('# Chapter 1: Bootstrap')
    expect(text.index('# Chapter 2: Bar')).to be > chapter1
  end

  it 'shows no tape marks in the Matrix text' do
    expect(text).not_to include('TAPE')
  end

  it 'points the end of Chapter 2 to Chapter 3 in the plain book' do
    expect(shell).to include("'Chapter 3'", 'index.html#global')
    expect(shell).not_to include("'Chapter 2'")
  end

  it 'has an answer for every dude ls of Chapter 2' do
    file = File.expand_path('../../tapes.json', __dir__)
    steps = JSON.parse(File.read(file)).values.flatten.select do |step|
      ['Brain', 'Sun and moon', 'Models'].include?(step['topic'])
    end
    ls = steps.select { _1['command'] == 'dude ls' }
    answers = ls.map { |step| step['pieces'].map(&:last).join.strip }
    expect(answers).not_to be_empty
    expect(answers).not_to include('')
  end
end
