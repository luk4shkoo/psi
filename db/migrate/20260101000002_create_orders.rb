class CreateOrders < ActiveRecord::Migration[7.1]
  def change
    create_table :orders do |t|
      t.string   :order_id,        null: false   # napr. "ORD-772" alebo "8829-XQ"
      t.string   :stav,            default: "nepridelene"  # nepridelene | priradene | na_ceste | dorucene | problem
      t.string   :miesto_vyzdvihnutia
      t.string   :miesto_dorucenia
      t.string   :priorita                       # ASAP | Krehky tovar | Standard
      t.string   :velkost,         default: "M"  # S | M | L | XL
      t.float    :vaha_kg
      t.text     :polozky                        # JSON / čiarkami oddelený popis
      t.text     :specialne_pokyny
      t.datetime :planovany_datum
      t.string   :casove_okno                    # "14:00 - 16:30"
      t.references :courier, foreign_key: true   # nullable - nepridelená
      t.timestamps
    end

    add_index :orders, :order_id, unique: true
    add_index :orders, :stav
  end
end
