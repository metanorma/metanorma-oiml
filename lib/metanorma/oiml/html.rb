# frozen_string_literal: true

require "metanorma/iso/html"
require 'metanorma/oiml/document'

module Metanorma
  module Oiml
    # HTML format slice for the flavor: the renderer, registered with
    # the harness from oiml/document.rb. Renders iso-style; the OIML
    # root uses the ISO section classes the ISO renderer registers.
    module Html
      autoload :Renderer, "#{__dir__}/html/renderer"

      # The flavor's full theme directory: theme.yaml, assets/ and
      # templates/ under themes/oiml/ (metanorma-document#219: the
      # engine goes asset-free; the flavor gem is the asset home).
      THEMES_DIR = File.expand_path("themes", __dir__).freeze
      THEME_DIR = File.join(THEMES_DIR, "oiml").freeze

      # The OIML flavor owns its presentation theme: register it so
      # metanorma-document resolves Theme.load(:oiml) to this gem's
      # copy (iso#1929 / iho / cc#590 pattern), ahead of any
      # engine-hosted copy.
      Metanorma::Html::Theme.register_themes_dir(THEMES_DIR)
    end
  end
end
