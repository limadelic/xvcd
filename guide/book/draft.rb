module Book
  module Draft
    NOTES = {
      'The human' => 'draft, for the human: from their two posts',
      'Hooks' => 'draft, dude hooks: in the next release'
    }.freeze

    def self.of(name)
      note = NOTES.fetch(name, 'draft')
      %(<p class="draft"><span>#{note}</span></p>)
    end
  end
end
