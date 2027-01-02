class AiConnector::Tools::ListCompetitions < AiConnector::Tool
  LIMIT = 100

  tool_name 'list_competitions'
  title 'List online rankings'
  description 'Online rankings with their discipline, place and suit category. Use the id with get_standings.'
  input_schema(
    properties: {
      query: { type: 'string', description: 'Part of the name' },
      place_id: { type: 'integer' },
      include_finished: { type: 'boolean', description: 'Default false' }
    }
  )

  def perform(query: nil, place_id: nil, include_finished: false)
    scope = VirtualCompetition.listable(user).includes(:group, :place, :disciplines)
    scope = scope.active unless include_finished
    scope = scope.where(place_id:) if place_id
    competitions = scope.sort_by(&:title)
    competitions.select! { |competition| competition.title.downcase.include?(query.downcase) } if query

    { total: competitions.size, competitions: competitions.first(LIMIT).map { |competition| row(competition) } }
  end

  private

  def row(competition)
    {
      id: competition.id, name: competition.title, disciplines: disciplines(competition),
      jumps_kind: competition.jumps_kind, suits_kind: competition.suits_kind, place: competition.place_name,
      from: competition.period_from&.to_date&.iso8601, to: competition.period_to&.to_date&.iso8601
    }.compact
  end

  def disciplines(competition)
    scorables = competition.multi_discipline? ? competition.disciplines : [competition]
    scorables.map { |item| [item.discipline, item.discipline_parameter.presence].compact.join(' ') }
  end
end
