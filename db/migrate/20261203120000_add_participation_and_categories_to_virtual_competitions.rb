class AddParticipationAndCategoriesToVirtualCompetitions < ActiveRecord::Migration[8.1]
  def up
    change_table :virtual_competitions, bulk: true do |t|
      t.boolean :members_only, default: false, null: false
      t.boolean :split_by_categories, default: false, null: false
    end

    execute 'UPDATE virtual_competitions SET members_only = TRUE WHERE visibility <> 0'

    create_table :virtual_competition_categories do |t|
      t.references :virtual_competition, type: :integer, null: false, index: false,
                                         foreign_key: { on_delete: :cascade }
      t.string :name, null: false
      t.integer :position, default: 0, null: false
      t.timestamps
      t.index %i[virtual_competition_id name], unique: true
    end

    add_reference :virtual_competition_participants, :category,
                  foreign_key: { to_table: :virtual_competition_categories, on_delete: :nullify }
  end

  def down
    remove_reference :virtual_competition_participants, :category
    drop_table :virtual_competition_categories
    change_table :virtual_competitions, bulk: true do |t|
      t.remove :members_only, :split_by_categories
    end
  end
end
