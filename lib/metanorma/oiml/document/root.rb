# frozen_string_literal: true

module Metanorma
  module Oiml
    module Document
      class Root < Lutaml::Model::Serializable
        include Metanorma::Standoc::Document::RootAttributes

        def self.lutaml_default_register
          :oiml_document
        end

        attribute :bibdata,
                  Metanorma::IsoDocument::Metadata::IsoBibliographicItem
        attribute :preface, Metanorma::IsoDocument::Sections::IsoPreface
        attribute :sections, Metanorma::IsoDocument::Sections::IsoSections
        attribute :annex, Metanorma::IsoDocument::Sections::IsoAnnexSection,
                  collection: true

        def publishers
          Array(bibdata&.contributor).filter_map do |contributor|
            next unless Array(contributor.role).any? { |role| role.type == 'publisher' }

            contributor.organization
          end
        end

        # A confirmed bibdata date marks an OIML document as reconfirmed.
        def reconfirmed_date
          confirmed = bibdata&.date&.find { |date| date.type == 'confirmed' }
          value = confirmed&.on&.content.to_s.strip
          value unless value.empty?
        end

        xml do
          element "metanorma"
          namespace Metanorma::Standoc::Document::Namespace

          Metanorma::Standoc::Document::RootXmlMapping.apply(self)
        end
      end
    end
  end
end
