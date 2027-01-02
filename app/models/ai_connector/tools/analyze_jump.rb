class AiConnector::Tools::AnalyzeJump < AiConnector::Tool
  include AiConnector::DebriefContext

  tool_name 'analyze_jump'
  title 'Analyze a wingsuit jump'
  description 'The starting point for coaching a wingsuit jump: how it scores in a discipline against the season, ' \
              'phase metrics, standings, what was missing to the next places, other jumps of the pilot, and a guide ' \
              'to reading the numbers. Get discipline_key from analyses in get_track.'
  input_schema(
    properties: { track_id: { type: 'integer' }, discipline_key: { type: 'string' } },
    required: %w[track_id discipline_key]
  )

  def perform(track_id:, discipline_key:)
    prompt = Track::Debrief::Prompt.new(debrief_for(track_id, discipline_key))

    { guide: prompt.reading_guide, summary: prompt.agent_summary }
  end
end
