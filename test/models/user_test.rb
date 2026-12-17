require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "username must be unique" do
    create_user("jo")
    user = User.new(username: "JO", email: "other@example.com", password: "password")
    assert_not user.valid?
  end

  test "deleting a user deletes everything they made" do
    user = create_user("jo")
    Folder.create!(name: "Summer", user: user)
    accord = create_accord(user, "Rose")
    add_ingredient(accord, "materials", "My rose", 10, 1)
    perfume = create_perfume(user, "Garden")
    add_accord(perfume, accord, 1)

    user.destroy

    assert_equal 0, Perfume.count
    assert_equal 0, Accord.count
    assert_equal 0, Version.count
    assert_equal 0, FormulaItem.count
    assert_equal 0, Ingredient.count
  end
end
