class VirtualCompetition::RescoringJob < ApplicationJob
  def perform(competition_id)
    VirtualCompetition.find_by(id: competition_id)&.rescore_participants
  end
end
