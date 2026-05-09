class CreateMapy < ActiveRecord::Migration[7.1]
  def change
    create_table :mapy do |t|
      t.float   :zobrazena_poloha_lat,  default: 48.1486
      t.float   :zobrazena_poloha_lng,  default: 17.1077
      t.boolean :je_dostupny_signal,    default: true
      t.references :courier, foreign_key: true, null: true
      t.timestamps
    end
  end
end
