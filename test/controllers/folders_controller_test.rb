require "test_helper"

class FoldersControllerTest < ActionDispatch::IntegrationTest
  test "create, update and destroy" do
    user = create_user("jo")
    sign_in user

    post folders_path, params: { folder: { name: "Summer" } }
    folder = user.folders.first
    assert_redirected_to perfumes_path(folder_id: folder.id)

    patch folder_path(folder), params: { folder: { name: "Winter" } }
    assert_equal "Winter", folder.reload.name

    delete folder_path(folder)
    assert_equal 0, user.folders.count
  end
end
