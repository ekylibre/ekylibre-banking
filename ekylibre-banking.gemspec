# Maintain your gem's version:
require_relative 'lib/ekylibre/banking/version'

# Describe your gem and declare its dependencies:
Gem::Specification.new do |spec|
  spec.name = 'ekylibre-banking'
  spec.version = Ekylibre::Banking::VERSION
  spec.authors = ['Ekylibre developers']
  spec.email = ['dev@ekylibre.com']

  spec.summary = 'Banking plugin for Ekylibre'
  spec.required_ruby_version = '>= 3.2'
  spec.homepage = 'https://www.ekylibre.com'
  spec.license = 'AGPL-3.0-only'

  spec.files = Dir.glob(%w[{app,config,db,lib}/**/* LICENSE.md])

  spec.add_dependency 'nordigen-ruby'
  spec.add_dependency 'securerandom'


  spec.require_path = ['lib']
end
