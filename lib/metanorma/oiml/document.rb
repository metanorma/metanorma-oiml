# frozen_string_literal: true

require "metanorma/document"
# OIML is an ISO-family flavor: the ISO gem supplies the document model
# classes, the register fallback and the ISO converter the OIML
# processor's Asciidoctor backend names.
require "metanorma/standoc"
require "metanorma-iso"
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
      autoload :Builder, "#{__dir__}/document/builder"
      autoload :Root, "#{__dir__}/document/root"

      # The logo of a publisher organization. The flavor's own publisher
      # logo is a flavor setting: the flavor configuration's
      # publisher-logo asset (carried in this gem, themes/oiml/assets),
      # so generated output follows the flavor's settings. Another
      # publisher (a copublisher) keeps the document logo; the Relaton
      # Bib::Logo model carries the image attributes only (no inline SVG
      # payload), so read its src.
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
        Metanorma::Oiml::Configuration.publisher_abbr
      end

      def self.flavor_logo_asset
        Metanorma::Oiml::Configuration.publisher_logo_path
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
require_relative "configuration"
require_relative "processor"

Metanorma::Registry.instance.register(Metanorma::Oiml::Processor)

# The :oiml flavor-table entry: a direct flavor (no base_flavor) with
# its own document model (Metanorma::Oiml::Document::Root) and OIML
# processor, which carries the flavor's config.yaml data and OIML STS
# transformer. The HTML renderer is the OIML flavor's own.
Metanorma::Core::Flavors.register(
  Metanorma::Core::Flavor.new(
    name: :oiml,
    gem: "metanorma-oiml",
    model_root: Metanorma::Oiml::Document::Root,
    processor: Metanorma::Oiml::Processor,
    pubid_module: nil,
    publisher_abbr: Metanorma::Oiml::Configuration.publisher_abbr,
    doctype_map: Metanorma::Oiml::Configuration.doctype_map,
    renderers: { html: lambda do |_document, **_options|
      require "metanorma/oiml/html"
      Metanorma::Oiml::Html::Renderer
    end },
    html_engine: :document,
  ),
)
