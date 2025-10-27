class CreateProjects < ActiveRecord::Migration[8.0]
  def change
    create_table :projects do |t|
      t.string :name
      t.text :description
      t.references :team, null: false, foreign_key: true
      t.string :status
      t.boolean :archived

      t.timestamps
    end
  end
end
