module Badges
  class Update
    GUIDE = '.github/workflows/guide.yml'.freeze
    GEM = '.github/workflows/gem.yml'.freeze
    SPECS = [
      {
        label: 'guide', job: 'book', artifact: 'rspec-guide', path: GUIDE,
        file: 'rspec.json', counts: Examples
      },
      {
        label: 'gem 4.0', job: 'gem (4.0)', artifact: 'rspec-gem-4.0',
        path: GEM, file: 'rspec.json', counts: Examples
      },
      {
        label: 'gem 3.3', job: 'gem (3.3)', artifact: 'rspec-gem-3.3',
        path: GEM, file: 'rspec.json', counts: Examples
      },
      {
        label: 'cukes', job: 'gem (4.0)', artifact: 'cukes-gem-4.0',
        path: GEM, file: 'cucumber.json', counts: Scenarios
      }
    ].freeze

    def initialize(github, number, sha)
      @github = github
      @number = number
      @sha = sha
    end

    def call
      pr = @github.get("pulls/#{@number}")
      return unless pr.dig('head', 'sha') == @sha

      body = pr['body'].to_s
      updated = Block.new(badges).put(body)
      @github.patch("pulls/#{@number}", body: updated) unless updated == body
    end

    private

    def badges
      runs = Runs.new(@github, @sha).newest
      SPECS.filter_map do |spec|
        run = runs[spec.fetch(:path)]
        Badge.new(@github, run, spec) if run
      end
    end
  end
end
