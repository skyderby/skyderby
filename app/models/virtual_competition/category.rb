class VirtualCompetition::Category < ApplicationRecord
  belongs_to :virtual_competition
  has_many :participants, inverse_of: :category, dependent: :nullify

  scope :ordered, -> { order(:position, :id) }

  validates :name, presence: true, uniqueness: { scope: :virtual_competition_id }

  before_create :set_position

  private

  def set_position
    self.position = (virtual_competition.categories.maximum(:position) || -1) + 1
  end
end
