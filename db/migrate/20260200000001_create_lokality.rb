class CreateLokality < ActiveRecord::Migration[7.1]
  def change
    create_table :lokality do |t|
      t.float   :latitude,              null: false, default: 48.1486
      t.float   :longitude,             null: false, default: 17.1077
      t.integer :poradie_v_doruceni,    default: 0
      t.integer :cas_prichodu          # minúty od začiatku trasy
      t.string  :nazov
      t.references :trasa_kuriera, foreign_key: true, null: true
      t.timestamps
    end
  end
end
