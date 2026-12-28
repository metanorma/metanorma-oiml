# frozen_string_literal: true

require 'spec_helper'
require 'metanorma/oiml/document'
require 'metanorma/oiml/html'

RSpec.shared_context 'a dual-published OIML document' do
  let(:presentation_xml) { FIXTURES_ROOT.join('dual_publication/sample.presentation.xml').read }
  let(:document) { Metanorma::Oiml::Document::Root.from_xml(presentation_xml) }
end

RSpec.describe 'OIML dual publication in the model and HTML' do
  include_context 'a dual-published OIML document'

  it 'round-trips both publishers and their metadata without treating the author as a publisher' do
    reparsed = Metanorma::Oiml::Document::Root.from_xml(document.to_xml)
    expect(reparsed.publishers.map { |p| p.abbreviation&.content }).to eq(%w[OIML ILAC])
    expect(reparsed.publishers.last.logo.first.image.src).to include('ilac.svg')
  end

  it 'shows the ILAC logo on the HTML cover' do
    renderer = Metanorma::Oiml::Html::Renderer.new
    cover = Nokogiri::HTML.fragment(renderer.generate_body(document))
    expect(cover.at_css('[aria-label="OIML logo"] svg')).not_to be_nil
    logo = cover.at_css('img[alt="International Laboratory Accreditation Cooperation"]')
    expect(logo&.[]('src')).to eq('ilac.svg')
  end
end

RSpec.describe 'OIML dual publication in STS' do
  include_context 'a dual-published OIML document'

  it 'keeps the OIML identifier and records both publishers in STS' do
    xml = Nokogiri::XML(Metanorma::Oiml::Sts.convert(presentation_xml))
    expect(xml.at_css('std-ident > doc-number').text).to eq('10')
    metadata = xml.css('custom-meta').to_h do |entry|
      [entry.at_css('meta-name').text, entry.at_css('meta-value').text]
    end
    expect(metadata).to include(
      'oiml-doc-series' => 'D',
      'publisher-abbr-1' => 'OIML',
      'publisher-2' => 'International Laboratory Accreditation Cooperation',
      'publisher-abbr-2' => 'ILAC'
    )
    expect(Base64.strict_decode64(metadata.fetch('publisher-logo-1').split(',', 2).last))
      .to include('<svg')
    expect(metadata.fetch('publisher-logo-2')).to eq('ilac.svg')
  end

  it 'leaves the STS custom metadata unchanged for an OIML-only document' do
    document.bibdata.contributor.reject! { |c| c.organization&.abbreviation&.content == 'ILAC' }
    xml = Nokogiri::XML(Metanorma::Oiml::Sts.convert(document.to_xml))
    expect(xml.css('custom-meta > meta-name').map(&:text)).to eq(['oiml-doc-series'])
  end
end
