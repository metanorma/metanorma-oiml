# frozen_string_literal: true

source "https://rubygems.org"

gemspec
gem "metanorma-mirror", "~> 1.0"
gem "metanorma-standoc", "~> 3.5.42"
gem "metanorma-iso", "~> 3.5"
gem "metanorma-core", "~> 0.2.7" # published flavor/taste table (metanorma-core#18)
gem "isodoc", "~> 3.7.46"
# 0.8.213 drops the element_order of plan-hydrated content-bearing
# models (an STS xref loses its text): held at the last good release
# until lutaml-model#1369 ships.
gem "lutaml-model", "0.8.212"

group :development do
  gem "pry"
  gem "rake"
  gem "rspec"
  gem "rubocop"
end
