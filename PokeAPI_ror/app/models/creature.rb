# class Creature represents a creature in the game, which can be part of a team.
class Creature < ApplicationRecord
  has_many :team_slots, dependent: :nullify
  has_many :teams, through: :team_slots

  validates :provider, :external_id, :name, presence: true
  validates :external_id, uniqueness: { scope: :provider }

  def external_url
    case provider
    when "pokeapi"
      "#{ENV.fetch('POKEMON_API_BASE_URL', 'https://pokeapi.co/api/v2')}/pokemon/#{external_id}"
    when "digimon"
      "#{ENV.fetch('DIGIMON_API_BASE_URL', 'https://digi-api.com/api/v1')}/digimon/#{external_id}"
    end
  end
end
