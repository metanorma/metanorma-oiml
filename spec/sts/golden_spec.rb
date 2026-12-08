# frozen_string_literal: true

# Golden STS parity: every conversion of the real-document presentation
# fixtures must reproduce its committed golden byte-for-byte. The
# goldens are the safety net for the engine delegation
# (metanorma-oiml STS waves / metanorma-document#165): after every
# delegation step this spec must stay green unchanged.
#
# Re-capture with: bundle exec rake sts:golden:capture
require "yaml"
require 'nokogiri'

RSpec.describe "STS golden parity" do
  manifest = YAML.safe_load_file("spec/sts/golden/manifest.yml")

  manifest.each do |slug, input|
    it "reproduces the golden output for #{slug}" do
      golden = File.read("spec/sts/golden/#{slug}.sts.xml")
      current = Metanorma::Oiml::Sts.convert(File.read(input))

      expect(current).to eq(golden)
    end
  end

  it 'produces the integration engine structure for r060-2', :aggregate_failures do
    input = YAML.safe_load_file('spec/sts/golden/manifest.yml').fetch('r060-2')
    xml = Nokogiri::XML(Metanorma::Oiml::Sts.convert(File.read(input)))
    namespaces = { 'xlink' => 'http://www.w3.org/1999/xlink' }

    expect(xml.at_xpath('//sec[@id="sec-2.1"]/@sec-type')&.value).to eq('scope')
    expect(xml.at_xpath('//fig[@id="fig_1"]/graphic/@xlink:href', namespaces)&.value)
      .to eq('images/figure-1.svg')
    expect(xml.at_xpath('//list-item[@id]')).not_to be_nil
  end
end
