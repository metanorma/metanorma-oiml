# frozen_string_literal: true

module Metanorma
  module Oiml
    module Html
      # OIML documents render iso-style; the OIML root uses the ISO
      # section classes the parent renderer already registers — only
      # the root itself needs dispatch (exact-class, OGC pattern).
      class Renderer < Metanorma::Iso::Html::Renderer
        THEME_DIR = File.expand_path('../../../../data/themes/oiml', __dir__)

        register_render 'Metanorma::Oiml::Document::Root', :render_document

        def resolve_theme
          return load_theme_override(@theme_override) if @theme_override
          return legacy_oiml_theme unless respond_to?(:publisher_logo_spans, true)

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

        def legacy_oiml_theme
          path = File.join(THEME_DIR, 'theme.yaml')
          config = YAML.safe_load_file(path)
          records = config.delete('logos')
          config.delete('logo_slots')
          config['logos_light'] = legacy_logo_map(records, 'color-light')
          config['logos_dark'] = legacy_logo_map(records, 'color-dark')
          Metanorma::Html::Theme.validate_config!(config, path)
          Metanorma::Html::Theme.from_yaml(config.to_yaml).tap { |theme| theme.theme_dir = THEME_DIR }
        end

        def legacy_logo_map(records, style)
          records.select { |record| record['use'] == 'cover' && record['style'] == style }
                 .to_h { |record| record.values_at('publisher', 'file') }
        end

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
