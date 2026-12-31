Given('the internet is down') { @book = MadeUpBook.closed }

Given('I run xvcd and open the page') { open_page }

Given('the reader has a shell open') { @shell = @client.open_shell }

Given('the reader has a dude named {string}') do |name|
  StandIns.named(@stand, name)
end

When('I run xvcd') { start }

When('the page clicks {string}') { |line| @reply = @client.put(line) }

When('the reader presses Enter') { @client.keys("\r") }

When('the reader types {string} and presses Enter') do |line|
  @client.keys("#{line}\r")
end

When(
  'the reader clears the line and types {string} and presses Enter'
) { |text| @client.keys("\x15#{text}\r") }

When('I press Ctrl-C') do
  @kids = ProcessTree.tree(@run.pid)
  Process.kill('INT', @run.pid)
end

When('I press Ctrl-C two times') do
  @kids = ProcessTree.tree(@run.pid)
  2.times { Process.kill('INT', @run.pid) }
end

When('a page from {string} sends a line to the shell') do |origin|
  @reply = @client.post('/keys', 'keys=x', origin: origin)
end

Then('the output says the guide is open at a 127.0.0.1 address') do
  @line = @run.out.gets
  expect(@line).to start_with 'The guide is open at http://127.0.0.1:'
end

Then('the browser was given that address') do
  Timeout.timeout(10) { sleep 0.05 until File.exist?(opened) }
  address = @line.delete_prefix('The guide is open at ').strip
  expect(File.read(opened)).to eq address
end

Then('the error says {string}') do |text|
  expect(@run.out.read).to eq ''
  expect(@run.err.read).to eq "#{text}\n"
end

Then('xvcd ends with exit {int}') do |code|
  expect(@run.finish).to eq code
end

Then('no process of the shell is alive') do
  Timeout.timeout(10) do
    sleep 0.05 while @kids.any? { ProcessTree.alive?(_1) }
  end
  expect(@kids.select { ProcessTree.alive?(_1) }).to eq []
end

Then('the shell shows {string}') do |text|
  expect(@client.seen_in(@shell, text)).to include text
end

Then('the shell shows {string} and never {string}') do |shown, never|
  expect(@client.seen_in(@shell, shown)).not_to include never
end

Then('the page gets a 409 that names {string}') do |program|
  expect(@reply.code).to eq '409'
  expect(@reply.body.strip).to eq program
end

Then('the answer is 403') do
  expect(@reply.code).to eq '403'
end
