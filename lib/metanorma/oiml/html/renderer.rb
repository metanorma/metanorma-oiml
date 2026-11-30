# frozen_string_literal: true

module Metanorma
  module Oiml
    module Html
      # OIML documents render iso-style; the OIML root uses the ISO
      # section classes the parent renderer already registers — only
      # the root itself needs dispatch (exact-class, OGC pattern).
      class Renderer < Metanorma::Iso::Html::Renderer
        THEME_DIR = File.expand_path('../../../../data/themes/oiml', __dir__)

        register_render "Metanorma::Oiml::Document::Root", :render_document

        def resolve_theme
          return super unless respond_to?(:publisher_logo_spans, true)
          return load_theme_override(@theme_override) if @theme_override

          Metanorma::Html::Theme.from_theme_dir(THEME_DIR)
        end

        def publisher_logos_html(doc)
          logos = if respond_to?(:publisher_logo_spans, true)
                    publisher_logo_spans(slot: 'cover', height: 48, span_class: 'cover-logo')
                  else
                    Array(super)
                  end
          logos + doc.publishers.drop(1).map { |publisher| copublisher_logo_html(publisher) }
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
