require 'tmpdir'

%w[GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE].each { |name| ENV.delete(name) }

RSpec.configure do |config|
  config.order = :random
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end
end
