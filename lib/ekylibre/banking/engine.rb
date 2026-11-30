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

      # Runs once the application is initialized: the core has written the theme addons file
      config.after_initialize do
        # Deferred classic scripts loaded in this order after the application ones
        # (Propshaft serves app/assets/javascripts)
        JAVASCRIPTS.each do |path|
          Ekylibre::Plugin.javascripts << path unless Ekylibre::Plugin.javascripts.include?(path)
        end

        # Theme addon: tmp/plugins/theme-addons/themes/tekyla/plugins.scss is imported by the
        # tekyla theme (Dart Sass), the engine stylesheets being in its load paths
        file = Rails.root.join('tmp', 'plugins', 'theme-addons', 'themes', 'tekyla', 'plugins.scss')
        import = '@import "banking/all";'
        if file.exist? && !file.read.include?(import)
          File.open(file, 'a') { |f| f.puts(import) }
        end
      end
    end
  end
end
