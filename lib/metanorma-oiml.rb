# frozen_string_literal: true

# Top-level entry point for the metanorma-oiml gem. Loads the STS
# conversion library; the native Ruby API is `Metanorma::Oiml::Sts.convert`
# and `Metanorma::Oiml::Sts.validate`.
#
# External requires are fine at the entry point; everything inside
# lib/metanorma/oiml/ uses autoload declared in the parent namespace's
# file (lib/metanorma/oiml/sts.rb, lib/metanorma/oiml/html.rb, etc.).
require "metanorma/oiml/sts"
# The HTML slice registers the flavor's theme home
# (lib/metanorma/oiml/themes/oiml/) with the metanorma-document theme
# system at load, so Theme.load(:oiml) resolves to this gem wherever
# the gem is required (iho/cc pattern).
require "metanorma/oiml/html"
