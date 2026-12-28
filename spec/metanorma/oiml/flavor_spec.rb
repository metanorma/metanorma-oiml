# frozen_string_literal: true

require "spec_helper"
require "base64"
require "metanorma/oiml/document"
require "metanorma/oiml/html"
require "metanorma-taste"

RSpec.describe "the OIML direct flavor" do
  let(:flavor) { Metanorma::Core::Flavors.find(:oiml) }
  let(:processor) { Metanorma::Oiml::Processor.new }

  it "is registered as a direct flavor with its own model root and processor" do
    expect(flavor).not_to be_nil
    expect(flavor.taste?).to be(false)
    expect(flavor.model_root_class).to eq(Metanorma::Oiml::Document::Root)
    expect(flavor.processor).to eq(Metanorma::Oiml::Processor)
    expect(flavor.publisher_abbr).to eq("OIML")
    expect(flavor.doctype_map)
      .to include(:"international-guide" => :"international-standard")
  end

  it "registers no OIML taste" do
    expect(Metanorma::TasteRegister.instance.aliases).not_to include(:oiml)
    expect(Metanorma::TasteRegister.instance.available_tastes)
      .not_to include(:oiml)
  end

  it "has its own processor registered" do
    expect(Metanorma::Registry.instance.find_processor(:oiml))
      .to be_a(Metanorma::Oiml::Processor)
  end

  it "carries the OIML STS document transformer over the ISO pipeline's" do
    transformers = processor.document_transformers
    expect(transformers).to include(:sts, :isosts)
    spec = transformers.fetch(:oimlsts)
    expect(spec[:reader]).to eq(Metanorma::Oiml::Sts::Transformer::SourceDocument)
    expect(spec[:transformer]).to eq(Metanorma::Oiml::Sts::Transformer::Standard)
    expect(spec[:suffix]).to eq("oiml.sts.xml")
    expect(spec[:presentation]).to be(true)
  end

  it "declares the OIML fonts over the ISO manifest" do
    expect(processor.fonts_manifest).to include("Jost" => [300, 400, 600])
    expect(processor.fonts_manifest).to include("Times New Roman" => nil)
  end

  it "applies the flavor's input header overrides from config.yaml" do
    attrs = [":doctype: international-guide", ":title: Guide"]
    options = {}
    expect(processor.process_input_adoc_overrides(attrs, options)).to be(true)
    expect(attrs).to include(":doctype: international-standard")
    expect(attrs).to include(
      ":presentation-metadata-doctype-alias: international-guide"
    )
    expect(attrs).to include(
      ":publisher: International Organization of Legal Metrology"
    )
    expect(attrs).to include(":publisher_abbr: OIML")
    expect(attrs.join("\n")).to include(":sort-biblio-OIML: 1:")
    expect(options[":boilerplate-authority:"]).to end_with("copyright.adoc")
  end

  it "inlines the flavor publisher logo without TasteRegister" do
    abbreviation = Struct.new(:content).new("OIML")
    publisher = Struct.new(:abbreviation).new(abbreviation)
    logo = Metanorma::Oiml::Document.publisher_logo(publisher)
    expect(logo).to start_with("data:image/svg+xml;base64,")
    expect(Base64.strict_decode64(logo.split(",", 2).last)).to include("<svg")
  end
end
