require 'test_helper'

class AiConnectorFlowTest < ActionDispatch::IntegrationTest
  REDIRECT_URI = 'https://claude.ai/api/mcp/auth_callback'.freeze

  setup do
    @verifier = SecureRandom.urlsafe_base64(48)
    @challenge = Base64.urlsafe_encode64(Digest::SHA256.digest(@verifier), padding: false)
  end

  test 'an assistant discovers the server, registers, signs the pilot in and calls a tool' do
    post mcp_path, params: rpc('ping'), headers: json_headers
    assert_response :unauthorized
    metadata_url = response.headers['WWW-Authenticate'][/resource_metadata="([^"]+)"/, 1]

    assert_equal 'http://www.example.com/.well-known/oauth-protected-resource/mcp', metadata_url
    get metadata_url
    resource = response.parsed_body
    assert_equal mcp_url, resource['resource']

    get "#{resource['authorization_servers'].first}/.well-known/oauth-authorization-server"
    server = response.parsed_body
    assert_equal resource['authorization_servers'].first, server['issuer']
    assert_equal ['S256'], server['code_challenge_methods_supported']

    client_id = register(server['registration_endpoint'])
    sign_in users(:regular_user)
    get server['authorization_endpoint'], params: authorization_params(client_id)
    assert_response :success
    assert_select 'strong', 'Claude'
    assert_select '.notice', /claude\.ai/

    post server['authorization_endpoint'], params: authorization_params(client_id)
    code = Rack::Utils.parse_query(URI(response.location).query)['code']
    sign_out :user

    post server['token_endpoint'], params: { grant_type: 'authorization_code', code:, client_id:,
                                             redirect_uri: REDIRECT_URI, code_verifier: @verifier, resource: mcp_url }
    assert_response :success
    token = response.parsed_body
    assert_equal 'mcp', token['scope']

    post server['token_endpoint'], params: { grant_type: 'refresh_token', client_id:,
                                             refresh_token: token['refresh_token'] }
    assert_response :success
    access_token = response.parsed_body['access_token']

    post mcp_path, params: rpc('tools/call', name: 'get_me', arguments: {}), headers: json_headers(access_token)
    assert_response :success
    profile = JSON.parse(response.parsed_body.dig('result', 'content', 0, 'text'))
    assert_equal profiles(:regular_user).id, profile['profile_id']

    get api_v1_current_path, headers: { 'Authorization' => "Bearer #{access_token}" }
    assert_response :unauthorized
  end

  test 'a guest is sent to sign in before the consent screen' do
    client_id = register(oauth_registration_path)

    get oauth_authorization_path, params: authorization_params(client_id)

    assert_redirected_to new_user_session_path
  end

  test 'declining sends the pilot back without a code' do
    client_id = register(oauth_registration_path)
    sign_in users(:regular_user)

    delete oauth_authorization_path, params: authorization_params(client_id)

    assert_equal 'access_denied', Rack::Utils.parse_query(URI(response.location).query)['error']
  end

  test 'a registered assistant cannot ask for write access' do
    client_id = register(oauth_registration_path)
    sign_in users(:regular_user)

    get oauth_authorization_path, params: authorization_params(client_id).merge(scope: 'write')

    assert_no_match(/code=/, response.location.to_s)
    assert_select 'input[name=scope]', false
  end

  test 'registration rejects missing and insecure redirect addresses' do
    [nil, [], ['http://example.com/callback'], ["https://a.example/cb\nhttps://b.example/cb"]].each do |redirect_uris|
      assert_no_difference -> { Doorkeeper::Application.count } do
        post oauth_registration_path, params: { client_name: 'App', redirect_uris: }, as: :json
      end
      assert_response :bad_request
      assert_equal 'invalid_redirect_uri', response.parsed_body['error']
    end
  end

  test 'registration allows loopback addresses of desktop apps' do
    %w[http://localhost:3118/callback http://127.0.0.1:1455/callback].each do |uri|
      post oauth_registration_path, params: { client_name: 'Desktop', redirect_uris: [uri] }, as: :json

      assert_response :created
    end
  end

  test 'tokens of other apps do not open the connector' do
    post mcp_path, params: rpc('ping'), headers: json_headers(oauth_access_tokens(:regular_user_write).token)

    assert_response :unauthorized
    assert_match(/invalid_token/, response.headers['WWW-Authenticate'])
  end

  test 'a pilot can disconnect an app' do
    application = Doorkeeper::Application.find_by(uid: register(oauth_registration_path))
    token = Doorkeeper::AccessToken.create!(application:, resource_owner: users(:regular_user), scopes: 'mcp')
    sign_in users(:regular_user)

    get oauth_authorized_applications_path
    assert_select 'strong', 'Claude'

    delete oauth_authorized_application_path(application)

    assert_predicate token.reload, :revoked?
  end

  private

  def register(endpoint)
    post endpoint, params: { client_name: 'Claude', redirect_uris: [REDIRECT_URI] }, as: :json
    assert_response :created
    response.parsed_body['client_id']
  end

  def authorization_params(client_id)
    { client_id:, redirect_uri: REDIRECT_URI, response_type: 'code', scope: 'mcp', state: 'state',
      code_challenge: @challenge, code_challenge_method: 'S256', resource: mcp_url }
  end

  def rpc(method, **params) = { jsonrpc: '2.0', id: 1, method:, params: }.to_json

  def json_headers(token = nil)
    { 'Content-Type' => 'application/json', 'Accept' => 'application/json, text/event-stream',
      'Authorization' => token && "Bearer #{token}" }.compact
  end
end
