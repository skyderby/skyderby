module Place::TimeZone
  extend ActiveSupport::Concern

  included do
    before_validation :detect_time_zone, if: :time_zone_outdated?

    validates :time_zone, inclusion: { in: ->(_place) { Place.time_zone_names } }, allow_nil: true
  end

  class_methods do
    def time_zone_names = TZInfo::Timezone.all_identifiers

    def time_zone_at(point)
      return if point&.latitude.blank? || point.longitude.blank?

      name = TZF.tz_name(point.latitude.to_f, point.longitude.to_f)
      name if time_zone_names.include?(name)
    end
  end

  private

  def time_zone_outdated?
    return true if time_zone.blank?

    (latitude_changed? || longitude_changed?) && !time_zone_changed?
  end

  def detect_time_zone = self.time_zone = Place.time_zone_at(self)
end
