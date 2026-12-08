require 'test_helper'

class VirtualCompetitions::CategoriesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @competition = virtual_competitions(:feather_challenge)
    @competition.update!(split_by_categories: true)
    sign_in users(:event_responsible)
  end

  test 'adds a category' do
    post virtual_competition_categories_path(@competition), params: { category: { name: 'Advanced' } },
                                                            as: :turbo_stream

    assert_response :success
    assert_equal ['Advanced'], @competition.categories.pluck(:name)
    assert_select 'turbo-stream[target=participants] .roster__category input[value=Advanced]'
  end

  test 'renames a category' do
    category = @competition.categories.create!(name: 'Advanced')

    patch virtual_competition_category_path(@competition, category), params: { category: { name: 'Pro' } },
                                                                     as: :turbo_stream

    assert_equal 'Pro', category.reload.name
  end

  test 'removing a category leaves its pilots without one' do
    category = @competition.categories.create!(name: 'Advanced')
    participant = virtual_competition_participants(:regular_user_in_feather_challenge)
    participant.update!(category:)

    delete virtual_competition_category_path(@competition, category), as: :turbo_stream

    assert_response :success
    assert_nil participant.reload.category
  end

  test 'participant who is not an administrator cannot manage categories' do
    sign_in users(:regular_user)

    post virtual_competition_categories_path(@competition), params: { category: { name: 'Advanced' } },
                                                            as: :turbo_stream

    assert_empty @competition.categories
  end
end
