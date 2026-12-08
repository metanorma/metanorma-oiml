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

  it 'records the integration engine structure in the r060-2 golden', :aggregate_failures do
    golden = Nokogiri::XML(File.read('spec/sts/golden/r060-2.sts.xml'))
    namespaces = { 'xlink' => 'http://www.w3.org/1999/xlink' }

    expect(golden.at_xpath('//sec[@id="sec-2.1"]/@sec-type')&.value).to eq('scope')
    expect(golden.at_xpath('//fig[@id="fig_1"]/graphic/@xlink:href', namespaces)&.value)
      .to eq('images/figure-1.svg')
    expect(golden.at_xpath('//list-item[@id]')).not_to be_nil
  end
end
