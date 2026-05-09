class CreateZasielky < ActiveRecord::Migration[7.1]
  def change
    create_table :zasielky do |t|
      t.integer :priorita,            default: 0
      t.integer :casove_obmedzenie,   default: 0    # minúty
      t.integer :stav_pridelenia,     default: 0    # 0=čaká, 1=priradená, 2=doručená
      t.decimal :vaha,    precision: 8, scale: 2, default: 0
      t.references :order,           foreign_key: true, null: false
      t.references :trasa_kuriera,   foreign_key: true, null: true
      t.timestamps
    end
  end
end
