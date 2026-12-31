# frozen_string_literal: true

require "metanorma-taste"
require "yaml"

module Metanorma
  module Oiml
    # The OIML flavor's own document configuration (config.yaml beside
    # this file): document-attribute overrides, doctype map, fonts and
    # the boilerplate assets. The data models are metanorma-taste's
    # Taste::TasteConfig and Taste::Base, used as plain data: the OIML
    # flavor is a direct flavor, not a taste, and registers nothing with
    # Metanorma::TasteRegister.
    module Configuration
      # The v1 flavor package root (data/oiml, mxg #58): publisher
      # branding declarations live in its flavor.yaml.
      PACKAGE_DIR = File.expand_path("../../../data/oiml", __dir__).freeze

      class << self
        # The flavor package manifest (data/oiml/flavor.yaml) as parsed
        # data; empty when the package is absent.
        def flavor_manifest
          return @flavor_manifest if defined?(@flavor_manifest)

          path = File.join(PACKAGE_DIR, "flavor.yaml")
          @flavor_manifest = if File.file?(path)
                               data = YAML.safe_load(
                                 File.read(path, encoding: "UTF-8"),
                                 aliases: false
                               )
                               data.is_a?(Hash) ? data : {}
                             else
                               {}
                             end
        rescue StandardError
          @flavor_manifest = {}
        end

        def branding
          value = flavor_manifest["branding"]
          value.is_a?(Hash) ? value : {}
        end
        # The Taste::Base data model built from config.yaml, with file
        # paths resolved against this gem's lib/metanorma/oiml directory.
        def data
          @data ||= Metanorma::Taste::Base.new(:oiml, config,
                                               directory: __dir__)
        end

        def config
          @config ||= Metanorma::Taste::TasteConfig.from_yaml(
            File.read(File.join(__dir__, "config.yaml"), encoding: "UTF-8")
          )
        end

        def publisher_abbr
          declared = branding["abbreviation"].to_s.strip
          return declared unless declared.empty?

          config.base_override&.value_attributes&.publisher_abbr
        end

        # The publisher-logo asset declared by the flavor package's
        # branding block (#58), resolved inside data/oiml; the legacy
        # config.yaml asset in themes/oiml/assets is the fallback.
        def publisher_logo_path
          logo = branding["logo"].to_s.strip
          unless logo.empty?
            packaged = File.expand_path(logo, PACKAGE_DIR)
            return packaged if File.file?(packaged)
          end
          filename = config.base_override&.filename_attributes&.publisher_logo
          filename && File.join(__dir__, filename)
        end

        def fonts_manifest
          config.base_override&.fonts_manifest || {}
        end

        # The flavor's doctype vocabulary: taste doctype => base
        # doctype, read from config.yaml's doctypes.
        def doctype_map
          Array(config.doctypes).each_with_object({}) do |doctype, map|
            doctype.taste or next
            doctype.base or next
            map[doctype.taste.to_sym] = doctype.base.to_sym
          end
        end
      end
    end
  end
end
