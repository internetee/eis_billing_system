require 'rails_helper'

RSpec.describe 'HTTP error responses', type: :request do
  let(:missing_path) { '/missing-page-for-routing-spec' }

  before do
    # Exercise exception rendering for this example only.
    settings = Rails.application.env_config.merge(
      'action_dispatch.show_exceptions' => :all,
      'action_dispatch.show_detailed_exceptions' => false
    )
    allow(Rails.application).to receive(:env_config).and_return(settings)
  end

  it 'returns an HTML 404 for a missing page' do
    get missing_path, headers: { 'ACCEPT' => 'text/html' }

    expect(response).to have_http_status(:not_found)
    expect(response.media_type).to eq('text/html')
    expect(response.body).not_to be_empty
  end

  it 'returns a JSON 404 without exception details' do
    get missing_path, headers: { 'ACCEPT' => 'application/json' }

    expect(response).to have_http_status(:not_found)
    expect(response.media_type).to eq('application/json')
    expect(JSON.parse(response.body)).to eq('status' => 404, 'error' => 'Not Found')
  end

  it 'returns 404 with no body for HEAD' do
    head missing_path, headers: { 'ACCEPT' => 'text/html' }

    expect(response).to have_http_status(:not_found)
    expect(response.body).to be_empty
  end

  it 'still requires a login for the dashboard' do
    get root_path, headers: { 'ACCEPT' => 'text/html' }

    expect(response).to have_http_status(:unauthorized)
  end

  it 'keeps unexpected exceptions at 500' do
    expect(DashboardController).to receive(:dispatch).and_raise(StandardError, 'simulated failure')

    get root_path, headers: { 'ACCEPT' => 'text/html' }

    expect(response).to have_http_status(:internal_server_error)
    expect(response.body).not_to include('simulated failure')
  end
end
