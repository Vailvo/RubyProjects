class DogApiService
  BASE_URL = "https://dog.ceo/api"

  def self.fetch_breed(breed_name)
    formatted_breed = breed_name.to_s.strip.downcase
    return nil if formatted_breed.empty?

    image_res = Faraday.get("#{BASE_URL}/breed/#{formatted_breed}/images/random")
    return nil unless image_res.success?

    image_data = JSON.parse(image_res.body)
    return nil unless image_data["status"] == "success"

    list_res = Faraday.get("#{BASE_URL}/breed/#{formatted_breed}/list")
    sub_breeds = if list_res.success?
                   JSON.parse(list_res.body)["message"] || []
                 else
                   []
                 end

    {
      breed: formatted_breed,
      image_url: image_data["message"],
      sub_breeds: sub_breeds.join(", ")
    }
  rescue Faraday::Error, JSON::ParserError
    nil
  end
end