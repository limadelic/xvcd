module Login
  def self.answer(home, line)
    IO.popen({ 'HOME' => home }, %w[/bin/sh -il], 'r+', err: File::NULL) do |io|
      io.puts "#{line}; exit"
      io.read
    end
  end

  def self.check(home, name)
    want = "FOUND=#{File.join(home, name)}\n"
    found = answer(home, "echo FOUND=$(command -v #{name})")
    raise "#{name} is not first in PATH" unless found.include?(want)
  end
end
