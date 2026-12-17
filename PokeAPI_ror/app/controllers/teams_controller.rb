# class TeamsController handles the creation, retrieval, updating, and deletion 
# of teams and their slots. It provides endpoints for creating a new team with 
# specified or random creatures, retrieving a team's details, updating a specific 
# slot with a new creature, and removing a creature from a slot. The controller 
# ensures that teams have exactly six creatures and handles errors gracefully, 
# returning appropriate HTTP status codes and error messages.
class TeamsController < ApplicationController
  before_action :set_team, only: [:show, :update_slot, :destroy_slot]

  # POST /teams
  def create
    identifiers = params[:pokemons]

    creatures = if identifiers.present?
                  if identifiers.size != 6
                    return render json: { error: "A team must have exactly 6 Pokemon" }, status: :unprocessable_entity
                  end
                  identifiers.map { |id| PokeapiService.find_or_create_creature(id) }
                else
                  PokeapiService.random_team(6)
                end

    team = Team.create!(name: params[:name] || "Team #{Team.count + 1}")

    Team::SLOTS.each_with_index do |slot_name, idx|
      team.team_slots.create!(slot: slot_name, creature: creatures[idx])
    end

    render json: format_team(team), status: :created
  rescue StandardError => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  # GET /teams/:id
  def show
    render json: format_team(@team)
  end

  # PATCH /teams/:id/slots/:slot
  def update_slot
    slot = find_slot!
    identifier = params[:pokemon]
    return render json: { error: "Missing 'pokemon' parameter" }, status: :unprocessable_entity if identifier.blank?

    creature = PokeapiService.find_or_create_creature(identifier)
    slot.update!(creature: creature)

    render json: format_team(@team)
  rescue ActiveRecord::RecordNotFound => e
    render json: { error: e.message }, status: :not_found
  rescue StandardError => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  # DELETE /teams/:id/slots/:slot
  def destroy_slot
    slot = find_slot!
    slot.update!(creature: nil)

    render json: format_team(@team)
  rescue ActiveRecord::RecordNotFound => e
    render json: { error: e.message }, status: :not_found
  end

  private

  def set_team
    @team = Team.includes(team_slots: :creature).find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Team not found" }, status: :not_found
  end

  def find_slot!
    @team.team_slots.find_by!(slot: params[:slot])
  end

  def format_team(team)
    {
      id: team.id,
      name: team.name,
      slots: team.team_slots.map do |ts|
        {
          slot: ts.slot,
          creature: ts.creature ? {
            id: ts.creature.id,
            provider: ts.creature.provider,
            external_id: ts.creature.external_id,
            name: ts.creature.name,
            external_url: ts.creature.external_url
          } : nil
        }
      end
    }
  end
end
