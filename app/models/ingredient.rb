class Ingredient < ApplicationRecord
    belongs_to :accord, :formula
end
