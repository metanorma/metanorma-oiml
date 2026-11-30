# frozen_string_literal: true

module Metanorma
  module Oiml
    module Html
      # OIML documents render iso-style; the OIML root uses the ISO
      # section classes the parent renderer already registers — only
      # the root itself needs dispatch (exact-class, OGC pattern).
      class Renderer < Metanorma::Iso::Html::Renderer
        register_render "Metanorma::Oiml::Document::Root", :render_document

        def publisher_logos_html(doc)
          logos = super
          copublishers = doc.publishers.drop(1).map do |publisher|
            name = Array(Array(publisher.name).first&.content).join
            label = CGI.escapeHTML(name.empty? ? publisher.abbreviation.to_s : name)
            src = Metanorma::Oiml::Document.publisher_logo(publisher)
            logo = if src && !src.match?(/\A\s*(?:javascript|vbscript):/i)
                     %(<img src="#{CGI.escapeHTML(src)}" alt="#{label}" height="48">)
                   else
                     label
                   end
            %(<span class="cover-logo">#{logo}</span>)
          end
          Array(logos) + copublishers
        end
      end
    end
  end
end
