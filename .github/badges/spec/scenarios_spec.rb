require_relative '../scenarios'

class ScenariosSpec
  RSpec.describe Badges::Scenarios do
    def step(status)
      { 'result' => { 'status' => status } }
    end

    def scenario(statuses, before = [], after = [])
      {
        'type' => 'scenario',
        'steps' => statuses.map { |status| step(status) },
        'before' => before.map { |status| step(status) },
        'after' => after.map { |status| step(status) }
      }
    end

    def feature(*elements)
      described_class.new([{ 'elements' => elements }])
    end

    it 'counts a scenario whose steps all passed' do
      expect(feature(scenario(%w[passed passed])).passed).to eq(1)
    end

    it 'does not count a scenario with a failed step' do
      expect(feature(scenario(%w[passed failed])).passed).to eq(0)
    end

    it 'does not count a scenario with an undefined step' do
      expect(feature(scenario(%w[passed undefined])).passed).to eq(0)
    end

    it 'does not count a scenario with a pending or skipped step' do
      expect(feature(scenario(%w[pending], %w[skipped])).passed).to eq(0)
    end

    it 'does not count a scenario with a failed before hook' do
      expect(feature(scenario(%w[passed], %w[failed])).passed).to eq(0)
    end

    it 'does not count a scenario with a failed after hook' do
      expect(feature(scenario(%w[passed], [], %w[failed])).passed).to eq(0)
    end

    it 'does not count a step with no result' do
      expect(feature(scenario([nil])).passed).to eq(0)
    end

    it 'counts every scenario and no background' do
      background = { 'type' => 'background', 'steps' => [step('passed')] }
      counts = feature(background, scenario(%w[passed]), scenario(%w[failed]))
      expect([counts.total, counts.passed]).to eq([2, 1])
    end

    it 'counts the scenarios of every feature' do
      features = [
        { 'elements' => [scenario(%w[passed])] },
        { 'elements' => [scenario(%w[passed])] }
      ]
      expect(described_class.new(features).passed).to eq(2)
    end
  end
end
