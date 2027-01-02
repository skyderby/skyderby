class AddRecordedOnToTracks < ActiveRecord::Migration[8.1]
  SEASON_START = Time.utc(2026, 12, 31)

  def up
    add_column :tracks, :recorded_on, :date
    Track.reset_column_information

    Track.includes(:place, :point_arrays).where(recorded_at: SEASON_START..).find_each(batch_size: 50) do |track|
      track.assign_recorded_on
      track.update_columns(recorded_on: track.recorded_on)
    end
  end

  def down
    remove_column :tracks, :recorded_on
  end
end
