require "test_helper"

class FormulaItemsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = create_user("jo")
    @garden = create_perfume(@user, "Garden")
    @one = add_ingredient(@garden, "base", "One", 10, 1)
    @two = add_ingredient(@garden, "base", "Two", 10, 3)
    sign_in @user
  end

  test "create adds a row at the end of the section" do
    post version_formula_items_path(@garden, section: "base"), as: :turbo_stream
    assert_response :success
    assert_equal FormulaItem.last, @garden.reload.items_in("base").last
  end

  test "update sends back all the results" do
    patch formula_item_path(@one), params: { formula_item: { weight: "2" } }, as: :json

    results = JSON.parse(response.body)
    two = results["items"].find { |item| item["id"] == @two.id }
    assert_equal "5.000", results["total_weight"]
    assert_equal "60.00%", two["cells"]["in_total"]
  end

  test "update with a new name creates an ingredient" do
    patch formula_item_path(@one), params: { formula_item: { ingredient_name: "Moon dust" } }, as: :json
    assert_equal "Moon dust", @one.reload.ingredient.name
    assert_equal @user, @one.ingredient.user
  end

  test "update sends the errors" do
    patch formula_item_path(@one), params: { formula_item: { dilution: "120" } }, as: :json
    assert_response :unprocessable_content
    assert_equal ["Dilution must be less than or equal to 100"], JSON.parse(response.body)["errors"]
  end

  test "sort changes the order and the section" do
    three = add_ingredient(@garden, "top", "Three", 10, 1)
    patch sort_formula_items_path(@garden), params: { section: "top", ids: [@two.id, three.id] }, as: :json

    assert_equal [@one], @garden.reload.items_in("base")
    assert_equal [@two, three], @garden.items_in("top")
  end

  test "destroy" do
    delete formula_item_path(@one), as: :json
    assert_equal "3.000", JSON.parse(response.body)["total_weight"]
  end

  test "users can't change the formulas of other users" do
    secret = add_ingredient(create_perfume(create_user("sam"), "Secret"), "base", "Musk", 10, 1)
    get perfumes_path # logs in before the 404s

    patch formula_item_path(secret), params: { formula_item: { weight: 5 } }, as: :json
    assert_response :not_found
    delete formula_item_path(secret), as: :json
    assert_response :not_found
  end
end
