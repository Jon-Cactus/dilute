require "test_helper"

class AccordsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = create_user("jo")
    @rose = create_accord(@user, "Rose")
    sign_in @user
  end

  test "an accord that is used in a perfume can't be deleted" do
    garden = create_perfume(@user, "Garden")
    add_accord(garden, @rose, 1)

    get accords_path
    assert_select "a", "Garden"
    delete accord_path(@rose.accord)
    assert_equal "Rose is used in Garden.", flash[:alert]
    assert_equal 1, @user.accords.count

    garden.perfume.destroy
    delete accord_path(@rose.accord)
    assert_equal 0, @user.accords.count
  end
end
