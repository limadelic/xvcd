require_relative '../spec_helper'
require 'json'
require 'open3'

describe 'Back and Forward in the shell' do
  let(:shell) { File.expand_path('../../docs/theme/shell.js', __dir__) }
  let(:tape) { File.expand_path('../../docs/theme/tape.js', __dir__) }
  let(:helper) { File.expand_path('../helpers/shell.js', __dir__) }
  let(:setup) do
    <<~JS
      byId.screen.scrollTop = 0;
      const place = () => byId.log.children.forEach((b, i) => (b.getBoundingClientRect = () => ({ top: 100 + 300 * i - byId.screen.scrollTop })));
      const typed = line => { place(); type(line); place(); };
      const go = hash => { place(); location.hash = hash; listeners.popstate.forEach(run => run({})); place(); };
      const clicked = line => {
        const link = Object.assign(new Element('a'), { dataset: { run: line } });
        link.closest = () => link;
        place();
        byId.shell.fire('click', { target: link, stopPropagation() {} });
        place();
      };
      const seat = () => [byId.log.children.length, byId.screen.scrollTop];
      const topics = () => byId.log.children.map(b => b.dataset.topic);
      const seen = [];
    JS
  end

  def play(steps, probe)
    code = [
      File.read(helper),
      "lists['#book .contents li'].push(row('three'));",
      "lists['#book > .page[id] > .text']" \
      ".splice(2, 0, text('three', 'Third'));",
      File.read(tape), File.read(shell), setup, steps,
      "console.log(JSON.stringify(#{probe}));"
    ]
    JSON.parse(Open3.capture2('node', '-', stdin_data: code.join("\n")).first)
  end

  it 'goes Back to the block of the topic that is on the page, with no copy' do
    steps = "typed('cat one'); typed('cat two'); go('#one');"
    probe = '{ seat: seat(), topics: topics() }'
    expect(play(steps, probe)).to eq(
      'seat' => [3, 388], 'topics' => %w[cover one two]
    )
  end

  it 'goes Forward to the block of the topic, with no copy' do
    steps = "typed('cat one'); typed('cat two'); go('#one'); go('#two');"
    probe = '{ seat: seat(), topics: topics() }'
    expect(play(steps, probe)).to eq(
      'seat' => [3, 688], 'topics' => %w[cover one two]
    )
  end

  it 'goes three times Back to the right block, with no copy' do
    steps = "typed('cat one'); typed('cat two'); typed('cat three');" \
            " go('#two'); seen.push(seat()); go('#one'); seen.push(seat());" \
            " go(''); seen.push(seat());"
    probe = '{ seen: seen, topics: topics() }'
    expect(play(steps, probe)).to eq(
      'seen' => [[4, 688], [4, 388], [4, 88]],
      'topics' => %w[cover one two three]
    )
  end

  it 'keeps the block with the live box, also when a newer copy stands below' do
    steps = "typed('cat one'); const kept = byId.log.children[1];" \
            " const box = new Element('div');" \
            " box.classList.add('live_shell'); kept.append(box);" \
            " typed('cat two'); typed('cat one'); go('#two'); go('#one');"
    probe = '{ seat: seat(), same: byId.log.children[1] === kept, ' \
            'boxed: kept.children.includes(box) }'
    expect(play(steps, probe)).to eq(
      'seat' => [4, 388], 'same' => true, 'boxed' => true
    )
  end

  it 'writes the topic again after a clear, when Back finds no block' do
    steps = "typed('cat one'); typed('cat two'); typed('clear'); go('#one');"
    expect(play(steps, '{ topics: topics() }')).to eq('topics' => %w[one])
  end

  it 'goes on from the topic in view with next after Back' do
    steps = "typed('cat one'); typed('cat two'); typed('cat three');" \
            " go('#one'); typed('next');"
    expect(play(steps, '{ topics: topics() }')).to eq(
      'topics' => %w[cover one two three two]
    )
  end

  it 'writes a new block when a topic is clicked' do
    steps = "typed('cat one'); clicked('cat two');"
    expect(play(steps, '{ topics: topics() }')).to eq(
      'topics' => %w[cover one two]
    )
  end
end
