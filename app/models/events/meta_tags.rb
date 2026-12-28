module Events
  class MetaTags < SimpleDelegator
    SPORTS = {
      'Tournament' => 'BASE Race',
      'PerformanceCompetition' => 'Wingsuit performance flying',
      'SpeedSkydivingCompetition' => 'Speed skydiving',
      'Boogie' => 'Tracking competition'
    }.freeze

    STATIC_MAP_FILENAME = 'static_map.png'.freeze

    def initialize(event, url: nil, default_image_url: nil)
      super(event)
      @url = url
      @default_image_url = default_image_url
    end

    attr_reader :url, :default_image_url
    alias canonical_url url

    def indexable?
      public_event? && !draft? && !surprise?
    end

    def sport
      SPORTS.fetch(__getobj__.class.name)
    end

    def description
      [headline, participants, I18n.t('meta.events.cta')].compact_blank.join(' ')
    end

    def structured_data
      {
        '@context' => 'https://schema.org',
        '@type' => 'SportsEvent',
        'name' => name,
        'sport' => sport,
        'url' => url,
        'startDate' => starts_at&.iso8601,
        'endDate' => ended_on&.iso8601,
        'eventStatus' => 'https://schema.org/EventScheduled',
        'description' => description,
        'image' => images.presence,
        'location' => structured_location,
        'organizer' => structured_organizers,
        'performer' => structured_performers
      }.compact
    end

    private

    def headline
      key = location.present? ? 'meta.events.headline_with_place' : 'meta.events.headline'
      I18n.t(key, sport:, location:, date:)
    end

    def participants
      count = competitors.count
      return if count.zero?

      competitors_phrase = I18n.t('meta.events.competitors', count:)
      countries = countries_count
      return I18n.t('meta.events.participants_only', competitors: competitors_phrase) if countries.zero?

      I18n.t('meta.events.participants',
             competitors: competitors_phrase,
             countries: I18n.t('meta.events.countries', count: countries))
    end

    def countries_count
      competitors.joins(:profile).where.not(profiles: { country_id: nil })
                 .distinct.count('profiles.country_id')
    end

    def location
      return if place.blank?

      [place.name, place.country_name].compact_blank.join(', ')
    end

    def date
      starts_at&.strftime('%B %-d, %Y')
    end

    def structured_location
      return if place.blank?

      {
        '@type' => 'Place',
        'name' => place.name,
        'address' => structured_address,
        'geo' => structured_geo
      }.compact
    end

    def structured_address
      return if place.country_name.blank?

      { '@type' => 'PostalAddress', 'addressCountry' => place.country_name }
    end

    def structured_geo
      return if place.latitude.blank? || place.longitude.blank?

      {
        '@type' => 'GeoCoordinates',
        'latitude' => place.latitude.to_f,
        'longitude' => place.longitude.to_f
      }
    end

    def ended_on
      return if starts_at.blank? || last_jump_on.blank?
      return unless finished? || last_jump_on < 1.week.ago.to_date

      [starts_at, last_jump_on].max
    end

    def last_jump_on
      return @last_jump_on if defined?(@last_jump_on)

      @last_jump_on = tracks.maximum(:recorded_at)&.then { |time| (time.utc + solar_offset).to_date }
    end

    def solar_offset = ((place&.longitude || 0) / 15).to_f.hours

    def images
      place_images = place_photos.map { |photo| absolute_url(photo.image_url) }

      place_images.presence || [default_image_url].compact
    end

    def place_photos
      return [] if place.blank?

      place.attached_photos.reject { |photo| photo.image.filename.to_s == STATIC_MAP_FILENAME }
    end

    def structured_organizers
      [responsible, *organizers.includes(user: :profile).map(&:user)]
        .compact.uniq
        .select { |user| user.name.present? }
        .map { |user| structured_person(user.name, user.profile) }
        .presence
    end

    def structured_performers
      competitors.includes(:profile, :competitor_alias)
                 .select { |competitor| competitor.name.present? }
                 .uniq { |competitor| competitor.profile_id || competitor.name }
                 .map { |competitor| structured_person(competitor.name, competitor.profile) }
                 .presence
    end

    def structured_person(name, profile)
      {
        '@type' => 'Person',
        'name' => name,
        'url' => profile && absolute_url(Rails.application.routes.url_helpers.profile_path(profile))
      }.compact
    end

    def absolute_url(path) = URI.join(url, path).to_s
  end
end
