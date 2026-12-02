# frozen_string_literal: true

require 'spec_helper'
require 'metanorma/oiml/document'
require 'metanorma/oiml/html'

RSpec.describe 'Reconfirmed dual-published OIML documents' do
  let(:presentation_xml) do
    fixture = FIXTURES_ROOT.join('dual_publication/sample.presentation.xml').read
    fixture.sub('</bibdata>', '<date type="confirmed"><on>2022</on></date></bibdata>')
  end

  it 'keeps the copublisher logo when rendering the reconfirmation' do
    document = Metanorma::Oiml::Document::Root.from_xml(presentation_xml)
    html = Nokogiri::HTML.fragment(Metanorma::Oiml::Html::Renderer.new.generate_body(document))

    expect(html.at_css('.reconfirmed')&.text).to eq('Reconfirmed 2022')
    expect(html.at_css('img[alt="International Laboratory Accreditation Cooperation"]')).not_to be_nil
  end

  it 'keeps both publisher records alongside the reconfirmation in STS' do
    meta = Nokogiri::XML(Metanorma::Oiml::Sts.convert(presentation_xml)).at_css('std-meta')

    expect(meta.at_css('release-date[std-type="reconfirmed"]')&.text).to eq('2022')
    expect(meta.css('custom-meta').filter_map do |entry|
      entry.at_css('meta-value')&.text if entry.at_css('meta-name')&.text&.start_with?('publisher-abbr-')
    end).to eq(%w[OIML ILAC])
  end
end
