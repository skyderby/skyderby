# frozen_string_literal: true

Doorkeeper.configure do
  orm :active_record

  resource_owner_authenticator do
    current_user || warden.authenticate!(scope: :user)
  end

  admin_authenticator do
    current_user&.admin? || redirect_to(new_user_session_path)
  end

  access_token_expires_in 1.day
  use_refresh_token

  default_scopes :read
  optional_scopes :write, :mcp

  enforce_configured_scopes

  use_polymorphic_resource_owner

  grant_flows %w[authorization_code]

  force_ssl_in_redirect_uri { |uri| !Rails.env.development? && %w[localhost 127.0.0.1 [::1]].exclude?(uri.host) }

  allow_blank_redirect_uri false

  force_pkce

  skip_authorization do |_resource_owner, client|
    client.application.scopes.blank? ||
      (!client.application.confidential? && %w[skyderby-apple skyderby-android].include?(client.application.uid))
  end

  handle_auth_errors :render
end

Doorkeeper::OAuth::AuthorizationCodeRequest.prepend(
  Module.new do
    def pkce_supported?
      true
    end
  end
)

Rails.application.config.to_prepare do
  [Doorkeeper::AuthorizationsController, Doorkeeper::AuthorizedApplicationsController].each do |controller|
    controller.include Internationalization
    controller.helper ApplicationHelper, AuthorizationsHelper
    controller.layout 'sessions'
  end
end
