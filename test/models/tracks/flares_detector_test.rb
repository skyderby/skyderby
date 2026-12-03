require 'test_helper'

class Tracks::FlaresDetectorTest < ActiveSupport::TestCase
  test 'finds flare in skydive track' do
    track = create_track_from_file '13-31-51_Ravenna.CSV'
    track.update!(ff_start: 10, ff_end: 144)
    points = track.freefall_points

    flares = Tracks::FlaresDetector.call(points)

    assert_equal 2, flares.count
    assert_in_delta 7, flares.first.altitude_gain, 1
    assert_in_delta 4, flares.first.gain_duration, 0.5
  end

  test 'keeps a flare the entry speed can explain' do
    flares = Tracks::FlaresDetector.call(climb(entry_speed: 100, gain: 10))

    assert_in_delta 10, flares.sole.altitude_gain, 0.1
  end

  test 'drops a climb without speed before it' do
    assert_empty Tracks::FlaresDetector.call(climb(entry_speed: 30, gain: 3))
  end

  test 'drops a climb higher than the entry speed allows' do
    assert_empty Tracks::FlaresDetector.call(climb(entry_speed: 100, gain: 30))
  end

  test 'skips the plausibility check on request' do
    points = climb(entry_speed: 30, gain: 3)

    assert_equal 1, Tracks::FlaresDetector.call(points, check_plausibility: false).size
  end

  test 'ignores altitude jumps from points before the GPS fix settles' do
    points = climb(entry_speed: 30, gain: 0)
    points[3] = points[3].merge(altitude: points[3][:altitude] + 160, v_speed: -800 / 3.6, vertical_accuracy: 380.0)

    assert_empty Tracks::FlaresDetector.call(points)
  end

  test 'drops a climb explained only by a speed spike before it' do
    points = climb(entry_speed: 100, gain: 30)
    points[7] = points[7].merge(h_speed: 300.0)

    assert_empty Tracks::FlaresDetector.call(points)
  end

  test 'drops a climb that keeps its speed like a climbing aircraft' do
    points = climb(entry_speed: 280, gain: 60).map { |point| point.merge(h_speed: Track::Points.from_kmh(280)) }

    assert_empty Tracks::FlaresDetector.call(points)
  end

  test 'handles empty points' do
    flares = Tracks::FlaresDetector.call([])

    assert_empty flares
  end

  private

  def climb(entry_speed:, gain:)
    entry_speed = Track::Points.from_kmh(entry_speed)
    start = Time.zone.parse('2025-06-01 10:00:00')
    lead = (0..8).map do |second|
      { gps_time: start + second, altitude: 1000.0 - (second * 10), h_speed: entry_speed.to_f, v_speed: 5 / 3.6 }
    end
    rise = (1..5).map do |second|
      { gps_time: start + 8 + second, altitude: 920.0 + (gain * second / 5.0),
        h_speed: entry_speed * (1 - (second / 10.0)), v_speed: -5 / 3.6 }
    end
    lead + rise
  end
end
