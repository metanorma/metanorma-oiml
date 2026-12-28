# frozen_string_literal: true

require "metanorma-iso"
require_relative "configuration"
require_relative "sts"

module Metanorma
  module Oiml
    # OIML compiles through the ISO document pipeline (the ISO
    # Asciidoctor converter, presentation XML and DOCX adapters; the
    # processor's Asciidoctor backend is therefore :iso). The OIML
    # processor adds the flavor's own configuration: the input-header
    # attribute overrides, the OIML fonts, and the OIML STS
    # document-model transformer.
    class Processor < Metanorma::Iso::Processor
      def initialize # rubocop:disable Lint/MissingSuper
        @short = :oiml
        @input_format = :asciidoc
        @asciidoctor_backend = :iso
      end

      def version
        "Metanorma::Oiml #{Metanorma::Oiml::Sts::VERSION}"
      end

      # The flavor's own configuration model (config.yaml beside this
      # file), carrying the document-attribute overrides.
      def flavor_data
        Metanorma::Oiml::Configuration.data
      end

      # Apply the OIML flavor's configuration to the input header:
      # file-based overrides, value attributes, bibliography sort, and
      # the doctype map. The flavor owns its data; no taste is consulted.
      def process_input_adoc_overrides(attrs, options)
        flavor_data.process_input_adoc_overrides(attrs, options)
        true
      end

      # The flavor's declared fonts: the ISO pipeline's manifest overlaid
      # with the weights the OIML stylesheets ask of Jost.
      def fonts_manifest
        super.merge(Metanorma::Oiml::Configuration.fonts_manifest)
      end

      # The OIML STS document-model output, on top of the ISO pipeline's
      # native STS transformers.
      def document_transformers
        super.merge(
          oimlsts: {
            reader: Metanorma::Oiml::Sts::Transformer::SourceDocument,
            transformer: Metanorma::Oiml::Sts::Transformer::Standard,
            strip_default_namespace: false,
            to_xml_options: {},
            suffix: "oiml.sts.xml",
            presentation: true,
          },
        )
      end
    end
  end
end
