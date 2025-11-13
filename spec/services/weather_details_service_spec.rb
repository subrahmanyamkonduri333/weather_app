require 'rails_helper'

RSpec.describe WeatherDetailsService, type: :service do
  let(:query) { '94103' }
  let(:latitude) { 37.7749 }
  let(:longitude) { -122.4194 }
  let(:cache_key) { "#{latitude}:#{longitude}" }

  let(:geocoder_result) { double('Geocoder::Result', coordinates: [latitude, longitude]) }
  let(:client) { instance_double(WeatherGovApi::Client) }

  before do
    allow(Geocoder).to receive(:search).and_return([geocoder_result])
    allow(WeatherGovApi::Client).to receive(:new).and_return(client)
    Rails.cache.clear
  end

  describe '.call' do
    it 'delegates to a new instance' do
      expect_any_instance_of(described_class).to receive(:call)
      described_class.call(query)
    end
  end

  describe '#call' do
    context 'when coordinates are invalid' do
      before { allow(Geocoder).to receive(:search).and_return([]) }

      it 'returns failure result' do
        result = described_class.call('invalid')
        expect(result.success?).to be_falsey
        expect(result.error).to include('Invalid location')
      end
    end

    context 'when weather API calls succeed' do
      let(:current_weather) do
        double('Response', status: 200, data: { "properties" => { "temperature" => { "value" => 20 } } })
      end

      let(:forecast_periods) do
        6.times.map do |i|
          { "isDaytime" => i.even?, "temperature" => 68 + i }
        end
      end

      let(:forecast) do
        double('Response', status: 200, data: { "properties" => { "periods" => forecast_periods } })
      end

      before do
        allow(client).to receive(:current_weather).and_return(current_weather)
        allow(client).to receive(:forecast).and_return(forecast)
      end

      it 'returns success result with formatted data' do
        result = described_class.call(query)
        expect(result.success?).to be_truthy
        expect(result.data).to have_key(:current)
        expect(result.data[:forecast].size).to eq(3)
      end
    end

    context 'when weather API fails' do
      before do
        allow(client).to receive(:current_weather).and_return(double(status: 500))
      end

      it 'returns failure result' do
        result = described_class.call(query)
        expect(result.success?).to be_falsey
        expect(result.error).to eq('Unable to fetch current weather.')
      end
    end
  end
end
