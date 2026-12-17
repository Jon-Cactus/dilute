require "test_helper"

class IngredientsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = create_user("jo")
    sign_in @user
  end

  test "create and update" do
    post ingredients_path, params: { ingredient: { name: "Smoke", ifra_limit: "1.5" } }
    ingredient = @user.ingredients.first
    assert_equal 1.5, ingredient.ifra_limit

    patch ingredient_path(ingredient), params: { ingredient: { ifra_limit: "140" } }
    assert_response :unprocessable_content
  end

  test "the catalogue can't be changed" do
    vanillin = Ingredient.create!(name: "Vanillin")
    get ingredients_path
    assert_select "td", "Vanillin"
    patch ingredient_path(vanillin), params: { ingredient: { name: "Changed" } }
    assert_response :not_found
  end
end
