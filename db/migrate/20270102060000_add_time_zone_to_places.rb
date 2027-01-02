class AddTimeZoneToPlaces < ActiveRecord::Migration[8.1]
  def up
    add_column :places, :time_zone, :string
    Place.reset_column_information

    Place.find_each do |place|
      place.update_columns(time_zone: Place.time_zone_at(place))
    end
  end

  def down
    remove_column :places, :time_zone
  end
end
