require 'test_helper'

class VirtualCompetition::MembershipTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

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

  test 'changing scoring settings rescores participants tracks' do
    assert_enqueued_with(job: VirtualCompetition::RescoringJob, args: [@competition.id]) do
      @competition.update!(period_from: 1.year.ago.to_date)
    end
  end

  test 'changing visibility does not rescore' do
    assert_no_enqueued_jobs(only: VirtualCompetition::RescoringJob) do
      @competition.update!(visibility: :unlisted_competition)
    end
  end

  test 'rescoring picks up tracks that moved into the period and drops the rest' do
    track = create_track_from_file '06-38-21_SimonP.CSV', kind: :base, pilot: profiles(:regular_user)
    @competition.update_columns(period_from: track.recorded_at.to_date + 1.day)
    @competition.participants.find_each(&:score_tracks)

    assert_not @competition.results.exists?(track:)

    @competition.update_columns(period_from: track.recorded_at.to_date)
    @competition.rescore_participants

    assert @competition.results.exists?(track:)

    @competition.update_columns(period_from: track.recorded_at.to_date + 1.day)
    @competition.rescore_participants

    assert_not @competition.results.exists?(track:)
  end
end
