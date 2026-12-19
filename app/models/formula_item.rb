# One row of a formula: an ingredient or an accord, how diluted it is, and how many grams were added.
class FormulaItem < ApplicationRecord
  belongs_to :version, touch: true
  belongs_to :ingredient, optional: true
  belongs_to :accord_version, class_name: "Version", optional: true

  validates :section, inclusion: { in: ["accords", "base", "middle", "top", "materials"] }
  validates :dilution, presence: true, unless: :accord_row?
  # An accord's dilution comes from its own formula, so it can't be typed in the row
  validates :dilution, absence: true, if: :accord_row?
  validates :dilution, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }, allow_nil: true
  validates :weight, numericality: { greater_than_or_equal_to: 0, less_than: 1_000_000 }, allow_nil: true
  validates :comment, length: { maximum: 250 }
  validate :accord_belongs_to_user

  before_validation :set_default_dilution, on: :create

  def accord_row?
    section == "accords"
  end

  def name
    if accord_version
      accord_version.full_name
    elsif ingredient
      ingredient.name
    end
  end

  # ----- What can be typed in the row -----

  # The ingredient field sends a name. If it's a new name, a new ingredient is created.
  def ingredient_name=(name)
    self.ingredient = nil
    return if name.blank?

    self.ingredient = Ingredient.find_or_build(name, version.user)
    # Only a solvent can have 0% of material, so a new ingredient doesn't keep the 0 of the old one
    self.dilution = 10 if dilution&.zero?
    self.dilution = ingredient.default_dilution if ingredient.default_dilution
  end

  # We only save the % of material, but the % of alcohol can be typed too
  def alcohol=(percentage)
    self.dilution = percentage.present? ? 100 - percentage.to_d : nil
  end

  def alcohol
    100 - current_dilution if current_dilution
  end

  # ----- The calculations -----

  # An accord row uses the dilution of the accord, worked out from the accord's own formula
  def current_dilution
    if accord_row?
      accord_version&.concentration
    else
      dilution
    end
  end

  def grams
    weight || 0
  end

  # Grams of undiluted material
  def raw_weight
    return 0 if current_dilution.nil?

    grams * current_dilution / 100
  end

  # ----- The IFRA limits -----

  # The ingredient of this row, or all the ingredients inside its accord
  def ingredients
    if accord_version
      accord_version.formula_items.map(&:ingredient).compact
    else
      [ingredient].compact
    end
  end

  # How many grams of an ingredient this row adds to the formula
  def raw_weight_of(searched_ingredient)
    if accord_version
      weight_in_accord = accord_version.raw_weight_of(searched_ingredient)
      raw_weight * accord_version.percentage_of_concentrate(weight_in_accord) / 100
    elsif ingredient && ingredient.limit_name == searched_ingredient.limit_name
      raw_weight
    else
      0
    end
  end

  def over_limit?
    version.ingredients_over_limit.any? { |ingredient| raw_weight_of(ingredient).positive? }
  end

  private

  def set_default_dilution
    self.dilution = 10 if dilution.nil? && !accord_row?
  end

  def accord_belongs_to_user
    errors.add(:accord_version, "must be one of yours") if accord_version && accord_version.user != version.user
  end
end
