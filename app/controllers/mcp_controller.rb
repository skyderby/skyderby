class McpController < ActionController::API
  before_action :authenticate
  rate_limit to: 120, within: 1.minute, by: -> { Current.user.id }

  def show = handle

  def create = handle

  def destroy = handle

  private

  def handle
    transport = AiConnector::Server.transport_for(Current.user, base_url: request.base_url)
    status, headers, body = transport.call(request.env)
    response.headers.merge!(headers)
    self.status = status
    self.response_body = body
  end

  def authenticate
    token = Doorkeeper.authenticate(request, [:from_bearer_authorization])
    Current.user = User.find_by(id: token.resource_owner_id) if token&.acceptable?([:mcp])
    return if Current.user

    challenge = %(Bearer resource_metadata="#{oauth_protected_resource_url}", scope="mcp")
    challenge << ', error="invalid_token"' if request.authorization.present?
    response.headers['WWW-Authenticate'] = challenge
    render json: { error: 'invalid_token', error_description: 'Sign in to Skyderby' }, status: :unauthorized
  end
end
