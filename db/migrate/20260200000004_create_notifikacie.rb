class CreateNotifikacie < ActiveRecord::Migration[7.1]
  def change
    create_table :notifikacie do |t|
      t.integer :typ,    default: 0   # 0=info, 1=upozornenie, 2=chyba
      t.text    :sprava, null: false
      t.boolean :precitana, default: false
      t.references :courier, foreign_key: true, null: true
      t.references :order,   foreign_key: true, null: true
      t.timestamps
    end
  end
end
