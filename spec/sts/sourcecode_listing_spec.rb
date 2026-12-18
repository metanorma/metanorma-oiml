# frozen_string_literal: true

require_relative "../spec_helper"

# The listing text comes from the body's decoded text, which every supported
# metanorma-document release provides.
RSpec.describe "source code listing in STS" do
  def xml
    <<~XML
      <metanorma>
        <bibdata>
          <title language="en" type="main">T</title>
          <docidentifier>ISO 1:2025</docidentifier>
          <language>en</language>
        </bibdata>
        <sections>
          <clause id="c1">
            <title>Body</title>
            <sourcecode id="s1"><body>if a &lt; b<callout target="x">1</callout> end</body></sourcecode>
          </clause>
        </sections>
      </metanorma>
    XML
  end

  it "writes the listing text with its callout marker" do
    doc = Nokogiri::XML(Metanorma::Oiml::Sts.convert(xml))

    expect(doc.xpath("//body//preformat").text).to eq("if a < b<1> end")
  end
end
