# frozen_string_literal: true

require 'spec_helper'
require 'fileutils'
require 'tmpdir'
require 'metanorma-standoc'
require 'metanorma/oiml/document'

RSpec.describe 'Compiling dual-published OIML AsciiDoc' do
  it 'carries the second publisher name, abbreviation and local logo into the OIML model' do
    document = Metanorma::Oiml::Document::Root.from_xml(compile_d10)
    expect(document.publishers.map { |p| p.abbreviation&.content }).to eq(%w[OIML ILAC])
    ilac = document.publishers.last
    expect(ilac.name.first.content).to eq('International Laboratory Accreditation Cooperation')
    expect(Metanorma::Oiml::Document.publisher_logo(ilac)).to eq('ilac.svg')
    oiml = document.publishers.first
    flavor_logo = Metanorma::Oiml::Document.publisher_logo(oiml)
    expect(flavor_logo).to start_with('data:image/svg+xml;base64,')
    expect(Base64.strict_decode64(flavor_logo.split(',', 2).last)).to include('<svg')
  end

  def compile_d10
    fixtures = FIXTURES_ROOT.join('dual_publication')
    Dir.mktmpdir do |dir|
      %w[d10.adoc ilac.svg].each { |file| FileUtils.cp(fixtures.join(file), dir) }
      Dir.chdir(dir) do
        Asciidoctor.convert_file('d10.adoc', backend: :standoc, header_footer: true,
                                             safe: :unsafe, to_file: false, attributes: d10_attributes)
      end
    end
  end

  def d10_attributes
    { 'nodoc' => '', 'publisher' => 'International Organization of Legal Metrology',
      'publisher_abbr' => 'OIML' }
  end
end
