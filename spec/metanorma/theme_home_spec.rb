# frozen_string_literal: true

require_relative '../spec_helper'
require 'metanorma/oiml/html'
require 'metanorma/html'

# The flavor's theme home (metanorma-document#219): the gem's
# lib/metanorma/oiml/themes/oiml/ carries the complete theme — the
# records-schema theme.yaml, the cover/intro templates it declares and
# the assets they reference — registered with the metanorma-document
# theme system at load, so plain Theme.load resolves to this gem.
RSpec.describe 'metanorma-oiml theme home' do
  let(:loaded) { Metanorma::Html::Theme.load('oiml') }

  it 'registers the gem themes dir with the theme system' do
    expect(Metanorma::Html::Theme.themes_dirs)
      .to include(Metanorma::Oiml::Html::THEMES_DIR)
  end

  it 'resolves Theme.load(:oiml) to a complete home carrying this body' do
    # The gem dir is the canonical oiml home; while the transient
    # metanorma-taste 1.1.30 data-dir home still exists in a bundle it
    # may win the registration-order walk — it carries the same bytes,
    # so whichever home resolves must be one of the two. The strict
    # gem-dir resolution is asserted by the metanorma-taste homes spec
    # once the taste data-dir home retires (>= 1.1.31).
    theme_dir = File.expand_path(loaded.theme_dir)
    interim_taste_home = Metanorma::Html::Theme.single_theme_dirs.include?(theme_dir)
    expect(loaded.theme_dir == Metanorma::Oiml::Html::THEME_DIR ||
           interim_taste_home).to be(true)
  end
end

RSpec.describe 'metanorma-oiml theme home assets' do
  let(:theme) { Metanorma::Html::Theme.from_theme_dir(Metanorma::Oiml::Html::THEME_DIR) }

  it 'keeps the declared logo record resolvable' do
    expect(theme.publishers).to eq(['OIML'])
    theme.logo_slots.each do |slot|
      expect(
        theme.logos.any? do |record|
          [record.use, record.style] == [slot.use, slot.style]
        end
      ).to be(true), "unresolvable logo_slots entry #{slot.inspect}"
    end
    theme.logos.map(&:file).each do |file|
      expect(File.file?(theme.resolve_asset(file))).to be(true),
                                                       "missing asset #{file}"
    end
  end

  it 'keeps the declared templates on disk' do
    [theme.cover_template, theme.intro_template].compact.each do |tpl|
      expect(File.file?(theme.resolve_template(tpl))).to be(true)
    end
  end

  it 'serves the flavor theme from the renderer seam' do
    expect(Metanorma::Oiml::Html::Renderer.theme_dir)
      .to eq(Metanorma::Oiml::Html::THEME_DIR)
  end
end
