# frozen_string_literal: true

require "pathname"

# rhoella's platform builds do not locate the rhoella-cldr data package on
# their own (rhoella/rhoella#57); without it the CLDR surface — including the
# plural requirement labels — falls back to the singular form. Point the
# loader at the installed gem's data before anything calls it.
ENV["RHOELLA_CLDR_DATA"] ||=
  File.join(Gem::Specification.find_by_name("rhoella-cldr").gem_dir, "data")

REPO_ROOT = Pathname.new(File.expand_path("..", __dir__))
FIXTURES_ROOT = REPO_ROOT.join("spec", "fixtures").freeze

require "metanorma/oiml/sts"

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.shared_context_metadata_behavior = :apply_to_host_groups
  config.disable_monkey_patching!
  config.warnings = true
  config.default_formatter = "doc" if config.files_to_run.one?
  config.profile_examples = 10
  config.order = :random
  Kernel.srand config.seed
end
