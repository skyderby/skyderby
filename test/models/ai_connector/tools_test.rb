require 'test_helper'

class AiConnector::ToolsTest < ActiveSupport::TestCase
  DISCIPLINE = 'distance_in_altitude-200+flare-0'.freeze

  setup do
    @competition = virtual_competitions(:feather_challenge)
    @competition.update_columns(visibility: VirtualCompetition.visibilities[:public_competition])
    @user = users(:regular_user)
    Current.user = @user
    @track = create_jump(profiles(:regular_user), distance: 250, flare: 23.6)
    @track.update!(owner: @user, ff_end: 49)
    @rival = create_jump(profiles(:john), distance: 300, flare: 30)
  end

  test 'list_tracks returns own tracks with private ones by default' do
    @track.update_columns(visibility: Track.visibilities[:private_track])

    ids = call('list_tracks')['tracks'].pluck('id')

    assert_includes ids, @track.id
    assert_not_includes ids, @rival.id
  end

  test 'private tracks of other pilots stay hidden from every tool' do
    @rival.update_columns(visibility: Track.visibilities[:private_track])

    assert_not_includes call('list_tracks', pilot_id: profiles(:john).id)['tracks'].pluck('id'), @rival.id
    assert_not_includes call('list_tracks', anyone: true)['tracks'].pluck('id'), @rival.id

    context = { jump_id: @track.id, discipline_key: DISCIPLINE }
    [['get_track', { track_id: @rival.id }],
     ['get_track_points', { track_id: @rival.id }],
     ['compare_tracks', { track_id: @track.id, other_track_id: @rival.id }],
     ['analyze_jump', { track_id: @rival.id, discipline_key: DISCIPLINE }],
     ['series', { **context, track_id: @rival.id, phase: 'window' }],
     ['compare', { **context, track_id: @track.id, other_track_id: @rival.id, phase: 'window' }]].each do |name, input|
      assert_match(/Not found/, call(name, error: true, **input)['error'], name)
    end
  end

  test 'get_track lists analyses and altitudes' do
    track = call('get_track', track_id: @track.id)

    assert_equal "https://skyderby.test/tracks/#{@track.id}", track['url']
    assert_includes track['analyses'].pluck('discipline_key'), DISCIPLINE
    assert_kind_of Integer, track['exit_altitude']
  end

  test 'get_track_points respects range and step' do
    data = call('get_track_points', track_id: @track.id, from: 2, to: 10, step: 2)

    assert_equal 5, data['rows'].size
    assert_in_delta 2, data['rows'].first.first, 0.3
    assert_equal data['columns'].size, data['rows'].first.size
  end

  test 'analyze_jump gives the guide and the place in the season' do
    data = call('analyze_jump', track_id: @track.id, discipline_key: DISCIPLINE)

    assert_match(/never give altitudes/, data['guide'])
    assert_equal 2, data.dig('summary', 'pilot', 'rank')
    assert_nil data.dig('summary', 'jump', 'metrics', 'window', 'series')
    assert_not Track::Debrief.exists?(track: @track)
  end

  test 'analyze_jump names the available disciplines when the key is wrong' do
    assert_includes call('analyze_jump', error: true, track_id: @track.id, discipline_key: 'nope')['error'], DISCIPLINE
  end

  test 'follow-up tools work on the analyzed jump' do
    context = { jump_id: @track.id, discipline_key: DISCIPLINE }

    assert_equal @rival.id, call('field_jump', **context, rank: 1)['track_id']
    assert_predicate call('series', **context, track_id: @rival.id, phase: 'window')['rows'], :any?
    assert_equal 1, call('what_if', **context, results: { distance_in_altitude: 400, flare: 40 })['rank']
  end

  test 'standings show the leaders and the signed-in pilot' do
    data = call('get_standings', competition_id: @competition.id, year: 2025)

    assert_equal @rival.id, data['standings'].first['track_id']
    assert_equal 2, data.dig('me', 'rank')
  end

  test 'private rankings are hidden from outsiders' do
    @competition.participants.delete_all
    @competition.update_columns(visibility: VirtualCompetition.visibilities[:private_competition])

    assert_match(/Not found/, call('get_standings', error: true, competition_id: @competition.id)['error'])
    assert_not_includes call('list_competitions', include_finished: true)['competitions'].pluck('id'), @competition.id
    assert_not_includes call('get_track', track_id: @track.id)['online_rankings'].pluck('competition_id'),
                        @competition.id
  end

  test 'find searches pilots, places and suits' do
    assert_includes call('find', type: 'pilot', query: 'john')['matches'].pluck('id'), profiles(:john).id
    assert_includes call('find', type: 'place', query: 'helle')['matches'].pluck('id'), places(:hellesylt).id
    assert_includes call('find', type: 'suit', query: suits(:apache).name)['matches'].pluck('id'), suits(:apache).id
  end

  test 'every tool is announced as read-only' do
    tools = request('tools/list')['tools']

    assert_equal tools.size, tools.pluck('name').uniq.size
    assert(tools.all? { |tool| tool.dig('annotations', 'readOnlyHint') })
  end

  private

  def call(name, error: false, **arguments)
    result = request('tools/call', name:, arguments:)
    text = result['content'].first['text']
    assert_equal error, result['isError'], text
    JSON.parse(text)
  end

  def request(method, **params)
    body = { jsonrpc: '2.0', id: 1, method:, params: }.to_json
    env = Rack::MockRequest.env_for('https://skyderby.test/mcp', method: 'POST', input: body,
                                                                 'CONTENT_TYPE' => 'application/json',
                                                                 'HTTP_ACCEPT' => 'application/json')
    _status, _headers, response = AiConnector::Server.transport_for(@user, base_url: 'https://skyderby.test').call(env)
    data = JSON.parse(response.first)
    data['result'] || flunk(data.to_s)
  end

  def create_jump(profile, distance:, flare:)
    create_track_from_file('WBR/Yegor_16_Round3.CSV', kind: :base, recorded_at: Time.zone.parse('2025-06-01'),
                                                      pilot: profile).tap do |track|
      @competition.disciplines.zip([distance, flare]) { |part, result| part.results.create!(track:, result:) }
    end
  end
end
