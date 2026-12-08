# frozen_string_literal: true

# Delegates to the shared engine (metanorma-document 0.5.15, Metanorma::Document::Sts)
# per metanorma-iso#1760 / metanorma-document#165.

module Metanorma
  module Oiml
    module Sts
      module HtmlRenderer
        class Ruby < Metanorma::Document::Sts::HtmlRenderer::Ruby
          private

          def meta(node)
            header = super
            return header unless node.is_a?(::Sts::NisoSts::MetadataStd)

            date = node.release_date&.find { |entry| entry.std_type == 'reconfirmed' }
            return header unless date

            "#{header}<p class=\"reconfirmed\">Reconfirmed #{escape(date.iso_8601_date)}</p>"
          end
        end
      end
    end
  end
end
