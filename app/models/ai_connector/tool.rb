class AiConnector::Tool < MCP::Tool
  class Failure < StandardError; end

  class << self
    def inherited(subclass)
      super
      subclass.annotations(read_only_hint: true, destructive_hint: false, idempotent_hint: true, open_world_hint: false)
    end

    def call(server_context:, **arguments)
      respond(new(server_context[:user], base_url: server_context[:base_url]).perform(**arguments))
    rescue Failure => e
      respond({ error: e.message }, error: true)
    rescue ActiveRecord::RecordNotFound
      respond({ error: 'Not found, or not visible to this pilot.' }, error: true)
    end

    private

    def respond(data, error: false)
      MCP::Tool::Response.new([{ type: 'text', text: JSON.generate(data) }], error:)
    end
  end

  attr_reader :user, :base_url

  def initialize(user, base_url:)
    super()
    @user = user
    @base_url = base_url
  end

  private

  def profile = user.profile

  def find_track(id)
    track = Track.includes(:pilot, :place, suit: :manufacturer).find(id)
    raise ActiveRecord::RecordNotFound unless track.viewable?(user) || track.recorded_by?(user)

    track
  end

  def track_row(track)
    {
      id: track.id, url: track_url(track), kind: track.kind, date: track.recorded_at.to_date.iso8601,
      pilot: track.pilot&.slice(:id, :name), place: track.place&.slice(:id, :name), suit: suit_row(track.suit),
      results: best_results(track)
    }.compact
  end

  def track_url(track) = "#{base_url}#{Rails.application.routes.url_helpers.track_path(track)}"

  def suit_row(suit) = suit && { id: suit.id, name: suit_name(suit), kind: suit.kind }

  def best_results(track)
    { time: track.time, distance: track.distance, speed: track.speed, vertical_speed: track.vertical_speed_result }
      .transform_values { |result| result&.result&.round(1) }.compact
  end

  def suit_name(suit) = [suit.manufacturer_name, suit.name].compact.join(' ')

  def without_series(metrics) = metrics.transform_values { |phase| phase&.except('series') }
end
