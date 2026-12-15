class CreateDogs < ActiveRecord::Migration[7.2]
  def change
    create_table :dogs do |t|
      t.string :breed
      t.string :string
      t.string :image_url
      t.text :sub_breeds

      t.timestamps
    end
  end
end
