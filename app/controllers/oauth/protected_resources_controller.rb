module Oauth
  class ProtectedResourcesController < ActionController::API
    def show
      render json: {
        resource: mcp_url,
        resource_name: 'Skyderby',
        authorization_servers: [request.base_url],
        scopes_supported: ['mcp'],
        bearer_methods_supported: ['header'],
        resource_documentation: ai_connector_url
      }
    end
  end
end
