class CreateUserAdmins < ActiveRecord::Migration[6.0]
  def change
    create_table :user_admins do |t|
      t.references :user, null: false, index: { unique: true }
      t.references :role
    end
  end
end
