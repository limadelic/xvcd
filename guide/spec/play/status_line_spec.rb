require_relative '../spec_helper'
require_relative '../../play/sandbox'
require_relative '../../play/status_line'
require_relative '../../play/world'

describe Play::StatusLine do
  def job(box, name, id)
    row = { name: name, sessionId: id }
    box.write(".claude/jobs/#{id}/state.json", JSON.generate(row))
  end

  def settings(box, command)
    line = { type: 'command', command: command }
    box.write('.claude/settings.json', JSON.generate(statusLine: line))
  end

  def script(box, body) = box.write('bar.sh', body)

  it 'runs the status line command with the session of the dude' do
    Play::Sandbox.open do |box|
      job(box, 'dude', 'dude-session')
      settings(box, 'sh bar.sh')
      script(box, "cat > stdin.json\n")
      described_class.new(box, 'dude').run
      input = JSON.parse(box.read('stdin.json'))
      expect(input['session_id']).to eq 'dude-session'
      expect(input.dig('context_window', 'used_percentage')).to eq 55
    end
  end

  it 'runs from the before hook of a step' do
    Play::Sandbox.open do |box|
      job(box, 'dude', 'dude-session')
      settings(box, 'sh bar.sh')
      script(box, "cat > stdin.json\n")
      hooks = { 'dude bar' => { 'status_line' => 'dude' } }
      Play::World.new(box, nil, hooks).prepare(nil, 'dude bar')
      expect(JSON.parse(box.read('stdin.json'))['session_id'])
        .to eq 'dude-session'
    end
  end

  it 'fails with a clear line when there is no status line' do
    Play::Sandbox.open do |box|
      box.write('.claude/settings.json', '{}')
      expect { described_class.new(box, 'dude').run }
        .to raise_error(/dude: no statusLine in .claude\/settings.json/)
    end
  end

  it 'fails when the status line command exits with an error' do
    Play::Sandbox.open do |box|
      job(box, 'dude', 'dude-session')
      settings(box, 'sh bar.sh')
      script(box, "echo broke\nexit 3\n")
      expect { described_class.new(box, 'dude').run }
        .to raise_error(/dude: status line exits 3\nbroke/)
    end
  end
end
