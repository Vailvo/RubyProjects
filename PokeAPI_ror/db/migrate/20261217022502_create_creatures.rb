class CreateCreatures < ActiveRecord::Migration[7.2]
  def change
    create_table :creatures do |t|
      t.string :provider
      t.string :external_id
      t.string :name

      t.timestamps
    end
  end
end
