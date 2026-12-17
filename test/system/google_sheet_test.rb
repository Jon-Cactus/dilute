require "application_system_test_case"

# The app has to give the same results as the Google Sheet it replaces
class GoogleSheetTest < ApplicationSystemTestCase
  # [name, dilution, weight, % in finished perfume, % in concentrate, % in total perfume]
  BASE_NOTES = [
    ["Vanillin", 1, 0.075, "0.04%", "0.75%", "4.35%"],
    ["Labdanum", 1, 0.250, "0.15%", "2.50%", "14.50%"],
    ["Hexyl Benzoate", 1, 0.010, "0.01%", "0.10%", "0.58%"],
    ["Zingerone", 10, 0.015, "0.09%", "1.50%", "0.87%"],
    ["Patchouli", 1, 0.100, "0.06%", "1.00%", "5.80%"],
    ["Clearwood Prisma", 10, 0.010, "0.06%", "1.00%", "0.58%"],
    ["Oakmoss", 1, 0.100, "0.06%", "1.00%", "5.80%"],
    ["Pink Pepper", 10, 0.005, "0.03%", "0.50%", "0.29%"],
    ["Ambranum", 10, 0.023, "0.13%", "2.30%", "1.33%"],
    ["Amber Xtreme", 1, 0.010, "0.01%", "0.10%", "0.58%"],
    ["Ethylene Brassylate", 10, 0.041, "0.24%", "4.10%", "2.38%"],
    ["Helvetolide", 10, 0.050, "0.29%", "5.00%", "2.90%"]
  ]

  test "same results as the Google Sheet" do
    user = create_user("jo")
    sandalwood = create_accord(user, "Creamy Sandalwood")
    add_ingredient(sandalwood, "materials", "Javanol", 9.17, 1)

    perfume = create_perfume(user, "Cool Perfume")
    accord_item = add_accord(perfume, sandalwood, 0.450)
    items = BASE_NOTES.map { |row| add_ingredient(perfume, "base", row[0], row[1], row[2]) }
    # The rows that aren't visible in the screenshot of the Google Sheet
    add_ingredient(perfume, "base", "Last base note", 10, 0.050)
    add_ingredient(perfume, "top", "Mid and top notes", 6.321, 0.535)

    sign_in user
    visit version_path(perfume)

    assert_text "1.724 g"
    assert_text "0.100 g"
    assert_text "5.80%"
    assert_equal ["2.39%", "41.29%", "26.10%"], percentages(accord_item)
    BASE_NOTES.each_with_index do |row, index|
      assert_equal row.last(3), percentages(items[index]), row[0]
    end
  end

  def percentages(item)
    row = find("#formula-item-#{item.id}")
    ["raw_in_finished", "raw_in_concentrate", "in_total"].map do |name|
      row.find("[data-cell=#{name}]").text
    end
  end
end
