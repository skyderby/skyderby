module AiConnector::DebriefContext
  private

  def debrief_for(track_id, discipline_key, scored: true)
    track = find_track(track_id)
    raise AiConnector::Tool::Failure, 'Only wingsuit jumps can be analyzed.' unless Track::Debrief.available_for?(track)

    catalog = Track::Debrief::Catalog.new(track, viewer: user)
    discipline = catalog.find(discipline_key) || raise(AiConnector::Tool::Failure, unknown_discipline(catalog))

    inputs = scored ? Track::Debrief::Inputs.new(track, discipline).to_h : { 'discipline' => discipline.to_h }
    Track::Debrief.new(track:, discipline_key:, inputs:)
  end

  def unknown_discipline(catalog)
    "No such discipline_key for this jump. Available: #{catalog.disciplines.map(&:key).join(', ').presence || 'none'}."
  end
end
