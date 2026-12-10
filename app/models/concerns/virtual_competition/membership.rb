class VirtualCompetition < ApplicationRecord
  module Membership
    extend ActiveSupport::Concern

    included do
      has_many :participants, dependent: :delete_all
      has_many :participant_profiles, through: :participants, source: :profile
      has_many :categories, -> { ordered }, inverse_of: :virtual_competition, dependent: :delete_all

      validates :visibility, inclusion: { in: %w[public_competition], message: :requires_members_only },
                             unless: :members_only?

      after_update_commit :schedule_participants_rescoring, if: :participants_rescoring_needed?

      scope :listed, -> { public_competition }
      scope :with_participant, ->(profile_id) {
        where(id: Participant.where(profile_id:).select(:virtual_competition_id))
      }
      scope :open_to_profile, ->(profile_id) { where(members_only: false).or(with_participant(profile_id)) }
      scope :listable, lambda { |user|
        next all if user&.admin?
        next listed unless user&.registered?

        listed.or(with_participant(user.profile&.id))
      }
    end

    SCORING_ATTRIBUTES = %w[
      period_from period_to jumps_kind suits_kind place_id finish_line_id discipline discipline_parameter members_only
    ].freeze

    UNCATEGORIZED = 'none'.freeze
    OPEN_VIEW = 'open'.freeze

    def categorized? = members_only? && split_by_categories?

    def view_options = categorized? ? [nil, OPEN_VIEW] : []

    def view_name(option)
      I18n.t(option ? 'virtual_competitions.show.views.open' : 'virtual_competitions.show.views.categories')
    end

    def category_keys
      return [] unless categorized?

      keys = categories.map { it.id.to_s }
      keys << UNCATEGORIZED if participants.exists?(category_id: nil)
      keys
    end

    def category_name(key)
      return I18n.t('virtual_competitions.show.categories.none') if key == UNCATEGORIZED

      categories.find { it.id.to_s == key }&.name
    end

    def participants_roster = ParticipantsRoster.new(self)

    def viewable?(user) = !private_competition? || manageable_by?(user) || participant?(user&.profile)

    def manageable_by?(user)
      return false unless user&.registered?

      user.admin? || participants.admins.exists?(profile: user.profile)
    end

    def participant?(profile) = profile.present? && participants.exists?(profile:)

    def rescore_participants
      return unless members_only?

      results.delete_all
      participants.find_each(&:score_tracks)
    end

    private

    def participants_rescoring_needed? = members_only? && saved_changes.keys.intersect?(SCORING_ATTRIBUTES)

    def schedule_participants_rescoring = RescoringJob.perform_later(id)
  end
end
