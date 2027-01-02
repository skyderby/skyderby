module Oauth
  class RegistrationsController < ActionController::API
    DEFAULT_NAME = 'AI assistant'.freeze
    MAX_NAME_LENGTH = 80
    MAX_REDIRECT_URIS = 10

    rate_limit to: 60, within: 1.minute, only: :create

    def create
      return render_invalid_redirect_uri('redirect_uris is required') unless redirect_uris

      application = Doorkeeper::Application.new(name: client_name, redirect_uri: redirect_uris.join("\n"),
                                                scopes: 'mcp', confidential: false)
      return render_invalid_redirect_uri(application.errors.full_messages.to_sentence) unless application.save

      render json: registration(application), status: :created
    end

    private

    def redirect_uris
      uris = params[:redirect_uris]
      return unless uris.is_a?(Array) && uris.size.between?(1, MAX_REDIRECT_URIS)

      uris if uris.all? { |uri| uri.is_a?(String) && uri.match?(/\A\S+\z/) }
    end

    def client_name
      params[:client_name].to_s.squish.truncate(MAX_NAME_LENGTH).presence || DEFAULT_NAME
    end

    def registration(application)
      {
        client_id: application.uid,
        client_id_issued_at: application.created_at.to_i,
        client_name: application.name,
        redirect_uris:,
        grant_types: %w[authorization_code refresh_token],
        response_types: ['code'],
        token_endpoint_auth_method: 'none',
        scope: 'mcp'
      }
    end

    def render_invalid_redirect_uri(description)
      render json: { error: 'invalid_redirect_uri', error_description: description }, status: :bad_request
    end
  end
end
