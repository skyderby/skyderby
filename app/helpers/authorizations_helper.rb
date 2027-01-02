module AuthorizationsHelper
  def authorization_destination(redirect_uri)
    uri = URI.parse(redirect_uri)
    uri.host.presence || "#{uri.scheme}://"
  end
end
