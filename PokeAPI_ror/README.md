cat << 'EOF' > README.md
# PokeAPI Teams API (`PokeAPI_ror`)

A clean, API-only Ruby on Rails 7.2 + PostgreSQL backend built for creating, retrieving, updating, and clearing 6-slot Pokémon teams powered by the [PokéAPI](https://pokeapi.co/).

## Architecture & Abstraction

To keep the codebase flexible and future-proof (including the bonus requirement to support other providers like the Digimon API without rewriting team logic), external entities are stored in a provider-agnostic **`Creature`** model rather than being hard-coded to Pokémon:

- **`Team`**: Has up to 6 ordered `TeamSlot` records (`"one"` through `"six"`).
- **`TeamSlot`**: Joins a `Team` to an optional `Creature` (nullable so slots can be cleared cleanly with `DELETE`).
- **`Creature`**: Stores `provider`, `external_id`, and `name`, with a `external_url` helper method that dynamically resolves the external API show URL based on `provider` (`"pokeapi"` or `"digimon"`).
- **`PokeapiService`**: Uses `HTTParty` and reads `ENV.fetch("POKEMON_API_BASE_URL", "https://pokeapi.co/api/v2")` to fetch and deduplicate creatures via `find_or_create_by!`.

## API Endpoints

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `POST` | `/teams` | Creates a 6-slot team. Assigns 6 random Pokémon by default, or accepts a custom `pokemons` array of exactly 6 names/IDs. |
| `GET` | `/teams/:id` | Retrieves an existing team with all 6 slots and creature details (`id`, `provider`, `external_id`, `name`, `external_url`). |
| `PATCH` | `/teams/:id/slots/:slot` | Replaces the creature in a specific slot (`"one"`–`"six"`). Body: `{ "pokemon": "mewtwo" }` |
| `DELETE` | `/teams/:id/slots/:slot` | Clears the creature from a specific slot (`creature: null`). |

## Example Usage (`curl`)

```bash
# 1. Create a random 6-slot team
curl -i -X POST http://localhost:3000/teams

# 2. Fetch team #1
curl -i http://localhost:3000/teams/1

# 3. Replace slot "three" with Mewtwo
curl -i -X PATCH http://localhost:3000/teams/1/slots/three \
  -H "Content-Type: application/json" \
  -d '{"pokemon":"mewtwo"}'

# 4. Clear slot "three"
curl -i -X DELETE http://localhost:3000/teams/1/slots/three