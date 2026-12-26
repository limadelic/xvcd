require_relative 'fake_github'
require_relative '../github'
require_relative '../runs'
require_relative '../badge'
require_relative '../block'
require_relative '../examples'
require_relative '../scenarios'
require_relative '../update'

class UpdateSpec
  RSpec.describe Badges::Update do
    let(:sha) { 'abc' }
    let(:pr) { { 'head' => { 'sha' => sha }, 'body' => 'hello' } }
    let(:gem_path) { '.github/workflows/gem.yml' }
    let(:guide_path) { '.github/workflows/guide.yml' }
    let(:gem_run) do
      { 'id' => 1, 'html_url' => 'https://gem', 'path' => gem_path }
    end
    let(:guide_run) do
      { 'id' => 3, 'html_url' => 'https://guide', 'path' => guide_path }
    end
    let(:runs) { { 'workflow_runs' => [gem_run, guide_run] } }
    let(:gem_jobs) do
      [
        {
          'name' => 'gem (4.0)', 'status' => 'completed',
          'conclusion' => 'success'
        },
        {
          'name' => 'gem (3.3)', 'status' => 'completed',
          'conclusion' => 'failure'
        }
      ]
    end
    let(:artifacts) do
      {
        'artifacts' => [
          { 'id' => 9, 'name' => 'rspec-gem-4.0', 'created_at' => 'x' },
          { 'id' => 10, 'name' => 'cukes-gem-4.0', 'created_at' => 'x' }
        ]
      }
    end
    let(:book) { [{ 'name' => 'book', 'status' => 'queued' }] }
    let(:routes) do
      {
        'pulls/46' => pr, 'actions/runs' => runs,
        'actions/runs/1/jobs' => { 'jobs' => gem_jobs },
        'actions/runs/1/artifacts' => artifacts,
        'actions/runs/3/jobs' => { 'jobs' => book },
        'actions/runs/3/artifacts' => { 'artifacts' => [] }
      }
    end
    let(:summary) do
      {
        'summary' => {
          'example_count' => 2, 'failure_count' => 1,
          'pending_count' => 0
        }
      }
    end
    let(:scenario) do
      { 'type' => 'scenario', 'before' => [], 'after' => [],
        'steps' => [{ 'result' => { 'status' => 'passed' } }] }
    end
    let(:results) do
      { 9 => summary, 10 => [{ 'elements' => [scenario] }] }
    end
    let(:github) { FakeGithub.new(routes, results) }

    def call
      described_class.new(github, '46', sha).call
      github.patched
    end

    def body
      call.last[:body]
    end

    it 'writes nothing when the commit is no longer the head' do
      pr['head']['sha'] = 'other'
      expect(call).to be_nil
    end

    it 'puts the block on top of a body with no block' do
      expect(body).to start_with(
        "<!-- badges-start -->\n\n[![guide](https://img.shields.io/" \
        'static/v1?label=guide&message=running&color=lightgrey)' \
        '](https://guide)'
      )
    end

    it 'keeps the body after the block' do
      expect(body).to end_with("\n\nhello")
    end

    it 'shows passed of total for a gem job with a report' do
      expect(body).to include('label=gem+4.0&message=1%2F2&color=green')
    end

    it 'shows passed of total for cucumber scenarios of the gem job' do
      expect(body).to include('label=cukes&message=1%2F1&color=green')
    end

    it 'shows failed in red when the job has no result' do
      expect(body).to include('label=gem+3.3&message=failed&color=red')
    end

    it 'leaves out a badge whose workflow did not run' do
      runs['workflow_runs'] = [gem_run]
      expect(body).not_to include('label=guide')
    end

    it 'treats a nil body as empty' do
      pr['body'] = nil
      expect(body).to end_with('<!-- badges-end -->')
    end

    it 'keeps the rest of a body with Windows line ends' do
      pr['body'] = "top\r\n\r\n<!-- badges-start -->\nold\n" \
                   "<!-- badges-end -->\r\nend"
      expect(body).to end_with("<!-- badges-end -->\r\nend")
    end
  end
end
