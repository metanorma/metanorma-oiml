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
          Metanorma::Oiml::Document.publishers(self)
        end

        def reconfirmed_date
          Metanorma::Oiml::Document.reconfirmed_date(self)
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
