# frozen_string_literal: true

require "metanorma/document"
# OIML is an ISO-family flavor: the ISO document register must exist for
# the oiml_document register fallback to resolve during parsing.
require "metanorma/standoc"
require "metanorma/iso/document"
require 'base64'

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

      # The logo of a publisher organization. The flavor's own publisher
      # logo is a flavor setting: the taste configuration's publisher-logo
      # asset (carried in this gem, themes/oiml/assets), so generated
      # output follows the flavor's settings. Another publisher (a
      # copublisher) keeps the document logo; the Relaton Bib::Logo model
      # carries the image attributes only (no inline SVG payload), so read
      # its src.
      def self.publisher_logo(publisher)
        logo = flavor_publisher_logo(publisher) and return logo

        logo = Array(publisher.logo).first
        return unless logo

        image = logo.respond_to?(:image) ? logo.image : nil
        image.respond_to?(:src) ? image.src : nil
      end

      # The publisher-logo asset declared in the flavor settings
      # (config.yaml publisher-logo) as a data URI.
      def self.flavor_publisher_logo(publisher)
        return nil unless flavor_publisher?(publisher)

        path = flavor_logo_asset
        return nil unless path && File.file?(path)

        "data:#{logo_mimetype(path)};base64,#{Base64.strict_encode64(File.binread(path))}"
      end

      def self.flavor_publisher?(publisher)
        abbreviation = publisher_abbreviation(publisher)
        !abbreviation.empty? && abbreviation == flavor_publisher_abbr
      end

      def self.publisher_abbreviation(publisher)
        abbreviation = publisher.respond_to?(:abbreviation) ? publisher.abbreviation : nil
        abbreviation = abbreviation.content if abbreviation.respond_to?(:content)
        abbreviation.to_s.strip
      end

      def self.flavor_publisher_abbr
        return nil unless defined?(Metanorma::TasteRegister)

        Metanorma::TasteRegister.get_config(:oiml)
          &.base_override&.value_attributes&.publisher_abbr
      end

      def self.flavor_logo_asset
        return nil unless defined?(Metanorma::TasteRegister)

        Metanorma::TasteRegister.get(:oiml)&.publisher_logo_path
      end

      def self.logo_mimetype(path)
        case File.extname(path).downcase
        when ".svg" then "image/svg+xml"
        when ".png" then "image/png"
        else "application/octet-stream"
        end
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
