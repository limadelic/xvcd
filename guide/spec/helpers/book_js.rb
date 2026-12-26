require_relative '../../book/phone'

module BookJs
  def self.read(name)
    dir = File.expand_path('../../docs/theme', __dir__)
    Book::Phone.new(File.read(File.join(dir, 'phone.css')))
      .expand(File.read(File.join(dir, name)))
  end
end
