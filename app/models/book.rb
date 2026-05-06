class Book < ApplicationRecord
  has_one_attached :cover_image

  validates :title,    presence: true
  validates :author,   presence: true
  validates :isbn,     presence: true, uniqueness: true
  validates :language, presence: true

  scope :by_language, ->(lang) { where(language: lang) }
  scope :recent,      -> { order(created_at: :desc) }
end