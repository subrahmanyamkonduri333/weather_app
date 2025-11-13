require 'rails_helper'

RSpec.describe WeatherDetailsController, type: :controller do
  describe 'GET #index' do
    it 'renders the index template' do
      get :index
      expect(response).to render_template(:index)
    end
  end

  describe 'GET #search' do
    let(:service_result) { instance_double(WeatherDetailsService::Result) }

    context 'when service returns success' do
      before do
        allow(WeatherDetailsService).to receive(:call).and_return(service_result)
        allow(service_result).to receive(:success?).and_return(true)
        allow(service_result).to receive(:data).and_return({ current: 10 })
      end

      it 'assigns @response and renders index' do
        post :search, params: { location: '94103' }
        expect(assigns(:response)).to eq({ current: 10 })
        expect(response).to render_template(:index)
      end
    end

    context 'when service returns failure' do
      before do
        allow(WeatherDetailsService).to receive(:call).and_return(service_result)
        allow(service_result).to receive(:success?).and_return(false)
        allow(service_result).to receive(:error).and_return('Invalid location')
      end

      it 'assigns @error and renders index' do
        post :search, params: { location: 'invalid' }
        expect(assigns(:error)).to eq('Invalid location')
        expect(response).to render_template(:index)
      end
    end
  end
end
