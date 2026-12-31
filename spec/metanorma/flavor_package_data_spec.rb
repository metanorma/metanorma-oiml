# frozen_string_literal: true

require "spec_helper"
require "base64"
require "yaml"
require "metanorma/oiml/document"
require "metanorma/oiml/html"

# mxg #58: the OIML publisher branding (name, abbreviation, logo) is flavor
# package data (data/oiml), not an external publisher store.
RSpec.describe "OIML flavor package data" do
  let(:package_dir) { File.expand_path("../../data/oiml", __dir__) }
  let(:manifest) do
    YAML.safe_load(File.read(File.join(package_dir, "flavor.yaml"),
                             encoding: "UTF-8"), aliases: false)
  end

  it "declares publisher branding with the logo asset in the package" do
    branding = manifest.fetch("branding")

    expect(branding["name"])
      .to eq("International Organization of Legal Metrology")
    expect(branding["abbreviation"]).to eq("OIML")
    expect(branding["logo"]).to eq("assets/oiml-logo_icon-light.svg")
    expect(File.file?(File.join(package_dir, branding["logo"]))).to be(true)
  end

  it "resolves the publisher abbreviation and logo from the package" do
    logo_path = File.join(package_dir, "assets", "oiml-logo_icon-light.svg")

    expect(Metanorma::Oiml::Configuration.publisher_abbr).to eq("OIML")
    expect(Metanorma::Oiml::Configuration.publisher_logo_path)
      .to eq(logo_path)
  end

  it "inlines the package logo for the OIML publisher" do
    abbreviation = Struct.new(:content).new("OIML")
    publisher = Struct.new(:abbreviation).new(abbreviation)
    logo_path = File.join(package_dir, "assets", "oiml-logo_icon-light.svg")

    logo = Metanorma::Oiml::Document.publisher_logo(publisher)
    expect(logo).to start_with("data:image/svg+xml;base64,")
    expect(Base64.strict_decode64(logo.split(",", 2).last))
      .to eq(File.binread(logo_path))
  end
end
