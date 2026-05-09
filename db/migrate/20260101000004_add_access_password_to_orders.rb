class AddAccessPasswordToOrders < ActiveRecord::Migration[7.1]
  def change
    add_column :orders, :access_password, :string
  end
end
