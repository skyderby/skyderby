module Oauth
  class AuthorizationServersController < ActionController::API
    def show
      render json: {
        issuer: request.base_url,
        authorization_endpoint: oauth_authorization_url,
        token_endpoint: oauth_token_url,
        registration_endpoint: oauth_registration_url,
        revocation_endpoint: oauth_revoke_url,
        scopes_supported: ['mcp'],
        response_types_supported: ['code'],
        response_modes_supported: ['query'],
        grant_types_supported: %w[authorization_code refresh_token],
        token_endpoint_auth_methods_supported: ['none'],
        code_challenge_methods_supported: ['S256'],
        service_documentation: ai_connector_url
      }
    end
  end
end
