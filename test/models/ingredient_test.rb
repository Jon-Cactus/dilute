require "test_helper"

class IngredientTest < ActiveSupport::TestCase
  setup do
    @user = create_user("jo")
    @vanillin = Ingredient.create!(name: "Vanillin")
  end

  test "finds an ingredient of the catalogue by its name" do
    assert_equal @vanillin, Ingredient.find_or_build(" vanillin ", @user)
  end

  test "builds a new ingredient for the user when the name is new" do
    ingredient = Ingredient.find_or_build("Moon dust", @user)

    assert ingredient.new_record?
    assert_equal "Moon dust", ingredient.name
    assert_equal @user, ingredient.user
  end

  test "users don't find the ingredients of other users" do
    secret = Ingredient.create!(name: "Secret", user: create_user("sam"))
    assert_not_equal secret, Ingredient.find_or_build("Secret", @user)
  end

  test "can't be deleted while a formula uses it" do
    item = add_ingredient(create_perfume(@user, "Garden"), "base", "Vanillin", 10, 1)

    assert_not @vanillin.destroy
    item.destroy
    assert @vanillin.reload.destroy
  end
end
