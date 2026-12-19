require "test_helper"

class FormulaItemTest < ActiveSupport::TestCase
  setup do
    @user = create_user("jo")
    @garden = create_perfume(@user, "Garden")
  end

  test "the alcohol is what the material leaves of 100%" do
    item = add_ingredient(@garden, "base", "Labdanum", 10, 1)
    assert_equal 90, item.alcohol

    item.update(alcohol: "99")
    assert_equal 1, item.dilution
  end

  test "a solvent fills in its 0%, and the next ingredient doesn't keep it" do
    Ingredient.create!(name: "Ethanol", default_dilution: 0)
    item = add_ingredient(@garden, "top", "Labdanum", 5, 1)

    item.update(ingredient_name: "Ethanol")
    assert_equal 0, item.dilution
    item.update(ingredient_name: "Labdanum")
    assert_equal 10, item.dilution
  end

  test "the dilution is between 0 and 100 and the weight isn't negative" do
    item = add_ingredient(@garden, "base", "Labdanum", 10, 1)

    assert_not item.update(dilution: 101)
    assert_not item.update(dilution: -1)
    assert_not item.update(dilution: 10, weight: -1)
    assert item.update(weight: 0)
  end

  test "the dilution of an accord row can't be typed" do
    rose = create_accord(@user, "Rose")
    item = add_accord(@garden, rose, 1)

    assert_not item.update(dilution: 5)
    assert_not item.update(alcohol: "95")
  end

  test "can't use the accord of another user" do
    oud = create_accord(create_user("sam"), "Oud")
    item = FormulaItem.new(version: @garden, section: "accords", accord_version: oud)
    assert_not item.valid?
  end
end
