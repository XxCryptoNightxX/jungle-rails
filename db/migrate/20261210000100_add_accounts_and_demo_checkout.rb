class AddAccountsAndDemoCheckout < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :email, null: false
      t.string :password_digest, null: false
      t.boolean :admin, null: false, default: false
      t.timestamps
    end
    add_index :users, :email, unique: true
    add_reference :orders, :user, foreign_key: true
    add_column :orders, :checkout_token, :string
    add_index :orders, :checkout_token, unique: true
    add_column :products, :archived, :boolean, default: false, null: false
  end
end
