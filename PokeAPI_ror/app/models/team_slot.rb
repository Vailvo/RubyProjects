# class TeamSlot represents a slot within a team, which can be occupied by a creature.
class TeamSlot < ApplicationRecord
  belongs_to :team
  belongs_to :creature, optional: true

  validates :slot, inclusion: { in: Team::SLOTS }, uniqueness: { scope: :team_id }
end
