class CreaterasyKurierov < ActiveRecord::Migration[7.1]
  def change
    create_table :trasy_kurierov do |t|
      t.string  :typ_terenu,      default: "sucho"   # sneh | dazd | sucho
      t.integer :dlzka,           default: 0          # v km
      t.integer :odhadovany_cas,  default: 0          # v minútach
      t.references :courier, foreign_key: true, null: false
      t.timestamps
    end
  end
end
