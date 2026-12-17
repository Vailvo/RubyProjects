class PokeapiService
  include HTTParty
  base_uri ENV.fetch("POKEMON_API_BASE_URL", "https://pokeapi.co/api/v2")

  PROVIDER = "pokeapi".freeze

  def self.find_or_create_creature(identifier)
    normalized = identifier.to_s.strip.downcase
    response = get("/pokemon/#{normalized}")

    raise StandardError, "Pokemon '#{identifier}' not found" unless response.success?

    data = response.parsed_response
    external_id = data["id"].to_s

    Creature.find_or_create_by!(provider: PROVIDER, external_id: external_id) do |c|
      c.name = data["name"]
    end
  end

  def self.random_team(count = 6)
    (1..1025).to_a.sample(count).map { |id| find_or_create_creature(id) }
  end
end
