require "test_helper"

class PerfumeTest < ActiveSupport::TestCase
  setup do
    @user = create_user("jo")
  end

  test "starts with a V1 that has three empty rows per section" do
    perfume = Perfume.create!(name: "Garden", user: @user)
    version = perfume.latest_version

    assert_equal "V1", version.name
    assert_equal 3, version.items_in("accords").count
    assert_equal 3, version.items_in("base").count
    assert_equal 3, version.items_in("middle").count
    assert_equal 3, version.items_in("top").count
  end

  test "can't go in the folder of another user" do
    folder = Folder.create!(name: "Private", user: create_user("sam"))
    perfume = Perfume.new(name: "Garden", user: @user, folder: folder)
    assert_not perfume.valid?
  end
end
