ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    def create_user(username)
      User.create!(username: username, email: "#{username}@example.com", password: "password")
    end

    # Creates a perfume and returns its first version, without the empty rows
    def create_perfume(user, name)
      version = Perfume.create!(name: name, user: user).latest_version
      version.formula_items.destroy_all
      version.reload
    end

    def create_accord(user, name)
      version = Accord.create!(name: name, user: user).latest_version
      version.formula_items.destroy_all
      version.reload
    end

    def add_ingredient(version, section, ingredient_name, dilution, weight)
      item = FormulaItem.new(version: version, section: section, position: version.formula_items.count)
      item.ingredient_name = ingredient_name
      item.dilution = dilution
      item.weight = weight
      item.save!
      version.reload
      item
    end

    def add_accord(version, accord_version, weight)
      item = FormulaItem.create!(version: version, section: "accords", accord_version: accord_version, weight: weight)
      version.reload
      item
    end
  end
end

module ActionDispatch
  class IntegrationTest
    include Devise::Test::IntegrationHelpers
  end
end
