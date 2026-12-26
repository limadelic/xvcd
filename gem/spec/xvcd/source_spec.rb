require 'xvcd/source'

RSpec.describe Xvcd::Source do
  def page(main: '<p>Hello dude</p>')
    <<~HTML
      <!doctype html>
      <html><head><title>The Dude&#39;s Guide</title></head>
      <body>
      <main id="book">#{main}</main>
      <script type="application/json" id="search_index">[]</script>
      </body></html>
    HTML
  end

  def download(result)
    client = instance_double(Xvcd::Download, call: result)
    allow(Xvcd::Download).to receive(:new).and_return(client)
  end

  it 'takes a good page with no line' do
    download(page)
    expect(described_class.new.call)
      .to include(book: '<p>Hello dude</p>', line: nil)
  end

  it 'says net when there is no connection' do
    download(:net)
    expect(described_class.new.call).to eq(line: Xvcd::Source::NET)
  end

  it 'says bad when the page is refused' do
    download(:bad)
    expect(described_class.new.call).to eq(line: Xvcd::Source::BAD)
  end

  it 'says bad when the page is not a book' do
    download('<p>no book</p>')
    expect(described_class.new.call).to eq(line: Xvcd::Source::BAD)
  end
end
