class CreateFeatureFlags < ActiveRecord::Migration[8.1]
  def change
    create_table :feature_flags do |t|
      t.string :name
      t.text :description
      t.boolean :enabled
      t.integer :percentage

      t.timestamps
    end
    add_index :feature_flags, :name, unique: true
  end
end
