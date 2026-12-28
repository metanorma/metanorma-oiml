# frozen_string_literal: true

require "metanorma/document"
# OIML is an ISO-family flavor: the ISO document register must exist for
# the oiml_document register fallback to resolve during parsing.
require "metanorma/standoc"
require "metanorma/iso/document"
require 'base64'
require 'nokogiri'

module Metanorma
  module Registers
    module Setup
      # OIML document register: falls back to the ISO document register.
      # Lives in metanorma-oiml since the OIML document model does.
      def self.setup_oiml_register
        reg = Lutaml::Model::Register.new(:oiml_document,
                                          fallback: [:iso_document])
        Lutaml::Model::GlobalRegister.register(reg)
      end
    end
  end

  module Oiml
    module Document
      autoload :Root, "#{__dir__}/document/root"

      # The logo image of a publisher organization. The ISO document mirror
      # carried the raw <image> markup (inline SVG included); the Relaton
      # Bib::Logo model carries the image attributes only, so read its src.
      def self.publisher_logo(publisher)
        logo = Array(publisher.logo).first
        return unless logo

        content = logo.respond_to?(:content) ? logo.content : nil
        return logo_from_markup(content) unless content.to_s.empty?

        image = logo.respond_to?(:image) ? logo.image : nil
        image.respond_to?(:src) ? image.src : nil
      end

      def self.logo_from_markup(content)
        image = Nokogiri::XML.fragment(content).at_xpath("./*[local-name()='image']")
        return unless image

        svg = image.at_xpath("./*[local-name()='svg']")
        return "data:image/svg+xml;base64,#{Base64.strict_encode64(svg.to_xml)}" if svg

        image['src']
      end

      def self.publishers(doc)
        Array(doc.bibdata&.contributor).filter_map do |contributor|
          next unless Array(contributor.role).any? do |role|
            role.type == 'publisher'
          end

          contributor.organization
        end
      end

      # A confirmed bibdata date marks an OIML document as reconfirmed.
      def self.reconfirmed_date(doc)
        confirmed = doc.bibdata&.date&.find { |date| date.type == 'confirmed' }
        value = (confirmed&.at || confirmed&.from).to_s.strip
        value unless value.empty?
      end
    end
  end
end

Metanorma::Registers::Setup.setup_oiml_register

require "metanorma-core"

# The :oiml flavor-table entry: the OIML flavor's own module namespace
# (Metanorma::Oiml::Document::Root, Metanorma::Oiml::Html::Renderer),
# over the iso base (the OIML processor is the ISO one). The flavor's
# taste configuration (config.yaml beside this file) carries the
# document-attribute and boilerplate overlay and is registered with
# Metanorma::TasteRegister below.
Metanorma::Core::Flavors.register(
  Metanorma::Core::Flavor.new(
    name: :oiml,
    gem: "metanorma-oiml",
    base_flavor: :iso,
    model_root: Metanorma::Iso::Document::Root,
    pubid_module: nil,
    publisher_abbr: "OIML",
    renderers: { html: lambda do |_document, **_options|
      require "metanorma/oiml/html"
      Metanorma::Oiml::Html::Renderer
    end },
    html_engine: :document,
  ),
)

# The OIML flavor's own taste configuration (config.yaml beside this
# file): document-attribute overrides, doctypes, fonts and the oimlsts
# transformer hook. Registered with metanorma-taste at load — the data
# lives in this gem, not in metanorma-taste.
begin
  require "metanorma-taste"
  Metanorma::TasteRegister.register_taste_directory(__dir__)
rescue LoadError
  # metanorma-taste unavailable; the flavor-table entry still stands
end
