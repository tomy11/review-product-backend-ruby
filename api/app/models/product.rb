class Product < ApplicationRecord
  belongs_to :category

  has_many :reviews, dependent: :destroy

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :category_id, presence: true

  scope :active, -> { where(is_active: true) }

  def avg_rating
    reviews.average(:rating)&.round(1) || 0
  end

  def review_count
    reviews.count
  end
end