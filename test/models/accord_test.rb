require "test_helper"

class AccordTest < ActiveSupport::TestCase
  test "knows the perfumes that use any of its versions" do
    user = create_user("jo")
    rose_v1 = create_accord(user, "Rose")
    rose_v2 = rose_v1.copy
    garden = create_perfume(user, "Garden")
    add_accord(garden, rose_v1, 1)
    add_accord(garden, rose_v2, 1)

    assert_equal [garden.perfume], rose_v1.accord.reload.perfumes
  end
end
