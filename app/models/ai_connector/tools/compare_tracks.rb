class AiConnector::Tools::CompareTracks < AiConnector::Tool
  tool_name 'compare_tracks'
  title 'Compare two tracks'
  description 'Metrics of any two jumps in the same altitude window, or of their flares: result, averages, glide, ' \
              'checkpoints, run-up, segments. Use it for two skydives, or for jumps outside the rankings. For the ' \
              'curves themselves use get_track_points.'
  input_schema(
    properties: {
      track_id: { type: 'integer' },
      other_track_id: { type: 'integer' },
      focus: { type: 'string', enum: Track::Debrief::Comparison::FOCUSES, description: 'Default distance' },
      from_altitude: { type: 'integer', description: 'Top of the window above ground. Default 2500.' },
      to_altitude: { type: 'integer', description: 'Bottom of the window above ground. Default 1500.' }
    },
    required: %w[track_id other_track_id]
  )

  def perform(track_id:, other_track_id:, focus: Track::Debrief::Comparison::DEFAULT_FOCUS,
              from_altitude: 2500, to_altitude: 1500)
    comparison = Track::Debrief::Comparison.new(find_track(track_id), find_track(other_track_id),
                                                from: from_altitude, to: to_altitude, focus:)
    raise Failure, 'Pass two different tracks and a window with its top above its bottom.' unless comparison.valid?
    raise Failure, "One of the jumps has no #{unmeasured(comparison)}." unless comparison.measured?

    jumps = [comparison.inputs['jump'], *comparison.evidence['tracks'].values]
    { focus:, jumps: jumps.map { |jump| jump.merge('metrics' => without_series(jump['metrics'])) } }
  end

  private

  def unmeasured(comparison)
    comparison.flare? ? 'flare' : "complete window from #{comparison.from} to #{comparison.to} m"
  end
end
