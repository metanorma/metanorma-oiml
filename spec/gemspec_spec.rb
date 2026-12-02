# frozen_string_literal: true

# The footnote regression spec needs the engine's footnote-label fix
# (metanorma-document 0.5.28), without admitting untested 0.6+ releases.
RSpec.describe 'metanorma-oiml.gemspec' do
  let(:requirement) do
    spec = Gem::Specification.load(File.expand_path('../metanorma-oiml.gemspec', __dir__))
    spec.dependencies.find { |d| d.name == 'metanorma-document' }.requirement
  end

  it 'requires at least metanorma-document 0.5.28' do
    expect(requirement).not_to be_satisfied_by(Gem::Version.new('0.5.27'))
    expect(requirement).to be_satisfied_by(Gem::Version.new('0.5.28'))
  end

  it 'does not admit the next minor release' do
    expect(requirement).not_to be_satisfied_by(Gem::Version.new('0.6.0'))
  end
end
