# One version (V1, V2...) of a perfume or an accord.
# The formula belongs to the version, so all the totals are calculated here.
class Version < ApplicationRecord
  belongs_to :perfume, optional: true, touch: true
  belongs_to :accord, optional: true, touch: true
  has_many :formula_items, dependent: :destroy
  # Only for the versions of an accord: the rows of the perfumes that use it
  has_many :accord_uses, class_name: "FormulaItem", foreign_key: :accord_version_id, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { scope: [:perfume_id, :accord_id] }, length: { maximum: 30 }

  # Loads everything the calculations need at once, to avoid N+1 queries
  def self.with_formula
    accord_details = { accord_version: [:accord, { formula_items: :ingredient }] }
    includes(:perfume, :accord, formula_items: [:ingredient, accord_details])
  end

  # The perfume or the accord this version belongs to
  def parent
    perfume || accord
  end

  def user
    parent.user
  end

  # "perfume" or "accord", for the texts on the page
  def kind
    perfume ? "perfume" : "accord"
  end

  def full_name
    "#{parent.name} #{name}"
  end

  # The versions of perfumes that use this version of an accord
  def used_in
    accord_uses.map(&:version).uniq
  end

  # ----- The formula -----

  def sections
    perfume ? Perfume::SECTIONS : Accord::SECTIONS
  end

  def items_in(section)
    items = formula_items.select { |item| item.section == section }
    items.sort_by(&:position)
  end

  # Every section starts with three empty rows
  def add_starting_rows
    sections.each_key do |section|
      3.times do |index|
        FormulaItem.create(version: self, section: section, position: index)
      end
    end
  end

  # Creates a new version with the same formula, ready for the next trial
   # Creates a new version with the same formula, ready for the next trial
  def copy
    new_version = Version.new(name: next_name, formulated_on: Date.current, description: description, notes: notes)
    new_version.perfume = perfume
    new_version.accord = accord

    # If one row can't be saved, nothing is saved
    Version.transaction do
      new_version.save!

      formula_items.each do |item|
        new_item = item.dup
        new_item.version = new_version
        new_item.mixed = false
        new_item.save!
      end
    end

    return new_version
  end

  # ----- The calculations -----

  # Grams of everything in the bottle, alcohol included
  def total_weight
    formula_items.sum(&:grams)
  end

  # Grams of undiluted material
  def concentrate_weight
    formula_items.sum(&:raw_weight)
  end

  # How much of the finished perfume or accord is undiluted material, in %
  def concentration
    percentage_of_total(concentrate_weight)
  end

  def percentage_of_total(weight)
    return 0 if total_weight.zero?

    weight / total_weight * 100
  end

  def percentage_of_concentrate(weight)
    return 0 if concentrate_weight.zero?

    weight / concentrate_weight * 100
  end

  # ----- The IFRA limits -----

  # Grams of one ingredient in the whole formula, including what is inside the accords
  def raw_weight_of(ingredient)
    formula_items.sum { |item| item.raw_weight_of(ingredient) }
  end

  def ingredients_over_limit
    # The limits are for finished perfumes, so an accord is only checked once it's in a perfume
    return [] if accord

    ingredients = formula_items.map(&:ingredients).flatten
    limited_ingredients = ingredients.select { |ingredient| ingredient.ifra_limit.present? }
    # Ingredients that share a limit are checked together, so we only need one of them
    limited_ingredients = limited_ingredients.uniq(&:limit_name)

    limited_ingredients.select do |ingredient|
      percentage_of_total(raw_weight_of(ingredient)) > ingredient.ifra_limit
    end
  end

  private

  # "V1" => "V2" and "V1.2" => "V1.3". Continues until it finds a name that isn't taken.
  def next_name
    new_name = name
    new_name = add_one(new_name) while parent.versions.exists?(name: new_name)
    return new_name
  end

  def add_one(text)
    if text.match?(/\d+\z/)
      text.sub(/\d+\z/) { |number| (number.to_i + 1).to_s }
    else
      "#{text} 2"
    end
  end
end
