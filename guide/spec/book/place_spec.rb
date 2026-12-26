require_relative '../spec_helper'
require_relative '../helpers/built_book'
require_relative '../../book/slug'

describe 'the place of the reader' do
  books = Book::Version.all.map(&:file)

  def book(file)
    BuiltBook.all.find { |book| book.file == file }
  end

  def word(command)
    command.split.last.delete_suffix('.md').split('/').last
  end

  def text(file)
    version = Book::Version.all.find { |one| one.file == file }
    File.read(File.expand_path("../../text/#{version.text}", __dir__))
  end

  def headings(file)
    text(file).scan(/^(?:# |## )(.+)$/).flatten.map { |title| Book::Slug.of(title) }
  end

  def empty(file)
    text(file).scan(/^## (.+)\n\s*(?=^#)/).flatten.map { |title| Book::Slug.of(title) }
  end

  def landing(file, id)
    before = headings(file).take_while { |title| title != id }
    before.reverse.find { |title| !empty(file).include?(title) }
  end

  books.zip(books.rotate).each do |here, following|
    it "stays the same on a click from #{here} to #{following}" do
      from = book(here)
      wanted = from.ids.to_h do |id|
        unit = id.sub(/_\d+$/, '')
        place = from.place(id)
        place = landing(following, unit) if empty(following).include?(unit)
        [id, "#{following}##{place}"]
      end
      expect(from.clicks).to eq(wanted)
    end

    it "is in #{following} on each click in #{here}" do
      targets = book(here).clicks.values.map { |url| url[/#(.*)/, 1] }
      expect(targets - book(following).places).to eq([])
    end
  end

  books.each do |file|
    it "has all the kinds of place in #{file}" do
      kinds = [
        'cover', 'title', 'contents', 'intro', 'the_human', 'part_1', 'yolo',
        'hooks', 'glossary', 'term_dude', 'index', 'back'
      ]
      expect(book(file).places).to include(*(kinds - empty(file)))
    end

    [false, true].each do |phone|
      it "is open on the paper of #{file}, phone: #{phone}" do
        book(file).paper(phone).each do |id, (hash, open)|
          expect([id, hash]).to eq([id, "##{id}"])
          expect(open).to include(id)
        end
      end

      it "is open in the shell of #{file}, phone: #{phone}" do
        paper = book(file).paper(phone).transform_values(&:first)
        shown = paper.keys.zip(book(file).shell(paper.values)).to_h
        expect(shown.slice('cover', 'title', 'contents', 'back')).to eq(
          'cover' => 'home', 'title' => 'home', 'contents' => 'ls',
          'back' => 'cat index.md'
        )
        shown.except('cover', 'title', 'contents', 'back').each do |id, run|
          expect(word(run)).to eq(id.delete_prefix('term_'))
        end
      end
    end
  end
end
