class AiConnector::Tools::GetTrack < AiConnector::Tool
  tool_name 'get_track'
  title 'Track details'
  description 'One track: pilot, place, suit, exit and deployment, best results, results in online rankings and the ' \
              'analyses that analyze_jump can do for it.'
  input_schema(properties: { track_id: { type: 'integer' } }, required: ['track_id'])

  def perform(track_id:)
    track = find_track(track_id)

    track_row(track).merge(
      visibility: track.visibility,
      comment: track.comment.presence,
      exit_altitude: track.exit_altitude,
      deployment_altitude: track.deployment_altitude,
      freefall_seconds: freefall_seconds(track),
      online_rankings: online_rankings(track),
      analyses: analyses(track)
    ).compact
  end

  private

  def freefall_seconds(track)
    (track.deployed_at - track.exited_at).round if track.exited_at && track.deployed_at
  end

  def online_rankings(track)
    Tracks::Results.new(track).online_results.select { |result| result.competition.viewable?(user) }.map do |result|
      {
        competition_id: result.competition.id, name: result.competition.title,
        discipline: result.competition.discipline, result: result.result&.round(1), valid: result.valid?,
        place_among_own_jumps: result.own_rank, pilot_best_is_in_top_percent: result.top_percent
      }.compact
    end
  end

  def analyses(track)
    return [] unless Track::Debrief.available_for?(track)

    Track::Debrief::Catalog.new(track, viewer: user).disciplines.map do |discipline|
      { discipline_key: discipline.key, name: discipline.parts.map(&:name).join(' + ') }
    end
  end
end
