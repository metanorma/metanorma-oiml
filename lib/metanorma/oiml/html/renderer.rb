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

        def resolve_theme
          return load_theme_override(@theme_override) if @theme_override

          legacy = !respond_to?(:publisher_logo_spans, true)
          return standalone_oiml_theme(legacy) if legacy || !self.class.respond_to?(:theme_dir)

          super
        end

        def publisher_logos_html(doc)
          logos = if respond_to?(:publisher_logo_spans, true)
                    publisher_logo_spans(slot: 'cover', height: 48, span_class: 'cover-logo')
                  else
                    legacy_cover_logos
                  end
          logos + doc.publishers.drop(1).map { |publisher| copublisher_logo_html(publisher) }
        end

        private

        # Older ISO releases ship a parent theme in the old logo format.
        def standalone_oiml_theme(legacy)
          path = File.join(THEME_DIR, 'theme.yaml')
          config = YAML.safe_load_file(path)
          config.delete('extends')
          apply_legacy_logos(config) if legacy
          Metanorma::Html::Theme.validate_config!(config, path)
          Metanorma::Html::Theme.from_yaml(config.to_yaml).tap { |theme| theme.theme_dir = THEME_DIR }
        end

        def apply_legacy_logos(config)
          records = config.delete('logos')
          config.delete('logo_slots')
          config['logos_light'] = legacy_logo_map(records, 'color-light')
          config['logos_dark'] = legacy_logo_map(records, 'color-dark')
        end

        def legacy_cover_logos
          { 'light' => theme.logos_light, 'dark' => theme.logos_dark }.filter_map do |style, logos|
            filename = logos['OIML']
            svg = load_logo_svg(filename, height: 48) if filename
            %(<span class="cover-logo cover-logo-#{style}">#{svg}</span>) if svg
          end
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
