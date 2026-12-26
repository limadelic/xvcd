module Badges
  class Runs
    def initialize(github, sha)
      @github = github
      @sha = sha
    end

    def newest
      runs = @github.list(
        'actions/runs', 'workflow_runs', head_sha: @sha,
        event: 'pull_request'
      )
      runs
        .group_by { |run| run['path'] }
        .transform_values { |list| list.max_by { |run| run['run_number'] } }
    end
  end
end
