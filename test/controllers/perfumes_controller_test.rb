require "test_helper"

class PerfumesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = create_user("jo")
    @folder = Folder.create!(name: "Summer", user: @user)
    @garden = Perfume.create!(name: "Garden", user: @user, folder: @folder)
    @harbour = Perfume.create!(name: "Harbour", user: @user)
    sign_in @user
  end

  test "visitors have to log in" do
    sign_out @user
    get perfumes_path
    assert_redirected_to new_user_session_path
  end

  test "index can be filtered by folder" do
    get perfumes_path
    assert_select "a", "Garden"
    assert_select "a", "Harbour"

    get perfumes_path(folder_id: @folder.id)
    assert_select "a", "Garden"
    assert_select "a", { text: "Harbour", count: 0 }

    get perfumes_path(folder_id: "none")
    assert_select "a", { text: "Garden", count: 0 }
    assert_select "a", "Harbour"
  end

  test "show goes to the latest version" do
    new_version = @garden.latest_version.copy
    get perfume_path(@garden)
    assert_redirected_to version_path(new_version)
  end

  test "create puts the perfume in the folder" do
    post perfumes_path(folder_id: @folder.id)
    assert_equal @folder, Perfume.last.folder
  end

  test "update" do
    patch perfume_path(@garden), params: { perfume: { name: "Forest" } }, as: :json
    assert_response :success
    assert_equal "Forest", @garden.reload.name

    patch perfume_path(@garden), params: { perfume: { name: "" } }, as: :json
    assert_response :unprocessable_content
    assert_equal "Forest", @garden.reload.name
  end

  test "destroy" do
    delete perfume_path(@garden)
    assert_redirected_to perfumes_path
    assert_equal [@harbour], @user.perfumes.reload.to_a
  end

  test "users can't see the perfumes of other users" do
    other = Perfume.create!(name: "Secret", user: create_user("sam"))
    get perfumes_path
    assert_select "a", { text: "Secret", count: 0 }
    get perfume_path(other)
    assert_response :not_found
  end
end
