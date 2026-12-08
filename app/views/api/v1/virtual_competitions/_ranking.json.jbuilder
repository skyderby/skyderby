competition = ranking.competition
unless ranking.by_categories?
  scores = ranking.scores
  focused_score = ranking.score_for(focused_profile_id)
  focused_on_page = focused_score && scores.any? { |score| score.profile_id == focused_profile_id }
end

json.competition_id competition.id
json.filters do
  json.jump_kind ranking.jump_kind
  json.gender ranking.gender
  json.view ranking.view
  json.highlight ranking.highlight_profile_id
  json.partial! 'api/v1/virtual_competitions/filter_options',
                competition:, jump_kinds: ranking.jump_kind_options, genders: ranking.gender_options
end
json.unit competition_unit(competition)
json.results_sort_order competition.results_sort_order
json.display_highest_speed competition.display_highest_speed.present?
json.display_highest_gr competition.display_highest_gr.present?
json.worldwide competition.worldwide?
json.show_rank_changes ranking.show_rank_changes?
json.pagination do
  if ranking.by_categories?
    count = ranking.sections.sum { it.scores.size }
    json.page 1
    json.per_page count
    json.total_pages 1
    json.total_count count
  else
    json.page scores.current_page
    json.per_page scores.limit_value
    json.total_pages scores.total_pages
    json.total_count scores.total_count
  end
end

score_partial = 'api/v1/virtual_competitions/score'
json.podium(ranking.podium, partial: score_partial, as: :score, ranking:)
if ranking.by_categories?
  json.sections ranking.sections do |section|
    json.key section.key
    json.title section.title
    json.scores section.scores do |score|
      json.partial! score_partial, score:, ranking:, leader: section.leader
    end
  end
  json.scores do
    rows = ranking.sections.flat_map { |section| section.scores.map { [it, section.leader] } }
    json.array!(rows) do |(score, leader)|
      json.partial! score_partial, score:, ranking:, leader:
    end
  end
else
  json.sections nil
  json.scores(scores, partial: score_partial, as: :score, ranking:)
end
if focused_score && !focused_on_page
  json.focused { json.partial! score_partial, score: focused_score, ranking: }
else
  json.focused nil
end
