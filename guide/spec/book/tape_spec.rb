require_relative '../spec_helper'
require 'json'
require 'open3'

describe 'the tape play rule' do
  let(:lib) { File.expand_path('../../docs/theme/tape.js', __dir__) }
  let(:tapes) { File.expand_path('../../tapes.json', __dir__) }
  let(:script) do
    <<~'JS'
      const fs = require('fs');
      const [tapes, lib, sessions] = process.argv.slice(1);
      const api = new Function(fs.readFileSync(lib, 'utf8') + '\nreturn { tapeRun, tapeStart, tapeStep };')();
      const run = api.tapeRun(JSON.parse(fs.readFileSync(tapes, 'utf8')));
      const played = session => {
        let place = api.tapeStart(run), mark = null;
        for (const typed of session) {
          const step = api.tapeStep(run, place, typed);
          if (!step) return null;
          mark = step.take.mark;
          place = step.place;
        }
        return mark;
      };
      console.log(JSON.stringify(JSON.parse(sessions).map(played)));
    JS
  end

  before do
    skip 'node is not on this machine' unless node?
  end

  def node?
    system('node', '-v', out: File::NULL, err: File::NULL)
  end

  def marks(*sessions)
    out, = Open3.capture2('node', '-e', script, tapes, lib, sessions.to_json)
    JSON.parse(out)
  end

  def play(*typed)
    marks(typed).first
  end

  {
    'ls at the start plays mark 6' =>
      [['dude ls'], '6'],
    'new plays mark 5' =>
      [['dude new'], '5'],
    'new, ls plays the ls after it' =>
      [['dude new', 'dude ls'], '5'],
    'new, off, ls plays the ls after off' =>
      [['dude new', 'dude off', 'dude ls'], '8'],
    'rm, ls plays the ls after rm' =>
      [['dude rm', 'dude ls'], '15'],
    'rm, -rm, ls plays the ls after -rm' =>
      [['dude rm', 'dude -rm', 'dude ls'], '16'],
    'walter off twice plays its one take' =>
      [['dude walter off', 'dude walter off'], '12'],
    'on walter, ls plays the ls after it' =>
      [['dude on walter', 'dude ls'], '12'],
    'new walter color blue plays mark 11' =>
      [['dude new walter color blue'], '11'],
    'more than one space counts as one' =>
      [['dude  ls'], '6'],
    'a command with no take after the place plays the last one before' =>
      [['dude walter off', 'dude new'], '5'],
    'a command plays its own take, not the ls after it' =>
      [['dude new', 'dude new'], '5'],
    'a command with no take plays nothing' =>
      [['dude eli new'], nil]
  }.each do |name, (typed, mark)|
    it name do
      expect(play(*typed)).to eq(mark)
    end
  end

  it 'keeps the place on a ls, so a second ls plays the same take' do
    expect(play('dude new', 'dude ls', 'dude ls')).to eq('5')
  end
end
