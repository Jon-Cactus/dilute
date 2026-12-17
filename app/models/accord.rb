class Accord < ApplicationRecord
  SECTIONS = { "materials" => "Materials" }

  belongs_to :user
  has_many :versions, dependent: :destroy
  validates :name, presence: true, length: { maximum: 120 }

  after_create :create_first_version

  def latest_version
    versions.max_by(&:id)
  end

  # The perfumes that use any version of this accord
  def perfumes
    versions_using_it = versions.map(&:used_in).flatten
    versions_using_it.map(&:perfume).uniq
  end

  private

  def create_first_version
    version = Version.create(accord: self, name: "V1", formulated_on: Date.current)
    version.add_starting_rows
  end
end
