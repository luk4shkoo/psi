class CreateCouriers < ActiveRecord::Migration[7.1]
  def change
    create_table :couriers do |t|
      t.string  :meno,          null: false
      t.string  :kurier_id,     null: false   # napr. "K-2049"
      t.string  :typ_vozidla,   default: "dodavka"  # dodavka | osobne | kamion
      t.string  :spz
      t.integer :max_balikov,   default: 10
      t.string  :stav,          default: "aktivny"   # aktivny | prestavka | plne_vytazeny | caka
      t.string  :lokalita,      default: "Sklad"
      t.float   :gps_lat
      t.float   :gps_lng
      t.timestamps
    end

    add_index :couriers, :kurier_id, unique: true
  end
end
