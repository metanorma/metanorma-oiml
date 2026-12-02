# frozen_string_literal: true

module Metanorma
  module Oiml
    module Html
      # OIML documents render iso-style; the OIML root uses the ISO
      # section classes the parent renderer already registers — only
      # the root itself needs dispatch (exact-class, OGC pattern).
      class Renderer < Metanorma::Iso::Html::Renderer
        @theme_dir = THEME_DIR

        register_render 'Metanorma::Oiml::Document::Root', :render_document

        def publisher_logos_html(doc)
          logos = publisher_logo_spans(slot: 'cover', height: 48, span_class: 'cover-logo')
          logos + doc.publishers.drop(1).map { |publisher| copublisher_logo_html(publisher) }
        end

        def render_coverpage(doc)
          cover = super
          date = doc.reconfirmed_date
          return cover unless date

          "#{cover}<p class=\"reconfirmed\">Reconfirmed #{escape_html(date)}</p>"
        end

        private

        def copublisher_logo_html(publisher)
          name = Array(Array(publisher.name).first&.content).join
          label = CGI.escapeHTML(name.empty? ? publisher.abbreviation.to_s : name)
          src = Metanorma::Oiml::Document.publisher_logo(publisher)
          %(<span class="cover-logo">#{publisher_logo_image(src, label)}</span>)
        end

        def publisher_logo_image(src, label)
          return label if src.to_s.empty? || src.match?(/\A\s*(?:javascript|vbscript):/i)

          %(<img src="#{CGI.escapeHTML(src)}" alt="#{label}" height="48">)
        end
      end
    end
  end
end
