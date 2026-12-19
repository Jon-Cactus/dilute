require "application_system_test_case"

class SheetTest < ApplicationSystemTestCase
  setup do
    @user = create_user("jo")
    @garden = create_perfume(@user, "Garden")
    sign_in @user
  end

  test "filling in a row" do
    Ingredient.create!(name: "Vanillin")
    item = FormulaItem.create!(version: @garden, section: "base")
    visit version_path(@garden)

    type(item, "ingredient_name", "vanillin")
    type(item, "alcohol", "99")
    type(item, "weight", "0,25")
    type(item, "comment", "Warm it first")
    row(item).find("[type=checkbox]").check
    assert_saved

    # The server filled in the material and the totals
    assert_equal "1", field(item, "dilution").value
    assert_equal "0.0025", row(item).find("[data-cell=raw_weight]").text
    assert_selector ".sheet-totals", text: "1.00%"

    item.reload
    assert_equal "Vanillin", item.name
    assert_equal 1, item.dilution
    assert_equal 0.25, item.weight
    assert_equal "Warm it first", item.comment
    assert item.mixed
  end

  test "a wrong number is marked and not saved" do
    item = add_ingredient(@garden, "base", "Vanillin", 10, 1)
    visit version_path(@garden)

    type(item, "dilution", "140")

    assert_text "Not saved: Dilution must be less than or equal to 100"
    assert_selector ".is-invalid"
    assert_equal 10, item.reload.dilution

    type(item, "dilution", "20")
    assert_saved
    assert_no_selector ".is-invalid"
  end

  test "a change made without a connection isn't shown as saved" do
    item = add_ingredient(@garden, "base", "Vanillin", 10, 1)
    visit version_path(@garden)

    page.driver.browser.network_conditions = { offline: true, latency: 0, throughput: -1 }
    type(item, "weight", "2")
    assert_text "That change wasn't saved"
    page.driver.browser.network_conditions = { offline: false, latency: 0, throughput: -1 }
  end

  test "choosing an accord fills in its dilution, and hovering over it shows its ingredients" do
    rose = create_accord(@user, "Rose")
    add_ingredient(rose, "materials", "Geraniol", 20, 1)
    add_ingredient(rose, "materials", "Citronellol", 10, 1)
    item = FormulaItem.create!(version: @garden, section: "accords")
    visit version_path(@garden)

    field(item, "accord_version_id").select("Rose V1")
    assert_saved
    assert_equal "15", field(item, "dilution").value
    assert field(item, "dilution").readonly?
    assert field(item, "alcohol").readonly?

    find(".navbar-brand").hover
    assert_no_text "Geraniol"
    field(item, "accord_version_id").hover
    within ".accord-card" do
      assert_text "15.00% material, 2.000 g made"
      assert_text "Geraniol 20 / 80 1.000 10.00% 66.67% 50.00%"
    end
  end

  test "the IFRA warning appears and disappears" do
    Ingredient.create!(name: "Coumarin", ifra_limit: 1.5)
    item = add_ingredient(@garden, "base", "Coumarin", 10, 2)
    add_ingredient(@garden, "top", "Ethanol", 0, 8)
    visit version_path(@garden)

    assert_text "Coumarin: 2% in the finished perfume, limit 1.5%"
    assert_selector ".over-limit", text: "1.5%"
    type(item, "weight", "1")
    assert_no_text "Over the IFRA limit"
    assert_no_selector ".over-limit"
  end

  test "adding and removing rows" do
    item = add_ingredient(@garden, "base", "Vanillin", 10, 1)
    visit version_path(@garden)

    within("#section-base") { assert_selector "tr", count: 1 }
    click_link "Add ingredient", match: :first
    within("#section-base") { assert_selector "tr", count: 2 }

    accept_confirm { row(item).click_button("Remove row") }
    within("#section-base") { assert_selector "tr", count: 1 }
    assert_saved
    assert_selector ".sheet-totals", text: "0.000 g"
    assert_equal 1, @garden.formula_items.reload.count
  end

  test "dragging rows" do
    one = add_ingredient(@garden, "base", "One", 10, 1)
    two = add_ingredient(@garden, "base", "Two", 10, 1)
    three = add_ingredient(@garden, "top", "Three", 10, 1)
    visit version_path(@garden)

    row(one).find(".row-handle").drag_to(row(two), html5: true)
    assert_saved
    assert_equal [two, one], @garden.reload.items_in("base")

    row(two).find(".row-handle").drag_to(row(three), html5: true)
    assert_selector "#section-top tr", count: 2
    assert_selector "#totals-top", text: "2.000"
    assert_saved
    assert_equal [one], @garden.reload.items_in("base")
  end

  test "the name, the folder and the notes save themselves" do
    folder = Folder.create!(name: "Summer", user: @user)
    visit version_path(@garden)

    fill_in "sheet-name", with: "Forest"
    select "Summer", from: "Folder"
    fill_in "Result", with: "Peach too powerful?"
    click_link "Perfumes"

    # The list already shows the new name, because Turbo waits for the last save
    assert_link "Forest"
    assert_equal folder, @garden.perfume.reload.folder
    assert_equal "Peach too powerful?", @garden.reload.result
  end

  test "versions are tabs" do
    item = add_ingredient(@garden, "base", "Vanillin", 10, 1)
    visit version_path(@garden)

    # The last change is in the copy, even if it's copied straight away
    type(item, "weight", "2")
    click_link "New version"
    assert_selector ".version-tab.active", text: "V2"
    assert_selector ".sheet-totals", text: "2.000 g"

    new_item = @garden.perfume.reload.latest_version.formula_items.first
    type(new_item, "weight", "5")
    click_link "V1"
    assert_selector ".version-tab.active", text: "V1"
    assert_selector ".sheet-totals", text: "2.000 g"

    fill_in "Version", with: "Trial\t"
    assert_selector ".version-tab.active", text: "Trial"

    accept_confirm { click_link "Delete Trial" }
    assert_selector ".version-tab", count: 1
    assert_selector ".sheet-totals", text: "5.000 g"
  end

  test "a new version of an accord doesn't change the perfumes that use the old one" do
    rose = create_accord(@user, "Rose")
    material = add_ingredient(rose, "materials", "Geraniol", 10, 1)
    add_accord(@garden, rose, 1)
    visit version_path(rose)

    click_link "New version"
    assert_selector ".version-tab.active", text: "V2"
    type(rose.accord.reload.latest_version.formula_items.first, "dilution", "50")
    assert_saved
    assert_equal 10, @garden.reload.concentration

    # But changing the version it uses does
    click_link "V1"
    assert_selector ".version-tab.active", text: "V1"
    type(material, "dilution", "40")
    click_link "Garden V1"
    assert_selector ".sheet-totals", text: "Final perfume concentration"
    assert_selector ".sheet-totals", text: "40.00%"
  end

  private

  def row(item)
    find("#formula-item-#{item.id}")
  end

  def field(item, name)
    row(item).find("[name='formula_item[#{name}]']")
  end

  # Types in a field and leaves it
  def type(item, name, text)
    field(item, name).set("#{text}\t")
  end

  def assert_saved
    assert_selector "#save-status", text: "All changes saved"
  end
end
