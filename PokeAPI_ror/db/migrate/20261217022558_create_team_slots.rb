class CreateTeamSlots < ActiveRecord::Migration[7.2]
  def change
    create_table :team_slots do |t|
      t.references :team, null: false, foreign_key: true
      t.references :creature, null: true, foreign_key: true
      t.string :slot

      t.timestamps
    end
  end
end
