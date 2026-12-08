module VirtualCompetitions
  class PeriodsController < ApplicationController
    def show
      @competition = VirtualCompetition.find(params[:virtual_competition_id])
      authorize @competition, :show?
      return redirect_to virtual_competition_path(@competition) unless @competition.custom_intervals?

      @ranking = @competition.ranking(
        interval: @competition.intervals.find_by!(slug: params[:id]),
        page: params[:page], jump_kind: params[:jump_kind], gender: params[:gender],
        view: params[:view]
      )
      @ranking.highlight_profile_id = params[:highlight]
    end

    def self.controller_path = 'virtual_competitions'
  end
end
