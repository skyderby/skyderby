class AiConnector::Tools::GetMe < AiConnector::Tool
  tool_name 'get_me'
  title 'My profile'
  description 'The signed-in pilot: profile id, name, country, number of tracks by kind and year, and logbook totals.'

  def perform
    raise Failure, 'This account has no pilot profile yet.' unless profile

    {
      profile_id: profile.id,
      name: profile.name,
      country: profile.country_name,
      tracks_by_kind: profile.tracks.group(:kind).count,
      tracks_by_year: profile.tracks.where.not(recorded_at: nil)
                             .group(Arel.sql('EXTRACT(YEAR FROM tracks.recorded_at)::integer')).count,
      logbook: Profiles::Logbook::KINDS.index_with { |kind| logbook_totals(kind) }
    }
  end

  private

  def logbook_totals(kind)
    logbook = Profiles::Logbook.new(profile, kind:)
    { jumps: logbook.total_jumps, this_year: logbook.jumps_this_year, freefall_seconds: logbook.freefall_seconds }
  end
end
