class CreateNotifications < ActiveRecord::Migration[8.1]
  def change
    create_table :notifications do |t|
      t.references :user, null: false, foreign_key: true
      t.references :notifiable, polymorphic: true, null: false
      t.string :title
      t.text :body
      t.datetime :read_at
      t.string :action_url

      t.timestamps
    end
  end
end
