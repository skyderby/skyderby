class AiConnector::Tools::GetTrackPoints < AiConnector::Tool
  MAX_ROWS = 300
  LEAD_SECONDS = 10
  COLUMNS = %w[seconds_from_exit altitude horizontal_speed vertical_speed glide latitude longitude].freeze

  tool_name 'get_track_points'
  title 'Track points'
  description 'GPS points of a jump from exit to deployment as rows: seconds from exit, altitude, horizontal speed, ' \
              'vertical speed (positive down), glide ratio, latitude, longitude. Start with the default step to see ' \
              "the whole jump, then ask for a short range with a small step. At most #{MAX_ROWS} rows.".freeze
  input_schema(
    properties: {
      track_id: { type: 'integer' },
      from: { type: 'number', description: "Seconds from exit, from -#{LEAD_SECONDS}. Default 0." },
      to: { type: 'number', description: 'Seconds from exit. Default is deployment.' },
      step: { type: 'number', minimum: 0.1, description: 'Seconds between rows. Default 1.' }
    },
    required: ['track_id']
  )

  def perform(track_id:, from: 0, to: nil, step: 1)
    track = find_track(track_id)
    points = track.freefall_points.extended(before: LEAD_SECONDS).to_a
    raise Failure, 'This track has no points.' if points.empty?

    origin = (track.exited_at || points.first.gps_time).to_f
    rows = thin(points, origin, from..to, step)

    { track_id: track.id, columns: COLUMNS, rows: rows.first(MAX_ROWS), truncated: rows.size > MAX_ROWS }
  end

  private

  def thin(points, origin, range, step)
    last = nil
    points.filter_map do |point|
      seconds = point.gps_time.to_f - origin
      next unless range.cover?(seconds)
      next if last && seconds - last < step - 0.01

      last = seconds
      row(point, seconds)
    end
  end

  def row(point, seconds)
    [seconds.round(1), point.altitude&.round(1), Track::Points.to_kmh(point.h_speed).round(1),
     Track::Points.to_kmh(point.v_speed).round(1), glide(point), point.latitude.to_f.round(6),
     point.longitude.to_f.round(6)]
  end

  def glide(point) = point.v_speed > 1 ? (point.h_speed / point.v_speed).round(2) : nil
end
