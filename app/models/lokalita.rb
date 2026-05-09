# encoding: utf-8
# Model zastávky v trase — GPS súradnice a poradie doručenia
class Lokalita < ApplicationRecord
  self.table_name = "lokality"

  belongs_to :trasa_kuriera, optional: true

  validates :latitude,  presence: true
  validates :longitude, presence: true

  def aktualizuj_cas_prichodu!(cas)
    update!(cas_prichodu: cas)
  end

  def aktualizuj_poradie_v_doruceni!(poradie)
    update!(poradie_v_doruceni: poradie)
  end

  # Skrátený GPS reťazec pre zobrazenie
  def gps_string
    "#{latitude.round(4)}, #{longitude.round(4)}"
  end
end
