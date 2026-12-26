require_relative '../spec_helper'
require_relative '../../book/plan'
require 'json'

describe 'the chapters of the Matrix page' do
  let(:chapters) do
    {
      'Chapter 2: Bar' => ['Brain', 'Sun and moon', 'Models'],
      'Chapter 3: Rules' => ['Global', 'Local', 'Eli'],
      'Chapter 4: Abide' => ['Minion', 'Recap', 'Hooks']
    }
  end
  let(:topics) { chapters.values.flatten }
  let(:matrix) do
    Book::Plan.new(File.expand_path('../../index.yml', __dir__))
  end
  let(:text) { File.read(File.expand_path('../../text/clear.md', __dir__)) }
  let(:shell) do
    File.read(File.expand_path('../../docs/theme/shell.js', __dir__))
  end

  it 'has each chapter with its topics in the Matrix plan' do
    chapters.each { |name, items| expect(matrix.chapters[name]).to eq(items) }
  end

  it 'keeps the topics of the chapters in the switch' do
    expect(matrix.topics).to include(*topics)
  end

  it 'puts the chapters in order in the Matrix text, with no tape marks' do
    heads = ['# Chapter 1: Bootstrap', *chapters.keys.map { "# #{_1}" }]
    places = heads.map { text.index(_1) }
    expect(places).not_to include(nil)
    expect(places).to eq(places.sort)
    expect(text).not_to include('TAPE')
  end

  it 'has an answer for every dude ls of the chapters' do
    file = File.expand_path('../../tapes.json', __dir__)
    steps = JSON.parse(File.read(file)).values.flatten.select do |step|
      topics.include?(step['topic'])
    end
    ls = steps.select { _1['command'] == 'dude ls' }
    answers = ls.map { |step| step['pieces'].map(&:last).join.strip }
    expect(answers).not_to be_empty
    expect(answers).not_to include('')
  end

  it 'files every tape under a topic of the page' do
    file = File.expand_path('../../tapes.json', __dir__)
    filed = JSON.parse(File.read(file)).values.flatten.map { _1['topic'] }
    expect(filed - matrix.topics).to be_empty
  end

  it 'ends the book on the Matrix page' do
    expect(shell).to include(
      'This is the end of Part 1. Type home to go to the start.'
    )
    expect(shell).not_to include("The rest isn't in here yet")
  end
end
