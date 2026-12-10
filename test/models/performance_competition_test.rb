require 'test_helper'

class EventTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  test 'initial state' do
    date = Time.zone.local(2024, 3, 24)
    travel_to date
    user = create :user
    event = PerformanceCompetition.create!(name: 'Test event', responsible: user, starts_at: Time.zone.today)
    assert_equal 'draft', event.status
    assert_equal 'Test event', event.name
    assert_equal 2500, event.range_from
    assert_equal 1500, event.range_to
    assert_not event.apply_penalty_to_score
    assert_equal 'on_9_sec', event.designated_lane_start
  end

  test 'changes visibility to public from private makes tracks public' do
    event = create :event, visibility: Event.visibilities[:private_event]
    section = create :event_section, event: event
    competitor = create :event_competitor, category: section
    round = create :event_round, event: event
    track = create :empty_track, visibility: Track.visibilities[:unlisted_track]
    create :event_result, competitor: competitor, round: round, track: track

    assert_enqueued_with job: OnlineCompetitionJob, args: [track.id] do
      event.public_event!
    end
    track.reload

    assert_predicate track, :public_track?
  end

  test 'enqueues online competition scoring only after the visibility change commits' do
    event = create :event, visibility: Event.visibilities[:private_event]
    section = create :event_section, event: event
    competitor = create :event_competitor, category: section
    round = create :event_round, event: event
    track = create :empty_track, visibility: Track.visibilities[:unlisted_track]
    create :event_result, competitor: competitor, round: round, track: track

    assert_enqueued_with job: OnlineCompetitionJob, args: [track.id] do
      PerformanceCompetition.transaction do
        assert_no_enqueued_jobs only: OnlineCompetitionJob do
          event.public_event!
        end
      end
    end
  end

  test 'changes visibility to unlisted from public makes tracks unlisted' do
    event = create :event, visibility: PerformanceCompetition.visibilities[:public_event]
    section = create :event_section, event: event
    competitor = create :event_competitor, category: section
    round = create :event_round, event: event
    track = create :empty_track, visibility: Track.visibilities[:public_track]
    create :event_result, competitor: competitor, round: round, track: track

    event.private_event!
    track.reload

    assert_predicate track, :unlisted_track?
  end

  test 'permanently_delete removes event and associated records' do
    event = events(:nationals)
    category = event.categories.first
    round = event.rounds.first

    3.times do
      create(
        :event_result,
        round: round,
        competitor: create(:event_competitor, event:, category:),
        track: create(:empty_track)
      )
    end

    event.permanently_delete

    assert_predicate event, :destroyed?
    assert_empty PerformanceCompetition::Category.where(event:)
    assert_empty PerformanceCompetition::Competitor.where(event:)
    assert_empty PerformanceCompetition::Round.where(event:)
    assert_empty PerformanceCompetition::Result.where(round: event.rounds)

    tracks = Track.includes(event_result: :round)
                  .where(event_results: { event_rounds: { event_id: event.id } })

    assert_empty tracks
  end

  test 'permanently_delete with including_tracks option deletes tracks' do
    event = events(:nationals)
    category = event.categories.first
    round = event.rounds.first

    3.times do
      create(
        :event_result,
        round:,
        competitor: create(:event_competitor, event:, category:),
        track: create(:empty_track)
      )
    end

    track_ids = event.tracks.pluck(:id)

    event.permanently_delete(including_tracks: true)

    assert_predicate event, :destroyed?
    assert_empty Track.where(id: track_ids)
  end

  test 'permanently_delete removes a finished event with teams' do
    event = events(:nationals)
    team = event.teams.create!(name: 'Team')
    event.competitors.first.update!(team:)
    event.update!(status: :finished)

    event.permanently_delete

    assert_predicate event, :destroyed?
    assert_empty PerformanceCompetition::Team.where(event:)
  end
end
