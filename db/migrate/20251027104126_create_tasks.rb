class CreateTasks < ActiveRecord::Migration[8.0]
  def change
    create_table :tasks do |t|
      t.string :title
      t.text :description
      t.references :project, null: false, foreign_key: true
      t.references :assigned_to, null: false, foreign_key: true
      t.references :created_by, null: false, foreign_key: true
      t.string :status
      t.string :priority
      t.datetime :due_date
      t.datetime :completed_at
      t.integer :position

      t.timestamps
    end
  end
end
