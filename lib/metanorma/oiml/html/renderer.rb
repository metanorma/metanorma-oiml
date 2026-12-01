# frozen_string_literal: true

module Metanorma
  module Oiml
    module Html
      # OIML documents render iso-style; the OIML root uses the ISO
      # section classes the parent renderer already registers — only
      # the root itself needs dispatch (exact-class, OGC pattern).
      class Renderer < Metanorma::Iso::Html::Renderer
        # Per-class flavor theme dir seam (metanorma-iso#1929): the
        # renderer reads this gem's themes/oiml through
        # Theme.from_theme_dir, never the engine's copies. Declared on
        # this class, not inherited from the ISO renderer.
        @theme_dir = THEME_DIR

        register_render "Metanorma::Oiml::Document::Root", :render_document

        def render_coverpage(doc)
          cover = super
          date = doc.reconfirmed_date
          return cover unless date

          "#{cover}<p class=\"reconfirmed\">Reconfirmed #{escape_html(date)}</p>"
        end
      end
    end
  end
end
