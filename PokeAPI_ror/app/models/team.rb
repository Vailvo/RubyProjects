# team class handles the association between a team and 
# its slots, as well as the creatures that occupy those slots. 
# It defines a constant SLOTS that represents the maximum number 
# of slots available for a team. The model establishes a one-to-many 
# relationship with team_slots and a many-to-many relationship with 
# creatures through team_slots. Additionally, it includes a validation to 
# ensure that the number of team_slots does not exceed six.
class Team < ApplicationRecord
  SLOTS = %w[one two three four five six].freeze

  has_many :team_slots, -> { order(:id) }, dependent: :destroy
  has_many :creatures, through: :team_slots

  validates :team_slots, length: { maximum: 6 }
end
