module VirtualCompetitions
  class CategoriesController < ApplicationController
    before_action :set_competition

    def create
      category = @competition.categories.new(category_params)

      if category.save
        replace_participants
      else
        respond_with_errors category
      end
    end

    def update
      category = @competition.categories.find(params[:id])

      if category.update(category_params)
        replace_participants
      else
        respond_with_errors category
      end
    end

    def destroy
      @competition.categories.find(params[:id]).destroy!

      replace_participants
    end

    private

    def set_competition
      @competition = VirtualCompetition.find(params[:virtual_competition_id])
      authorize @competition, :manage_participants?
    end

    def category_params = params.require(:category).permit(:name)

    def replace_participants
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            'participants', partial: 'virtual_competitions/participants/participants',
                            locals: { roster: @competition.participants_roster }
          )
        end
        format.html { redirect_to virtual_competition_participants_path(@competition) }
      end
    end
  end
end
