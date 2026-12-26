module Badges
  class Scenarios
    def initialize(features)
      elements = features.flat_map { |feature| feature.fetch('elements', []) }
      @scenarios = elements.select { |item| item['type'] == 'scenario' }
    end

    def total
      @scenarios.size
    end

    def passed
      @scenarios.count { |scenario| clean?(scenario) }
    end

    private

    def clean?(scenario)
      items = scenario.fetch('steps', []) +
              scenario.fetch('before', []) + scenario.fetch('after', [])
      items.all? { |item| item.dig('result', 'status') == 'passed' }
    end
  end
end
