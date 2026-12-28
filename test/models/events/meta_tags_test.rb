require 'test_helper'

class Events::MetaTagsTest < ActiveSupport::TestCase
  setup do
    @tournament = tournaments(:world_base_race)
    @meta = Events::MetaTags.new(@tournament, url: 'https://skyderby.ru/events/tournaments/1')
  end

  test '#sport maps each event type to its schema.org sport' do
    assert_equal 'BASE Race', Events::MetaTags.new(Tournament.new).sport
    assert_equal 'Wingsuit performance flying', Events::MetaTags.new(PerformanceCompetition.new).sport
    assert_equal 'Speed skydiving', Events::MetaTags.new(SpeedSkydivingCompetition.new).sport
    assert_equal 'Tracking competition', Events::MetaTags.new(Boogie.new).sport
  end

  test '#description composes sport, place, date, participants and CTA' do
    description = @meta.description

    assert_includes description, 'BASE Race at Hellesylt(WBR), Norway'
    assert_includes description, 'July 3, 2016'
    assert_includes description, '1 competitor from 1 country'
    assert_includes description, 'Skyderby'
  end

  test '#structured_data builds a SportsEvent with location, country and geo' do
    data = @meta.structured_data

    assert_equal 'SportsEvent', data['@type']
    assert_equal 'WBR', data['name']
    assert_equal 'BASE Race', data['sport']
    assert_equal 'https://skyderby.ru/events/tournaments/1', data['url']
    assert_equal '2016-07-03', data['startDate']
    assert_equal 'Norway', data.dig('location', 'address', 'addressCountry')
    assert_in_delta 62.0578, data.dig('location', 'geo', 'latitude'), 0.001
  end

  test '#structured_data lists the responsible user and organizers without duplicates' do
    @tournament.organizers.create!(user: users(:event_responsible))
    @tournament.organizers.create!(user: users(:regular_user))

    organizers = @meta.structured_data['organizer']

    assert_equal ['Regular user', 'Organizer'], organizers.pluck('name')
    assert_equal "https://skyderby.ru/profiles/#{profiles(:regular_user).id}", organizers.first['url']
  end

  test '#structured_data lists competitors as performers for every event type' do
    {
      tournaments(:world_base_race) => ['John'],
      performance_competition => %w[Alex John Travis],
      boogie => %w[Alex John Organizer Travis],
      speed_skydiving_competitions(:nationals) => ['Ingrid Maynard', 'Nigel Hinton']
    }.each do |event, names|
      assert_equal names, structured_data_for(event)['performer'].pluck('name').sort
    end
  end

  test '#structured_data omits performers when there are no competitors' do
    event = SpeedSkydivingCompetition.create!(
      name: 'Empty', starts_at: Date.current, place: places(:puschino), responsible: users(:event_responsible)
    )

    assert_not_includes structured_data_for(event).keys, 'performer'
  end

  test '#structured_data takes endDate from the last jump for every event type' do
    tracks(:hellesylt).update_columns(recorded_at: '2015-03-04 10:00:00 UTC')
    tracks(:boogie_track_3).update_columns(recorded_at: '2015-03-05 10:00:00 UTC')
    tracks(:speed_skydiving_track).update_columns(recorded_at: '2021-07-23 10:00:00 UTC')
    tracks(:track_with_video).update_columns(
      recorded_at: '2016-07-06 10:00:00 UTC', owner_type: 'Tournament', owner_id: @tournament.id
    )

    assert_equal '2015-03-04', structured_data_for(performance_competition)['endDate']
    assert_equal '2015-03-05', structured_data_for(boogie)['endDate']
    assert_equal '2021-07-23', structured_data_for(speed_skydiving_competitions(:nationals))['endDate']
    assert_equal '2016-07-06', structured_data_for(@tournament)['endDate']
  end

  test '#structured_data uses the local date of the last jump' do
    event = speed_skydiving_competitions(:nationals)
    event.update!(place: places(:kapowsin))
    tracks(:speed_skydiving_track).update_columns(recorded_at: '2021-07-23 01:00:00 UTC')

    assert_equal '2021-07-22', structured_data_for(event)['endDate']
  end

  test '#structured_data omits endDate while the event is still running or has no jumps' do
    event = speed_skydiving_competitions(:nationals)
    track = tracks(:speed_skydiving_track)

    track.update_columns(recorded_at: nil)
    assert_not_includes structured_data_for(event).keys, 'endDate'

    track.update_columns(recorded_at: 1.day.ago)
    assert_not_includes structured_data_for(event).keys, 'endDate'

    event.finished!
    assert_includes structured_data_for(event).keys, 'endDate'
  end

  test '#structured_data uses place photos and falls back to the default image' do
    assert_equal ['https://skyderby.ru/cover.png'], structured_data_for(@tournament)['image']

    attach_place_photo('static_map.png')
    assert_equal ['https://skyderby.ru/cover.png'], structured_data_for(@tournament.reload)['image']

    attach_place_photo('exit.jpg')
    images = structured_data_for(@tournament.reload)['image']

    assert_equal 1, images.size
    assert_match %r{\Ahttps://skyderby\.ru/.+/exit\.jpg\z}, images.first
  end

  test '#structured_data escapes HTML entities so it is safe inside a script tag' do
    @tournament.name = 'Evil </script>'
    json = @meta.structured_data.to_json

    assert_not_includes json, '</script>'
    assert_nothing_raised { JSON.parse(json) }
  end

  test '#indexable? is true only for public, published or finished events' do
    @tournament.visibility = :public_event

    %i[published finished].each do |status|
      @tournament.status = status
      assert_predicate Events::MetaTags.new(@tournament), :indexable?, "expected indexable when #{status}"
    end

    %i[draft surprise].each do |status|
      @tournament.status = status
      assert_not Events::MetaTags.new(@tournament).indexable?, "expected not indexable when #{status}"
    end
  end

  test '#indexable? is false for unlisted and private events' do
    @tournament.status = :published

    %i[unlisted_event private_event].each do |visibility|
      @tournament.visibility = visibility
      assert_not Events::MetaTags.new(@tournament).indexable?, "expected not indexable when #{visibility}"
    end
  end

  private

  def performance_competition = PerformanceCompetition.find(events(:nationals).id)

  def boogie = Boogie.find(events(:boogie).id)

  def structured_data_for(event)
    Events::MetaTags.new(
      event,
      url: 'https://skyderby.ru/events/1',
      default_image_url: 'https://skyderby.ru/cover.png'
    ).structured_data
  end

  def attach_place_photo(filename)
    @tournament.place.photos.create!(
      image: {
        io: Rails.public_path.join('images/place_photo.jpg').open,
        filename:,
        content_type: 'image/jpeg'
      }
    )
  end
end
