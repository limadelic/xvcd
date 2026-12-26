require_relative 'fake_github'
require_relative '../badge'
require_relative '../examples'
require_relative '../scenarios'

class BadgeSpec
  RSpec.describe Badges::Badge do
    let(:config) do
      {
        label: 'gem 4.0', job: 'gem (4.0)', artifact: 'rspec-gem-4.0',
        file: 'rspec.json', counts: Badges::Examples
      }
    end
    let(:run) { { 'id' => 1, 'html_url' => 'https://run' } }
    let(:job) do
      {
        'name' => 'gem (4.0)', 'status' => 'completed',
        'started_at' => '2026-01-01'
      }
    end
    let(:artifacts) { [] }
    let(:routes) do
      {
        'actions/runs/1/jobs' => { 'jobs' => [job] },
        'actions/runs/1/artifacts' => { 'artifacts' => artifacts }
      }
    end
    let(:results) { {} }
    let(:github) { FakeGithub.new(routes, results) }

    def line
      described_class.new(github, run, config).line
    end

    def summary(total, failed = 0, pending = 0)
      {
        'summary' => {
          'example_count' => total,
          'failure_count' => failed,
          'pending_count' => pending
        }
      }
    end

    def artifact(id, created)
      { 'id' => id, 'name' => config.fetch(:artifact), 'created_at' => created }
    end

    before { job['conclusion'] = 'success' }

    it 'shows running in grey while the job is open' do
      job['status'] = 'in_progress'
      expect(line).to include('message=running&color=lightgrey')
    end

    it 'shows passed of total in green with a report' do
      artifacts << artifact(9, '2026-01-01')
      results[9] = summary(2, 1)
      expect(line).to include('message=1%2F2&color=green')
    end

    it 'takes pending examples out of passed' do
      artifacts << artifact(9, '2026-01-01')
      results[9] = summary(4, 1, 2)
      expect(line).to include('message=1%2F4&color=green')
    end

    it 'shows no result in grey for a green job with no report' do
      expect(line).to include('message=no+result&color=lightgrey')
    end

    it 'shows no result in grey for a green job whose report has no examples' do
      artifacts << artifact(9, '2026-01-01')
      results[9] = summary(0)
      expect(line).to include('message=no+result&color=lightgrey')
    end

    it 'shows failed in red for a failed job with no report' do
      job['conclusion'] = 'failure'
      expect(line).to include('message=failed&color=red')
    end

    it 'is not green for a cancelled job' do
      job['conclusion'] = 'cancelled'
      expect(line).to include('message=failed&color=red')
    end

    it 'is not green for a skipped job' do
      job['conclusion'] = 'skipped'
      expect(line).not_to include('color=green')
    end

    it 'takes the newest artifact of a rerun' do
      artifacts << artifact(7, '2026-01-01') << artifact(9, '2026-01-02')
      results[7] = summary(5)
      results[9] = summary(3)
      expect(line).to include('message=3%2F3&color=green')
    end

    it 'does not take an artifact from before the job started' do
      artifacts << artifact(9, '2025-12-31')
      results[9] = summary(2)
      job['conclusion'] = 'failure'
      expect(line).to include('message=failed&color=red')
    end

    it 'shows failed for a failed job whose report has no examples' do
      artifacts << artifact(9, '2026-01-01')
      results[9] = summary(0)
      job['conclusion'] = 'failure'
      expect(line).to include('message=failed&color=red')
    end

    it 'links to the run' do
      expect(line).to end_with('(https://run)')
    end

    context 'with cucumber scenarios' do
      let(:config) do
        {
          label: 'cukes', job: 'gem (4.0)', artifact: 'cukes-gem-4.0',
          file: 'cucumber.json', counts: Badges::Scenarios
        }
      end

      def step(status)
        { 'result' => { 'status' => status } }
      end

      def scenario(*statuses)
        { 'type' => 'scenario', 'before' => [], 'after' => [],
          'steps' => statuses.map { |status| step(status) } }
      end

      def features(*scenarios)
        [{ 'elements' => scenarios }]
      end

      it 'shows passed of total when every scenario passed' do
        artifacts << artifact(9, '2026-01-01')
        results[9] = features(scenario('passed'), scenario('passed', 'passed'))
        expect(line).to include('message=2%2F2&color=green')
      end

      it 'shows failed scenarios in red when the job failed' do
        job['conclusion'] = 'failure'
        artifacts << artifact(9, '2026-01-01')
        results[9] = features(scenario('passed'), scenario('failed'))
        expect(line).to include('message=1%2F2&color=red')
      end

      it 'does not count an undefined scenario as passed' do
        job['conclusion'] = 'failure'
        artifacts << artifact(9, '2026-01-01')
        results[9] = features(scenario('undefined'))
        expect(line).to include('message=0%2F1&color=red')
      end

      it 'shows no result in grey when the result is missing' do
        expect(line).to include('message=no+result&color=lightgrey')
      end
    end
  end
end
