require_relative '../spec_helper'
require 'json'
require 'open3'

describe 'the words the shell greps' do
  let(:shell) { File.expand_path('../../docs/theme/shell.js', __dir__) }

  def spoken
    body = File.read(shell)[/^  function spoken\(el\) \{.*?^  \}/m]
    code = <<~JS
      const source = [{ cls: 'front dude', text: 'dude:~$ ' }, { cls: '', text: 'dude ls' }];
      const el = { cloneNode() {
        const kids = source.map(kid => ({ ...kid }));
        return {
          querySelectorAll: () => kids.filter(kid => kid.cls.includes('front')).map(kid => ({ remove: () => kids.splice(kids.indexOf(kid), 1) })),
          get textContent() { return kids.map(kid => kid.text).join(''); }
        };
      } };
      process.stdout.write(JSON.stringify(spoken(el)));
    JS
    out = Open3.capture2('node', '-', stdin_data: [body, code].join("\n")).first
    JSON.parse(out)
  end

  it 'leaves the prompt span out, so a grep prints the command once' do
    expect(spoken).to eq('dude ls')
  end
end
