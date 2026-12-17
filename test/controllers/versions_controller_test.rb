require "test_helper"

class VersionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = create_user("jo")
    @garden = create_perfume(@user, "Garden")
    sign_in @user
  end

  test "copy creates a version and goes to it" do
    post copy_version_path(@garden)
    assert_redirected_to version_path(Version.last)
    assert_equal 2, @garden.perfume.versions.count
  end

  test "the only version can't be deleted" do
    delete version_path(@garden)
    assert_equal "You can't delete the only version.", flash[:alert]

    copy = @garden.copy
    delete version_path(copy)
    assert_equal [@garden], @garden.perfume.versions.reload.to_a
  end

  test "an accord version that is used in a perfume can't be deleted" do
    rose = create_accord(@user, "Rose")
    rose.copy
    add_accord(@garden, rose, 1)

    delete version_path(rose)

    assert_equal "V1 is used in Garden V1.", flash[:alert]
    assert_equal 2, rose.accord.versions.count
  end

  test "summary shows what is inside an accord" do
    rose = create_accord(@user, "Rose")
    add_ingredient(rose, "materials", "Geraniol", 20, 1)
    get summary_version_path(rose)
    assert_select "td", "Geraniol"
    assert_select "td", "20 / 80"
  end

  test "users can't see or change the versions of other users" do
    secret = create_perfume(create_user("sam"), "Secret")
    get perfumes_path # logs in before the 404s

    get version_path(secret)
    assert_response :not_found
    patch version_path(secret), params: { version: { name: "Mine" } }, as: :json
    assert_response :not_found
    post copy_version_path(secret)
    assert_response :not_found
    delete version_path(secret)
    assert_response :not_found
  end
end
