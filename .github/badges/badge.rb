require 'uri'

module Badges
  class Badge
    def initialize(github, run, spec)
      @github = github
      @run = run
      @spec = spec
    end

    def line
      "[![#{@spec.fetch(:label)}](#{image})](#{@run.fetch('html_url')})"
    end

    private

    def image
      query = URI.encode_www_form(
        label: @spec.fetch(:label), message: message,
        color: color
      )
      "https://img.shields.io/static/v1?#{query}"
    end

    def message
      return 'running' unless finished?
      return "#{passed}/#{total}" if counted?

      succeeded? ? 'passed' : 'failed'
    end

    def color
      return 'lightgrey' unless finished?

      succeeded? ? 'green' : 'red'
    end

    def finished?
      job && job['status'] == 'completed'
    end

    def succeeded?
      job['conclusion'] == 'success'
    end

    def counted?
      report && total.positive?
    end

    def passed
      total - summary.fetch('failure_count') - summary.fetch('pending_count')
    end

    def total
      summary.fetch('example_count')
    end

    def summary
      report.fetch('summary')
    end

    def report
      return @report if defined?(@report)

      @report = artifact && @github.result(artifact.fetch('id'))
    end

    def job
      return @job if defined?(@job)

      @job = jobs.find { |item| item['name'] == @spec.fetch(:job) }
    end

    def jobs
      @github.list("actions/runs/#{@run.fetch('id')}/jobs", 'jobs')
    end

    def artifact
      list = @github.list(
        "actions/runs/#{@run.fetch('id')}/artifacts",
        'artifacts'
      )
      list
        .select { |item| item['name'] == @spec.fetch(:artifact) }
        .select { |item| item['created_at'] >= job['started_at'].to_s }
        .max_by { |item| item['created_at'] }
    end
  end
end
