class AddTestPaymentStateToOrders < ActiveRecord::Migration[8.1]
  def change
    add_column :orders, :payment_state, :string, null: false, default: "demo"
    add_column :orders, :stripe_session_id, :string
    add_index :orders, :stripe_session_id, unique: true
  end
end
