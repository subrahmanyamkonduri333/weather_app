class WeatherDetailsService
  Result = Struct.new(:success?, :data, :error, keyword_init: true)

  def self.call(query)
    new(query).call
  end

  def initialize(query)
    @query = query
  end

  def call
    latitude, longitude = fetch_coordinates
    return failure('Invalid location. Please use a valid US address or zipcode.') unless latitude && longitude

    cache_key = "#{latitude}:#{longitude}"
    cached_response = Rails.cache.read(cache_key)

    if cached_response.present?
      cached_response[:cached] = true
      return success(cached_response)
    end

    fetch_weather(latitude, longitude, cache_key)
  rescue StandardError => e
    failure('Please use some address / zipcode of US for the results.')
  end

  private

  def fetch_coordinates
    results = Geocoder.search(@query)
    results&.first&.coordinates&.map { |num| num.round(4) }
  end

  # Fetch current weather and forecast from WeatherGovApi.
  def fetch_weather(latitude, longitude, cache_key)
    client = WeatherGovApi::Client.new

    current_weather = client.current_weather(latitude: latitude, longitude: longitude)
    return failure('Unable to fetch current weather.') unless current_weather.status == 200

    forecast = client.forecast(latitude: latitude, longitude: longitude)
    return failure('Unable to fetch forecast data.') unless forecast.status == 200

    response_data = build_response(current_weather, forecast)
    Rails.cache.write(cache_key, response_data, expires_in: 30.minutes)

    success(response_data)
  end

  # Build a structured response from weather and forecast data
  def build_response(current_weather, forecast)
    current_temp = current_weather.data["properties"]["temperature"]["value"]
    forecast_periods = forecast.data["properties"]["periods"]

    return failure('Incomplete forecast data.') unless forecast_periods.present?

    if forecast_periods[0]["isDaytime"] == false
      today_min = to_celsius(forecast_periods[0]["temperature"])
      tomorrow_vals = [to_celsius(forecast_periods[1]["temperature"]), to_celsius(forecast_periods[2]["temperature"])]
      day_after_vals = [to_celsius(forecast_periods[3]["temperature"]), to_celsius(forecast_periods[4]["temperature"])]
    else
      today_min = to_celsius(forecast_periods[1]["temperature"])
      tomorrow_vals = [to_celsius(forecast_periods[2]["temperature"]), to_celsius(forecast_periods[3]["temperature"])]
      day_after_vals = [to_celsius(forecast_periods[4]["temperature"]), to_celsius(forecast_periods[5]["temperature"])]
    end

    format_response(current_temp, today_min, tomorrow_vals, day_after_vals)
  end

  # Convert Fahrenheit temperature to Celsius
  def to_celsius(temp)
    ((temp - 32) * 5.0 / 9.0).round(2)
  end

  # Format the weather response into a structured hash
  def format_response(current_temp, today_min, tomorrow_vals, day_after_vals)
    {
      cached: false,
      current: current_temp,
      forecast: [
        { day: "Today", min: today_min },
        { day: "Tomorrow", min: tomorrow_vals[1], max: tomorrow_vals[0] },
        { day: "Day after Tomorrow", min: day_after_vals[1], max: day_after_vals[0] }
      ]
    }
  end

  # Build a successful Result object
  def success(data)
    Result.new(success?: true, data: data)
  end

  # Build a failure Result object
  def failure(message)
    Result.new(success?: false, error: message)
  end
end
