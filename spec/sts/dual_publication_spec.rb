# frozen_string_literal: true

require "spec_helper"
require "metanorma/oiml/document"
require "metanorma/oiml/html"

RSpec.describe "OIML dual publication" do
  let(:presentation_xml) do
    <<~XML
      <metanorma xmlns="https://www.metanorma.org/ns/standoc" flavor="oiml" type="presentation">
        <bibdata type="standard">
          <title type="main" language="en">Recalibration intervals</title>
          <docidentifier>OIML D 10:2022</docidentifier>
          <contributor>
            <role type="publisher"/>
            <organization><name>International Organization of Legal Metrology</name><abbreviation>OIML</abbreviation></organization>
          </contributor>
          <contributor>
            <role type="author"/>
            <organization><name>Working group</name></organization>
          </contributor>
          <contributor>
            <role type="publisher"/>
            <organization>
              <name>International Laboratory Accreditation Cooperation</name>
              <abbreviation>ILAC</abbreviation>
              <logo><image src="ilac.svg" mimetype="image/svg+xml"><svg xmlns="http://www.w3.org/2000/svg"><text>ILAC</text></svg></image></logo>
            </organization>
          </contributor>
          <language>en</language>
        </bibdata>
        <sections><clause id="scope"><title>Scope</title><p>Example text.</p></clause></sections>
      </metanorma>
    XML
  end

  let(:document) { Metanorma::Oiml::Document::Root.from_xml(presentation_xml) }

  it "round-trips both publishers and their metadata without treating the author as a publisher" do
    reparsed = Metanorma::Oiml::Document::Root.from_xml(document.to_xml)
    expect(reparsed.publishers.map(&:abbreviation)).to eq(%w[OIML ILAC])
    expect(reparsed.publishers.last.logo.first.content).to include("ilac.svg")
  end

  it "keeps the OIML identifier and records both publishers in STS" do
    xml = Nokogiri::XML(Metanorma::Oiml::Sts.convert(presentation_xml))
    expect(xml.at_css("std-ident > doc-number").text).to eq("10")
    metadata = xml.css("custom-meta").to_h do |entry|
      [entry.at_css("meta-name").text, entry.at_css("meta-value").text]
    end
    expect(metadata).to include(
      "oiml-doc-series" => "D",
      "publisher-abbr-1" => "OIML",
      "publisher-2" => "International Laboratory Accreditation Cooperation",
      "publisher-abbr-2" => "ILAC",
    )
    expect(Base64.strict_decode64(metadata.fetch("publisher-logo-2").split(",", 2).last))
      .to include("<text>ILAC</text>")
  end

  it "shows the ILAC logo on the HTML cover" do
    renderer = Metanorma::Oiml::Html::Renderer.new
    cover = Nokogiri::HTML.fragment(renderer.generate_body(document))
    logo = cover.at_css('img[alt="International Laboratory Accreditation Cooperation"]')
    expect(logo&.[]("src")).to start_with("data:image/svg+xml;base64,")
  end

  it "leaves the STS custom metadata unchanged for an OIML-only document" do
    document.bibdata.contributor.reject! { |c| c.organization&.abbreviation == "ILAC" }
    xml = Nokogiri::XML(Metanorma::Oiml::Sts.convert(document.to_xml))
    expect(xml.css("custom-meta > meta-name").map(&:text)).to eq(["oiml-doc-series"])
  end
end
