# frozen_string_literal: true

require "spec_helper"
require "metanorma-iso"
require "metanorma/oiml/document"

# The OIML document builder over typed Ceradoc CoreModel nodes: the
# term-entry blocks and the foreword structure the OIML sources carry.
RSpec.describe Metanorma::Oiml::Document::Builder do
  let(:core) { Ceradoc::CoreModel }
  let(:attributes) do
    {
      "docnumber" => "11",
      "title-main-en" => "Measuring instruments",
      "doctype" => "recommendation",
      "language" => "en",
      "copyright-year" => "2026",
      "mn-document-class" => "oiml",
    }
  end
  let(:node) { Metanorma::Document::Builder::Attributes.new(attributes) }
  let(:converter) do
    Metanorma::Document::Builder::FlavorConverter.for(:iso, node)
  end

  def paragraph(text)
    core::ParagraphBlock.new(children: [core::TextContent.new(text: text)])
  end

  def build(*children)
    document = core::DocumentElement.new(title: "Measuring instruments",
                                         children: children)
    described_class.build(document,
                          root_class: Metanorma::Oiml::Document::Root,
                          converter: converter, node: node)
  end

  describe "a term entry's example" do
    let(:term) do
      core::SectionElement.new(
        title: "mains power", level: 3,
        children: [
          paragraph("primary external source of electrical power for an instrument"),
          core::ExampleBlock.new(children: [paragraph("Public or local power grid.")]),
        ],
      )
    end
    let(:terms) do
      core::SectionElement.new(title: "Terms and definitions", level: 1,
                               children: [term])
    end
    let(:root) { build(terms) }
    let(:built_term) { root.sections.terms.first.term.first }

    it "builds the example block as the term's example" do
      example = built_term.termexample.first
      expect(example).to be_a(Metanorma::Iso::Document::Terms::TermExample)
      expect(example.p.first.text.join).to eq("Public or local power grid.")
    end

    it "serializes the term example as <termexample>" do
      expect(root.to_xml).to include("<termexample")
      expect(root.to_xml).to include("Public or local power grid.")
    end

    it "keeps the definition outside the example" do
      expect(built_term.definition.first.verbal_definition.p.first.text.join)
        .to eq("primary external source of electrical power for an instrument")
    end
  end

  describe "a foreword authored as subclauses" do
    let(:foreword) do
      core::SectionElement.new(
        title: "Foreword", level: 1,
        children: [
          core::SectionElement.new(
            title: "Foreword by the OIML", level: 2,
            children: [paragraph("The International Organization of Legal Metrology")],
          ),
          core::SectionElement.new(
            title: "Foreword by the Author", level: 2,
            children: [paragraph("This document reports on the work.")],
          ),
        ],
      )
    end
    let(:root) { build(foreword) }
    let(:built) { root.preface.foreword.first }

    it "builds each subclause of the foreword" do
      expect(built.subsection.map { |clause| clause.title.text.join })
        .to eq(["Foreword by the OIML", "Foreword by the Author"])
    end

    it "marks the foreword subclauses informative" do
      expect(built.subsection.map(&:obligation)).to eq(%w[informative informative])
    end
  end
end
