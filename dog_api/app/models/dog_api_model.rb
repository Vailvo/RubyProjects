class Dog < ApplicationRecord
  before_validation :normalize_breed

  validates :breed, presence: true, uniqueness: { case_sensitive: false }
  validates :image_url, presence: true

  private

  def normalize_breed
    self.breed = breed.to_s.strip.downcase
  end
end