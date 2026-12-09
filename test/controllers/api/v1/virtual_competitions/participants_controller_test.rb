require 'test_helper'

class Api::V1::VirtualCompetitions::ParticipantsControllerTest < ActionDispatch::IntegrationTest
  include ApiAuthHelper

  setup { @competition = virtual_competitions(:feather_challenge) }

  test '#index lists participants for ranking administrators' do
    get api_v1_virtual_competition_participants_path(@competition), headers: bearer(:event_responsible_write)

    assert_response :success
    assert_equal 2, response.parsed_body['items'].size
    assert_includes response.parsed_body['items'].pluck('profile').pluck('name'), 'Regular user'
  end

  test '#index is refused to other users' do
    get api_v1_virtual_competition_participants_path(@competition), headers: bearer(:regular_user_read)

    assert_response :forbidden
  end

  test '#create adds a participant' do
    post api_v1_virtual_competition_participants_path(@competition),
         params: { profile_id: profiles(:admin).id, admin: true }, headers: bearer(:event_responsible_write), as: :json

    assert_response :created
    assert_predicate @competition.participants.find_by!(profile: profiles(:admin)), :admin?
  end

  test '#create of an existing administrator keeps their role' do
    post api_v1_virtual_competition_participants_path(@competition),
         params: { profile_id: profiles(:event_responsible).id, admin: false },
         headers: bearer(:event_responsible_write), as: :json

    assert_response :created
    assert_predicate @competition.participants.find_by!(profile: profiles(:event_responsible)), :admin?
  end

  test '#update changes the role and #destroy removes the participant' do
    participant = @competition.participants.find_by!(profile: profiles(:regular_user))

    patch api_v1_virtual_competition_participant_path(@competition, participant),
          params: { admin: false }, headers: bearer(:event_responsible_write), as: :json
    assert_response :success

    delete api_v1_virtual_competition_participant_path(@competition, participant),
           headers: bearer(:event_responsible_write)
    assert_response :success
    assert_not VirtualCompetition::Participant.exists?(participant.id)
  end

  test '#update assigns a category without touching the role' do
    @competition.update!(split_by_categories: true)
    category = @competition.categories.create!(name: 'Advanced')
    participant = virtual_competition_participants(:event_responsible_admin_in_feather_challenge)

    patch api_v1_virtual_competition_participant_path(@competition, participant),
          params: { category_id: category.id }, headers: bearer(:event_responsible_write), as: :json

    assert_response :success
    assert_equal category, participant.reload.category
    assert_predicate participant, :admin?
    body = response.parsed_body
    assert body['categoryRequired']
    assert_equal [{ 'id' => category.id, 'name' => 'Advanced' }], body['categories']
    assert_includes body['items'].pluck('categoryId'), category.id
  end

  test '#index ranks participants within their categories' do
    @competition.update!(split_by_categories: true)
    advanced = @competition.categories.create!(name: 'Advanced')
    newbies = @competition.categories.create!(name: 'Newbies')
    virtual_competition_participants(:regular_user_in_feather_challenge).update!(category: advanced)
    virtual_competition_participants(:event_responsible_admin_in_feather_challenge).update!(category: newbies)
    score(profiles(:regular_user), 300)
    score(profiles(:event_responsible), 200)

    get api_v1_virtual_competition_participants_path(@competition), headers: bearer(:event_responsible_write)

    assert_equal [1, 1], response.parsed_body['items'].pluck('rank')
  end

  test 'ranking details tell administrators they can manage participants' do
    get api_v1_virtual_competition_path(@competition), headers: bearer(:event_responsible_write)

    assert response.parsed_body['competition']['participantsManageable']
  end

  private

  def score(profile, result)
    track = create :empty_track, kind: Track.kinds[:base], pilot: profile
    virtual_competition_disciplines(:feather_challenge_distance).results.create!(track:, result:)
  end
end
