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
          logos + Metanorma::Oiml::Document.publishers(doc).drop(1)
            .map { |publisher| copublisher_logo_html(publisher) }
        end

        # The theme's cover template renders through the shared front
        # matter, which carries no publisher logos of its own: the logo
        # spans (and the copublisher's) ride in as an assign, or the cover
        # shows none.
        def front_matter_assigns(doc)
          super.merge('publisher_logos' => publisher_logos_html(doc),
                      'reconfirmed_html' => reconfirmed_html(doc))
        end

        def render_coverpage(doc)
          "#{super}#{reconfirmed_html(doc)}"
        end

        def reconfirmed_html(doc)
          date = Metanorma::Oiml::Document.reconfirmed_date(doc)
          return unless date

          %(<p class="reconfirmed">Reconfirmed #{escape_html(date)}</p>)
        end

        private

        def copublisher_logo_html(publisher)
          name = Array(Array(publisher.name).first&.content).join
          abbreviation = publisher.abbreviation
          abbreviation = abbreviation.content if abbreviation.respond_to?(:content)
          label = CGI.escapeHTML(name.empty? ? abbreviation.to_s : name)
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
