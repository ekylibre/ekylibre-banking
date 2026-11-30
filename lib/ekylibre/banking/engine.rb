module Ekylibre
  module Banking
    class Engine < ::Rails::Engine
      JAVASCRIPTS = %w[nordigen-bank-ui/selector.js banking/institution_selector.js].freeze

      initializer 'ekylibre-banking.i18n' do |app|
        app.config.i18n.load_path += Dir[Ekylibre::Banking::Engine.root.join('config', 'locales', '**', '*.yml')]
      end

      initializer 'ekylibre-banking.extend_navigation' do |_app|
        Ekylibre::Banking::ExtNavigation.add_navigation_xml_to_existing_tree
      end

      initializer 'ekylibre-banking.extend_toolbar' do |_app|
        Ekylibre::View::Addon.add(:main_toolbar, 'backend/cashes/sync_bank_account_toolbar', to: 'backend/cashes#show')
      end

      # Runs once the application is initialized
      config.after_initialize do
        # Deferred classic scripts loaded in this order after the application ones
        # (Propshaft serves app/assets/javascripts)
        JAVASCRIPTS.each do |path|
          Ekylibre::Extension.insert_js_file(path)
        end

        # Theme addon (tekyla theme, Dart Sass; the engine stylesheets are in its load paths)
        Ekylibre::Extension.insert_css_file('banking/all', themes: 'tekyla')
      end
    end
  end
end
