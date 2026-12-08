# frozen_string_literal: true

require 'open3'

# Run explicitly from a checkout with origin/main, using:
# bundle exec rspec scripts/integration_main_spec.rb
RSpec.describe 'Integration with origin/main' do
  let(:root) { File.expand_path('..', __dir__) }

  it 'includes origin/main in HEAD history' do
    _, status = Open3.capture2('git', 'merge-base', '--is-ancestor',
                               'origin/main', 'HEAD', chdir: root)
    expect(status).to be_success
  end

  it 'keeps the release metadata identical to main' do
    expect_main_files('metanorma-oiml.gemspec', 'lib/metanorma/oiml/sts/version.rb')
  end

  it 'keeps the theme registration files and theme home spec identical to main' do
    expect_main_files('lib/metanorma-oiml.rb', 'lib/metanorma/oiml/html.rb',
                      'spec/metanorma/theme_home_spec.rb')
  end

  def expect_main_files(*paths)
    diff, status = Open3.capture2('git', 'diff', '--no-ext-diff', '--exit-code',
                                  'origin/main', '--', *paths, chdir: root)
    expect(status).to be_success, diff
  end
end
