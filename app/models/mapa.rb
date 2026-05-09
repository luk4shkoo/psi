# encoding: utf-8
# Model mapy — zobrazenie aktuálnej polohy kuriéra
class Mapa < ApplicationRecord
  self.table_name = "mapy"

  belongs_to :courier, optional: true

  # Vráti GPS súradnice a info o kuriérovi, alebo nil ak nie je priradený
  def zobraz_polohu_kuriera
    return nil unless courier
    { lat: zobrazena_poloha_lat, lng: zobrazena_poloha_lng,
      kurier: courier.meno, lokalita: courier.lokalita }
  end
end
