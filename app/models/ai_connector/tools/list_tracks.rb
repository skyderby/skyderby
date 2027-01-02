class AiConnector::Tools::ListTracks < AiConnector::Tool
  PER_PAGE = 25
  SORTS = { 'newest' => 'recorded_at', 'distance' => 'distance', 'speed' => 'speed', 'time' => 'time' }.freeze

  tool_name 'list_tracks'
  title 'List tracks'
  description 'Tracks with their best results. Without pilot_id these are the tracks of the signed-in pilot, private ' \
              'ones included; with pilot_id, or with anyone set, the public tracks of other pilots.'
  input_schema(
    properties: {
      pilot_id: { type: 'integer' },
      anyone: { type: 'boolean', description: 'Search tracks of all pilots' },
      kind: { type: 'string', enum: Track.kinds.keys },
      year: { type: 'integer' },
      place_id: { type: 'integer' },
      suit_id: { type: 'integer' },
      sort: { type: 'string', enum: SORTS.keys, description: 'Default newest; the others put the best result first' },
      page: { type: 'integer', minimum: 1 }
    }
  )

  def perform(pilot_id: nil, anyone: false, sort: 'newest', page: 1, **filters)
    pilot_id ||= own_profile_id unless anyone
    tracks = TrackFilter.new(filters.merge(profile_id: pilot_id)).apply(Track.accessible(user:))
                        .sorted(SORTS.fetch(sort), :desc)
                        .includes(:time, :distance, :speed, :vertical_speed_result, :pilot, :place, suit: :manufacturer)
                        .page(page).per(PER_PAGE)

    { total: tracks.total_count, page:, pages: tracks.total_pages, tracks: tracks.map { |track| track_row(track) } }
  end

  private

  def own_profile_id = profile&.id || raise(Failure, 'This account has no pilot profile yet.')
end
