class AiConnector::Tools::Investigation < AiConnector::Tool
  include AiConnector::DebriefContext

  NAMES = %w[field_jump part_leaders jump_metrics series compare course what_if].freeze
  CONTEXT = {
    jump_id: { type: 'integer', description: 'Track id of the jump passed to analyze_jump' },
    discipline_key: { type: 'string', description: 'The discipline_key passed to analyze_jump' }
  }.freeze

  def self.all
    Track::Debrief::Toolbox::DEFINITIONS.select { |definition| NAMES.include?(definition[:name]) }.map do |definition|
      schema = definition[:input_schema]
      Class.new(self) do
        tool_name definition[:name]
        title definition[:name].humanize
        description "Use after analyze_jump, with the same jump and discipline. #{definition[:description]}"
        input_schema(properties: CONTEXT.merge(schema[:properties]),
                     required: [*CONTEXT.keys.map(&:to_s), *schema[:required]])
      end
    end
  end

  def perform(jump_id:, discipline_key:, **arguments)
    arguments.values_at(:track_id, :other_track_id).compact.each { |id| find_track(id) }
    name = self.class.tool_name
    Track::Debrief::Toolbox.new(debrief_for(jump_id, discipline_key, scored: name == 'what_if')).call(name, arguments)
  end
end
