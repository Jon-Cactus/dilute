require "test_helper"

class VersionTest < ActiveSupport::TestCase
  setup do
    @user = create_user("jo")
    @garden = create_perfume(@user, "Garden")
  end

  # ----- The calculations -----

  test "calculates the weights and the concentration" do
    add_ingredient(@garden, "base", "Labdanum", 1, 0.25)
    add_ingredient(@garden, "top", "Pink pepper", 10, 0.75)
    add_ingredient(@garden, "top", "Ethanol", 0, 1)

    assert_equal 2, @garden.total_weight
    assert_equal 0.0775, @garden.concentrate_weight
    assert_equal 3.875, @garden.concentration
  end

  test "an empty formula has a concentration of 0" do
    assert_equal 0, @garden.concentration
  end

  test "an accord row uses the dilution of the accord" do
    accord = create_accord(@user, "Sandalwood")
    add_ingredient(accord, "materials", "Javanol", 10, 1)
    add_ingredient(accord, "materials", "Ebanol", 20, 1)
    item = add_accord(@garden, accord, 2)

    assert_equal 15, accord.concentration
    assert_equal 0.3, @garden.concentrate_weight

    # Unless another dilution is typed in the row
    item.update(dilution: 5)
    assert_equal 0.1, @garden.reload.concentrate_weight
  end

  # ----- The IFRA limits -----

  test "adds up an ingredient in the rows and inside the accords" do
    coumarin = Ingredient.create!(name: "Coumarin", ifra_limit: 1.5)
    accord = create_accord(@user, "Fougere")
    add_ingredient(accord, "materials", "Coumarin", 10, 1)
    add_ingredient(accord, "materials", "Lavender", 10, 1)
    accord_item = add_accord(@garden, accord, 2)
    item = add_ingredient(@garden, "base", "Coumarin", 10, 1)
    add_ingredient(@garden, "top", "Ethanol", 0, 7)

    # 0.1 g in its own row and 0.1 g inside the accord, in 10 g of perfume
    assert_equal 0.2, @garden.raw_weight_of(coumarin)
    assert_equal [coumarin], @garden.ingredients_over_limit
    assert item.reload.over_limit?
    assert accord_item.reload.over_limit?

    item.update(weight: 0.1)
    assert_empty @garden.reload.ingredients_over_limit
  end

  test "ingredients of the same group share one limit" do
    Ingredient.create!(name: "Oakmoss", ifra_limit: 0.1, ifra_group: "Oakmoss and treemoss")
    Ingredient.create!(name: "Treemoss", ifra_limit: 0.1, ifra_group: "Oakmoss and treemoss")
    add_ingredient(@garden, "base", "Oakmoss", 1, 0.6)
    add_ingredient(@garden, "top", "Ethanol", 0, 8.8)
    assert_empty @garden.ingredients_over_limit

    add_ingredient(@garden, "base", "Treemoss", 1, 0.6)
    assert_equal 1, @garden.ingredients_over_limit.count
  end

  # ----- Copying -----

  test "a copy has the same formula, without the result and the checks" do
    @garden.update(description: "Green and wet", result: "Too strong")
    item = add_ingredient(@garden, "base", "Labdanum", 1, 0.25)
    item.update(mixed: true, comment: "Warm it first")

    copy = @garden.reload.copy
    new_item = copy.formula_items.first

    assert_equal "V2", copy.name
    assert_equal @garden.perfume, copy.perfume
    assert_equal "Green and wet", copy.description
    assert_nil copy.result
    assert_equal ["Labdanum", 1, 0.25, "Warm it first"], [new_item.name, new_item.dilution, new_item.weight, new_item.comment]
    assert_not new_item.mixed
  end

  test "changing a copy doesn't change the original" do
    add_ingredient(@garden, "base", "Labdanum", 1, 0.25)
    copy = @garden.copy
    copy.formula_items.first.update(weight: 5)

    assert_equal 0.25, @garden.reload.total_weight
  end

  test "a copy keeps the accord versions and their typed dilutions" do
    rose = create_accord(@user, "Rose")
    add_accord(@garden, rose, 1).update(dilution: 5)

    new_item = @garden.reload.copy.formula_items.first

    assert_equal rose, new_item.accord_version
    assert_equal 5, new_item.dilution
  end

  test "the name of a copy is the next free number" do
    second = @garden.copy
    assert_equal "V2", second.name
    assert_equal "V3", @garden.copy.name

    second.update(name: "V1.9")
    assert_equal "V1.10", second.copy.name
    second.update(name: "Summer")
    assert_equal "Summer 2", second.copy.name
  end

  test "two versions of a perfume can't have the same name" do
    copy = @garden.copy
    assert_not copy.update(name: "V1")
  end
end
