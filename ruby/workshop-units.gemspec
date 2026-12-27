# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name = "workshop-units"
  spec.version = "1.0.0"
  spec.summary = "Torque, pressure, air flow, power, mass and inch conversions for a workshop"
  spec.authors = ["Justas Arbatauskis"]
  spec.homepage = "https://dirbtuvems.lt/"
  spec.license = "MIT"
  spec.metadata = { "source_code_uri" => "https://github.com/ello-lithuania/workshop-units" }
  spec.required_ruby_version = ">= 2.7"
  spec.files = Dir.chdir(__dir__) { Dir["lib/**/*.rb", "README.md", "LICENSE"] }
end
