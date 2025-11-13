class WeatherDetailsController < ApplicationController

  # GET /
  #
  # Index method to render the home page of the application on page load
  # Displays search results upon performing any search
  def index
  end

  # Get /weather_details/search
  #
  # Search method to get the location related details and get the respective weather details using respective service.
  #
  # params:
  #   location: Accepts a zipcode or Address entered by user
  #   type: string
  #
  # return: [JSON]
  #
  def search
    @location = params[:location]

    result = WeatherDetailsService.call(@location)

    if result.success?
      @response = result.data
    else
      @error = result.error
    end

    render :index
  end
end
