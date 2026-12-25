class Post < ApplicationRecord
  validates :user_id, presence: true
  validates :title, presence: true, length: { maximum: 100 }

  belongs_to :user
  has_many :comments, dependent: :destroy, inverse_of: :post

  accepts_nested_attributes_for :comments, reject_if: ->(attributes) { attributes["content"].blank? }

  has_attached_file :image, styles: { medium: "900x900>", thumbnail: "100x100>" }
  validates_attachment :image,
                       presence: true,
                       content_type: { content_type: /\Aimage\/.*\z/ }

  def self.ransackable_attributes(_auth_object = nil)
    %w[title]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[user comments]
  end
end
