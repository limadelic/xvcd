module Badges
  class Examples
    def initialize(report)
      @summary = report.fetch('summary')
    end

    def total
      @summary.fetch('example_count')
    end

    def passed
      total - @summary.fetch('failure_count') - @summary.fetch('pending_count')
    end
  end
end
