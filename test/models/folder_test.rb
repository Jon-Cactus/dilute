require "test_helper"

class FolderTest < ActiveSupport::TestCase
  test "deleting a folder keeps its perfumes" do
    user = create_user("jo")
    folder = Folder.create!(name: "Summer", user: user)
    perfume = Perfume.create!(name: "Garden", user: user, folder: folder)

    folder.destroy

    assert_nil perfume.reload.folder
  end
end
