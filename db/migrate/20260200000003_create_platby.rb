class CreatePlatby < ActiveRecord::Migration[7.1]
  def change
    create_table :platby do |t|
      t.decimal :suma,    precision: 10, scale: 2, null: false, default: 0
      t.integer :stav,    default: 0   # 0=čaká, 1=zaplatené, 2=vrátené
      t.string  :metoda               # visa | apple_pay | hotovost
      t.string  :posledne_styri
      t.references :order, foreign_key: true, null: false
      t.timestamps
    end
  end
end
