# Ingredients without a user are the shared catalogue, created by the seeds.
# Ingredients with a user were added by that user, and only they can see them.
class Ingredient < ApplicationRecord
  # The edition of the IFRA rules that the limits in the catalogue come from
  IFRA_AMENDMENT = "51st Amendment"

  belongs_to :user, optional: true
  has_many :formula_items, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { scope: :user_id, case_sensitive: false }, length: { maximum: 120 }
  validates :ifra_note, length: { maximum: 250 }
  validates :ifra_limit, :default_dilution, allow_nil: true,
                                            numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }

  def self.catalogue
    where(user: nil)
  end

  # Looks in the user's own ingredients first, then in the catalogue. Builds a new one if it isn't in either.
  def self.find_or_build(name, user)
    name = name.strip
    own_ingredient = user.ingredients.find_by("LOWER(name) = ?", name.downcase)
    catalogue_ingredient = catalogue.find_by("LOWER(name) = ?", name.downcase)

    own_ingredient || catalogue_ingredient || Ingredient.new(name: name, user: user)
  end

  # Some ingredients share one limit. For example, all the rose ketones are counted together.
  def limit_name
    ifra_group.present? ? ifra_group : name
  end
end
