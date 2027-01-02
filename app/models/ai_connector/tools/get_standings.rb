class AiConnector::Tools::GetStandings < AiConnector::Tool
  MAX_LIMIT = 100

  tool_name 'get_standings'
  title 'Online ranking standings'
  description 'Places in an online ranking, one best jump per pilot, for one year or for all time, and the place of ' \
              'the signed-in pilot. In a ranking with several disciplines the result is the sum of points.'
  input_schema(
    properties: {
      competition_id: { type: 'integer' },
      year: { type: 'integer', description: 'Leave out for all time' },
      from_rank: { type: 'integer', minimum: 1, description: 'Default 1' },
      limit: { type: 'integer', minimum: 1, maximum: MAX_LIMIT, description: 'Default 20' }
    },
    required: ['competition_id']
  )

  def perform(competition_id:, year: nil, from_rank: 1, limit: 20)
    competition = VirtualCompetition.find(competition_id)
    raise ActiveRecord::RecordNotFound unless competition.viewable?(user)

    standings = competition.standings(year:)
    rows = standings.where(rank: from_rank...(from_rank + limit.clamp(1, MAX_LIMIT))).order(:rank)
    {
      competition: { id: competition.id, name: competition.title, discipline: competition.discipline },
      year:, pilots: standings.count,
      me: (standings.where(profile_id: profile.id).map { |standing| row(standing) }.first if profile),
      standings: rows.includes(:profile, :track, suit: :manufacturer).map { |standing| row(standing) }
    }
  end

  private

  def row(standing)
    { rank: standing.rank, pilot_id: standing.profile_id, pilot: standing.profile.name,
      result: standing.result&.round(1), suit: standing.suit && suit_name(standing.suit),
      track_id: standing.track_id, date: standing.track.recorded_at.to_date.iso8601 }.compact
  end
end
