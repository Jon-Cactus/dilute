class Folder < ApplicationRecord
  belongs_to :user
  has_many :perfumes, dependent: :nullify
  validates :name, presence: true, uniqueness: { scope: :user_id }, length: { maximum: 60 }
end
