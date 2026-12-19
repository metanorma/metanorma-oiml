# frozen_string_literal: true

require_relative "lib/metanorma/oiml/sts/version"

Gem::Specification.new do |spec|
  spec.name = "metanorma-oiml"
  spec.version = Metanorma::Oiml::Sts::VERSION
  spec.authors       = ["Ribose Inc."]
  spec.email = ["info@oiml.org"]

  spec.summary       = "Metanorma for the OIML"
  spec.description   = "Metanorma for the OIML."

  spec.homepage = "https://github.com/metanorma/metanorma-oiml"
  spec.license = "MIT"
  spec.required_ruby_version = Gem::Requirement.new(">= 3.0.0")

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["lib/**/*", "exe/*", "schematron/**/*", "data/**/*", "README*",
        "LICENSE*"]
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "metanorma-document", "~> 0.5.33"
  spec.add_dependency "metanorma-iso", "~> 3.5.59"
  spec.add_dependency "metanorma", "~> 3.5.54"
  spec.add_dependency "metanorma-plugin-glossarist", "~> 0.5"
  spec.add_dependency "metanorma-plugin-lutaml", "~> 0.7", ">= 0.7.74"
  spec.add_dependency "metanorma-plugin-plantuml", "~> 1.0.0"
  spec.add_dependency "lutaml", "~> 0.12.20"
  spec.add_dependency "sts", ">= 0.5.6"
  spec.add_dependency "mml", "~> 2.3"
  spec.add_dependency "moxml", "~> 0.6.55"
  spec.add_dependency "thor", ">= 1.2"
end
