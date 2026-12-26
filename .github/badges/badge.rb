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
      return "#{counts.passed}/#{counts.total}" if counted?
      return 'no result' if succeeded?

      'failed'
    end

    def color
      return 'lightgrey' unless finished?
      return 'lightgrey' if succeeded? && !counted?

      succeeded? ? 'green' : 'red'
    end

    def finished?
      job && job['status'] == 'completed'
    end

    def succeeded?
      job['conclusion'] == 'success'
    end

    def counted?
      report && counts.total.positive?
    end

    def counts
      @counts ||= @spec.fetch(:counts).new(report)
    end

    def report
      return @report if defined?(@report)

      @report = artifact && @github.result(
        artifact.fetch('id'), @spec.fetch(:file)
      )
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
