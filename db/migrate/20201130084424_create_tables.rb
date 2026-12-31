class CreateTables < ActiveRecord::Migration[6.0]
  def change
    create_table :tables do |t|
      t.references :branch, null: false
      t.string :name, null: false
      t.integer :size, null: false, default: 4
      t.boolean :enable, null: false, default: true
      t.timestamps null: false
    end
  end
end
