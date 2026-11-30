# frozen_string_literal: true

require 'spec_helper'
require 'metanorma/oiml/html'

RSpec.describe Metanorma::Oiml::Html::Renderer do
  it 'uses both OIML logo assets with the legacy logo API on a single publisher cover' do
    renderer = legacy_renderer.new
    xml = FIXTURES_ROOT.join('dual_publication/sample.presentation.xml').read
    document = Metanorma::Oiml::Document::Root.from_xml(xml)
    document.bibdata.contributor.reject! { |c| c.organization&.abbreviation == 'ILAC' }

    cover = Nokogiri::HTML.fragment(renderer.generate_body(document))
    expect(renderer.theme.publishers).to eq(['OIML'])
    expect(cover.css('.cover-logo-light svg, .cover-logo-dark svg').size).to eq(2)
  end

  def legacy_renderer
    return described_class unless described_class.new.respond_to?(:publisher_logo_spans, true)

    stub_const('Metanorma::Html::Theme', legacy_theme_class)
    Class.new(described_class) do
      undef_method :publisher_logo_spans

      def publisher_logo_map
        theme.logos_light
      end
    end
  end

  def legacy_theme_class
    Class.new(Metanorma::Html::Theme) do
      attribute :logos_light, :hash
      attribute :logos_dark, :hash
    end
  end
end
