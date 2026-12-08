require 'test_helper'

class VirtualCompetition::MembershipTest < ActiveSupport::TestCase
  setup do
    @competition = virtual_competitions(:feather_challenge)
  end

  test 'private ranking is viewable by participants and administrators only' do
    assert @competition.viewable?(users(:regular_user))
    assert @competition.viewable?(users(:admin))
    assert @competition.viewable?(users(:event_responsible))
    assert_not @competition.viewable?(users(:places_editor))
    assert_not @competition.viewable?(nil)
  end

  test 'unlisted ranking is viewable by anyone but listed only for members' do
    @competition.update!(visibility: :unlisted_competition)

    assert @competition.viewable?(users(:places_editor))
    assert_includes VirtualCompetition.listable(users(:regular_user)), @competition
    assert_not_includes VirtualCompetition.listable(users(:places_editor)), @competition
  end

  test 'only members-only competitions can be unlisted or private' do
    @competition.members_only = false

    assert_not @competition.valid?
    assert_predicate @competition.errors[:visibility], :any?

    @competition.visibility = :public_competition

    assert_predicate @competition, :valid?
  end

  test 'public members-only competition is listed for everyone but scores participants only' do
    @competition.update!(visibility: :public_competition)

    assert_includes VirtualCompetition.listable(users(:places_editor)), @competition
    assert_includes VirtualCompetition.open_to_profile(profiles(:regular_user).id), @competition
    assert_not_includes VirtualCompetition.open_to_profile(profiles(:john).id), @competition
  end

  test 'open competition scores everyone' do
    @competition.update!(visibility: :public_competition, members_only: false)

    assert_includes VirtualCompetition.open_to_profile(profiles(:john).id), @competition
  end
end
