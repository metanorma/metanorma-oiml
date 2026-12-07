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

  spec.add_dependency "metanorma-document", "~> 0.5.17"
  spec.add_dependency "metanorma-iso", "~> 3.5.33"
  spec.add_dependency "metanorma-standoc", "~> 3.5.42"
  spec.add_dependency "lutaml-model", "~> 0.8.211"
  spec.add_dependency "sts", ">= 0.5.6"
  spec.add_dependency "mml", "~> 2.3"
  spec.add_dependency "moxml", "~> 0.6.0"
  spec.add_dependency "thor", ">= 1.2"
end
