module Track::RecordedOn
  extend ActiveSupport::Concern

  RECORDED_ON_SQL = 'COALESCE(tracks.recorded_on, tracks.recorded_at::date)'.freeze

  included do
    before_update :assign_recorded_on, if: :recorded_on_outdated?

    scope :recorded_on_between, ->(from, to) {
      relation = all
      relation = relation.where("#{RECORDED_ON_SQL} >= ?", from) if from
      relation = relation.where("#{RECORDED_ON_SQL} <= ?", to) if to
      relation
    }
  end

  def recorded_on = super || recorded_at&.to_date

  def assign_recorded_on(point = place_anchor_point)
    zone = place&.time_zone || Place.time_zone_at(point) || 'UTC'
    self.recorded_on = recorded_at.in_time_zone(zone).to_date
  end

  private

  def recorded_on_outdated? = recorded_on_in_database && place_id_changed?
end
