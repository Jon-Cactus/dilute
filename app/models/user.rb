class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Perfumes are first because they need to be destroyed before the accords and ingredients they use
  has_many :perfumes, dependent: :destroy
  has_many :folders, dependent: :destroy
  has_many :accords, dependent: :destroy
  has_many :accord_versions, through: :accords, source: :versions
  has_many :ingredients, dependent: :destroy

  validates :username, presence: true, uniqueness: { case_sensitive: false }, length: { maximum: 40 }

  # All the versions of the user's perfumes and accords
  def versions
    Version.where(perfume: perfumes).or(Version.where(accord: accords))
  end
end
