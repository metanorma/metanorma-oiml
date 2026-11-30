# frozen_string_literal: true

require 'spec_helper'
require 'metanorma/oiml/document'
require 'metanorma/oiml/html'
require 'nokogiri'

RSpec.describe 'Reconfirmed OIML documents' do # rubocop:disable Metrics/BlockLength
  def presentation_xml(confirmed_date = nil)
    <<~XML
      <metanorma xmlns="https://www.metanorma.org/ns/standoc" type="presentation">
        <bibdata type="standard">
          <title language="en" type="main">Test recommendation</title>
          <docidentifier>OIML R 999:2018</docidentifier>
          <date type="published"><on>2018</on></date>
          #{confirmed_date && %(<date type="confirmed"><on>#{confirmed_date}</on></date>)}
          <language>en</language>
          <status><stage>60</stage></status>
          <copyright><from>2018</from></copyright>
        </bibdata>
        <sections><clause id="scope"><title>Scope</title><p>Test scope.</p></clause></sections>
      </metanorma>
    XML
  end

  def document_html(xml)
    doc = Metanorma::Oiml::Document::Root.from_xml(xml)
    renderer = Metanorma::Oiml::Html::Renderer.new
    # The bundled ISO logo adapter targets an older theme API.
    allow(renderer).to receive(:publisher_logos_html).and_return([])
    renderer.generate_full_document(doc, theme: Metanorma::Html::Theme.new)
  end

  it 'reads confirmation from bibdata and preserves its date precision' do
    %w[2022 2022-05 2022-05-06].each do |date|
      model = Metanorma::Oiml::Document::Root.from_xml(presentation_xml(date))
      expect(model.reconfirmed_date).to eq(date)
    end
  end

  it 'writes the reconfirmation event separately from the publication date in STS' do
    sts = Metanorma::Oiml::Sts.convert(presentation_xml('2022'))
    meta = Nokogiri::XML(sts).at_xpath('/standard/front/std-meta')
    date = meta.at_xpath("release-date[@std-type='reconfirmed']")
    expect([date['iso-8601-date'], date.text]).to eq(%w[2022 2022])
    expect(meta.at_xpath('pub-date').text).to eq('2018')
    expect(Metanorma::Oiml::Sts.validate(sts)).to be_valid
  end

  it 'shows the reconfirmation in the document HTML and STS HTML' do
    xml = presentation_xml('2022')
    sts = Metanorma::Oiml::Sts.convert(xml)
    [document_html(xml), Metanorma::Oiml::Sts::HtmlRenderer.render(sts)].each do |html|
      expect(Nokogiri::HTML(html).at_css('.reconfirmed').text).to eq('Reconfirmed 2022')
    end
  end

  it 'omits reconfirmation from the model and outputs without a confirmed date' do
    xml = presentation_xml
    doc = Metanorma::Oiml::Document::Root.from_xml(xml)
    sts = Metanorma::Oiml::Sts.convert(xml)
    expect(doc.reconfirmed_date).to be_nil
    expect(Nokogiri::XML(sts).at_xpath('//release-date')).to be_nil
    expect(document_html(xml)).not_to include('Reconfirmed')
    expect(Metanorma::Oiml::Sts::HtmlRenderer.render(sts)).not_to include('Reconfirmed')
  end
end
