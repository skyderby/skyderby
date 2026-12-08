require 'test_helper'

class VirtualCompetitions::YearControllerTest < ActionDispatch::IntegrationTest
  test 'redirects if competition is not annual' do
    online_competition = virtual_competitions(:base_race)
    online_competition.custom_intervals!

    get virtual_competition_year_path(virtual_competition_id: online_competition.id, year: 2020)

    assert_redirected_to virtual_competition_path(online_competition.id)
  end

  test 'highlights the requested pilot in a ranking split into categories' do
    competition = virtual_competitions(:feather_challenge)
    sign_in users(:event_responsible)
    competition.update!(split_by_categories: true)
    track = create :empty_track, kind: Track.kinds[:base], pilot: profiles(:regular_user),
                                 recorded_at: Time.zone.parse('2024-06-01')
    virtual_competition_disciplines(:feather_challenge_distance).results.create!(track:, result: 300)

    get virtual_competition_year_path(virtual_competition_id: competition.id, year: 2024,
                                      highlight: profiles(:regular_user).id)

    assert_select '.vc-scoreboard__section', text: 'Not specified'
    assert_select '[data-controller=highlight-scroll] .vc-scoreboard__row--current', 1
  end
end
