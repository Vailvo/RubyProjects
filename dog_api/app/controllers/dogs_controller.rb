class DogsController < ApplicationController
  skip_before_action :verify_authenticity_token, if: -> { request.format.json? }
  before_action :set_dog, only: [:show, :update, :destroy]

  def index
    @dogs = Dog.order(created_at: :desc)
    respond_to do |format|
      format.html
      format.json { render json: @dogs }
    end
  end

  def show
    respond_to do |format|
      format.html
      format.json { render json: @dog }
    end
  end

  def create
    dog_data = DogApiService.fetch_breed(dog_breed_param)

    unless dog_data
      respond_to do |format|
        format.html { redirect_to dogs_path, alert: "Breed not found on Dog CEO API." }
        format.json { render json: { error: "Breed not found" }, status: :unprocessable_entity }
      end
      return
    end

    @dog = Dog.new(dog_data)

    if @dog.save
      respond_to do |format|
        format.html { redirect_to dogs_path, notice: "#{@dog.breed.capitalize} saved!" }
        format.json { render json: @dog, status: :created }
      end
    else
      respond_to do |format|
        format.html { redirect_to dogs_path, alert: @dog.errors.full_messages.to_sentence }
        format.json { render json: { errors: @dog.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def update
    refreshed_data = DogApiService.fetch_breed(@dog.breed)

    if refreshed_data && @dog.update(image_url: refreshed_data[:image_url], sub_breeds: refreshed_data[:sub_breeds])
      respond_to do |format|
        format.html { redirect_to @dog, notice: "#{@dog.breed.capitalize} photo refreshed!" }
        format.json { render json: @dog }
      end
    else
      respond_to do |format|
        format.html { redirect_to @dog, alert: "Could not refresh breed data." }
        format.json { render json: { error: "Could not refresh breed data" }, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @dog.destroy
    respond_to do |format|
      format.html { redirect_to dogs_path, notice: "Removed #{@dog.breed}." }
      format.json { head :no_content }
    end
  end

  private

  def set_dog
    @dog = Dog.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    respond_to do |format|
      format.html { redirect_to dogs_path, alert: "Dog not found." }
      format.json { render json: { error: "Dog not found" }, status: :not_found }
    end
  end

  def dog_breed_param
    params[:breed] || params.dig(:dog, :breed)
  end
end