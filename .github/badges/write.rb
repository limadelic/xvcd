require_relative 'github'
require_relative 'runs'
require_relative 'badge'
require_relative 'block'
require_relative 'examples'
require_relative 'scenarios'
require_relative 'update'

module Badges
  class Write
    def initialize(env)
      @env = env
    end

    def call
      github = Github.new(@env.fetch('REPO'), @env.fetch('GH_TOKEN'))
      Update.new(github, @env.fetch('PR_NUMBER'), @env.fetch('HEAD_SHA')).call
    rescue StandardError => error
      warn "badges: #{error.class}: #{error.message}"
      exit 1
    end
  end
end

Badges::Write.new(ENV).call if $PROGRAM_NAME == __FILE__
