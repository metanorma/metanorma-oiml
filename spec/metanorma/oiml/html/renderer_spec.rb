# frozen_string_literal: true

require 'spec_helper'
require 'metanorma/oiml/html'

RSpec.describe Metanorma::Oiml::Html::Renderer do
  let(:renderer) { described_class.new }
  let(:xml) { FIXTURES_ROOT.join('dual_publication/sample.presentation.xml').read }
  let(:document) { Metanorma::Oiml::Document::Root.from_xml(xml) }

  it 'uses both OIML logo records on a single publisher cover' do
    document.bibdata.contributor.reject! { |c| c.organization&.abbreviation&.content == 'ILAC' }

    cover = Nokogiri::HTML.fragment(renderer.generate_body(document))
    expect(cover.css('.cover-logo-color-light svg').size).to eq(1)
    expect(cover.css('.cover-logo-color-dark svg').size).to eq(1)
    expect(cover.css('.cover-logo').size).to eq(2)
  end

  it 'uses the declared logo records and slots alongside the copublisher logo' do
    logo = Metanorma::Html::ThemeLogo.new(
      publisher: 'OIML', use: 'cover', style: 'bw', file: 'oiml-logo_icon-light.svg'
    )
    slot = Metanorma::Html::ThemeLogoSlot.new(slot: 'cover', use: 'cover', style: 'bw')
    allow(renderer).to receive(:theme).and_return(renderer.theme)
    allow(renderer.theme).to receive_messages(logos: [logo], logo_slots: [slot])

    cover = Nokogiri::HTML.fragment(renderer.generate_body(document))
    expect(cover.css('.cover-logo-bw[aria-label="OIML logo"] svg').size).to eq(1)
    expect(cover.css('.cover-logo').size).to eq(2)
    copublisher = cover.at_css('img[alt="International Laboratory Accreditation Cooperation"]')
    expect(copublisher&.[]('src')).to start_with('data:image/svg+xml;base64,')
  end
end
