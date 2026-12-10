class Product < ApplicationRecord
  IMAGE_NAME = /\A[a-zA-Z0-9_-]+\.(?:jpg|png)\z/

  belongs_to :category
  scope :available, -> { where(archived: false) }

  validates :name, :description, presence: true
  validates :name, length: { maximum: 120 }
  validates :price_cents, :quantity, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 10_000_000 }
  validates :image, format: { with: IMAGE_NAME }, allow_blank: true
end
