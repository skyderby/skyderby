class AiConnector::Tools::Find < AiConnector::Tool
  LIMIT = 15

  tool_name 'find'
  title 'Find a pilot, place or suit'
  description 'Finds pilots, places (dropzones and BASE exits) or suits by part of their name and returns their ids ' \
              'for the filters of the other tools.'
  input_schema(
    properties: {
      type: { type: 'string', enum: %w[pilot place suit] },
      query: { type: 'string', minLength: 2, description: 'Part of the name' }
    },
    required: %w[type query]
  )

  def perform(type:, query:)
    { type:, matches: public_send(:"#{type}s", query) }
  end

  def pilots(query)
    Profile.where(id: Profile.search(query).select(:id)).includes(:country).order(:name).limit(LIMIT)
           .map { |pilot| { id: pilot.id, name: pilot.name, country: pilot.country_name } }
  end

  def places(query)
    Place.search(query).includes(:country).order(:name).limit(LIMIT)
         .map { |place| { id: place.id, name: place.name, kind: place.kind, country: place.country_name } }
  end

  def suits(query)
    Suit.search(query).includes(:manufacturer).order(:name).limit(LIMIT)
        .map { |suit| { id: suit.id, name: suit_name(suit), kind: suit.kind } }
  end
end
