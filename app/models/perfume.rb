class Perfume < ApplicationRecord
  # The sections of a perfume's formula, in the order they appear on the page
  SECTIONS = {
    "accords" => "Accords",
    "base" => "Base notes",
    "middle" => "Mid notes",
    "top" => "Top notes"
  }

  belongs_to :user
  belongs_to :folder, optional: true
  has_many :versions, dependent: :destroy
  validates :name, presence: true, length: { maximum: 120 }
  validate :folder_belongs_to_user

  after_create :create_first_version

  def latest_version
    versions.max_by(&:id)
  end

  private

  def create_first_version
    version = Version.create(perfume: self, name: "V1", formulated_on: Date.current)
    version.add_starting_rows
  end

  def folder_belongs_to_user
    errors.add(:folder, "must be one of yours") if folder && folder.user != user
  end
end
