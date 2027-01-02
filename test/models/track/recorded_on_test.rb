require 'test_helper'

class Track::RecordedOnTest < ActiveSupport::TestCase
  NEW_YEAR_IN_SYDNEY = Time.utc(2026, 12, 31, 22, 38)

  setup do
    @byron = Place.create!(name: 'Byron Bay', country: countries(:norway), latitude: -28.59521, longitude: 153.547526)
    @track = Track.create!(pilot: profiles(:alex), kind: :skydive, recorded_at: NEW_YEAR_IN_SYDNEY)
  end

  test 'uses the time zone of the place' do
    @track.place = @byron
    @track.assign_recorded_on

    assert_equal Date.new(2027, 1, 1), @track.recorded_on
  end

  test 'uses coordinates of the track when there is no place' do
    @track.assign_recorded_on(Coordinate[-28.59521, 153.547526])

    assert_equal Date.new(2027, 1, 1), @track.recorded_on
  end

  test 'falls back to UTC without a place and coordinates' do
    @track.assign_recorded_on(nil)

    assert_equal Date.new(2026, 12, 31), @track.recorded_on
  end

  test 'follows the place of a track that already has a local date' do
    @track.assign_recorded_on(nil)
    @track.save!
    @track.update!(place: @byron)

    assert_equal Date.new(2027, 1, 1), @track.reload.recorded_on
  end

  test 'keeps old tracks on the UTC date' do
    @track.update!(place: @byron)

    assert_nil @track.reload.read_attribute(:recorded_on)
    assert_equal Date.new(2026, 12, 31), @track.recorded_on
  end

  test 'filters by local year and dates' do
    @track.update_columns(recorded_on: '2027-01-01')

    assert_includes Track.by_year(2027), @track
    assert_not_includes Track.by_year(2026), @track
    assert_includes Track.recorded_on_between(Date.new(2027, 1, 1), nil), @track
    assert_not_includes Track.recorded_on_between(nil, Date.new(2026, 12, 31)), @track
  end

  test 'competitions are matched by the local date' do
    competition = virtual_competitions(:distance_in_time)
    competition.update_columns(period_from: '2027-01-01', period_to: '2027-12-31')

    assert_not VirtualCompetition.for_date(@track.recorded_on).exists?(competition.id)

    @track.update_columns(recorded_on: '2027-01-01')
    assert VirtualCompetition.for_date(@track.recorded_on).exists?(competition.id)
  end
end
