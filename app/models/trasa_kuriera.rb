# encoding: utf-8
# Model trasy kuriéra — zastávky, terén a odhadovaný čas doručenia
class TrasaKuriera < ApplicationRecord
  self.table_name = "trasy_kurierov"

  belongs_to :courier
  has_many   :lokality, dependent: :destroy
  has_many   :zasielky, dependent: :nullify

  # Typy terénu ovplyvňujúce odhadovaný čas
  TYPY_TERENU = %w[sneh dazd sucho].freeze

  validates :typ_terenu, inclusion: { in: TYPY_TERENU }
  validates :courier,    presence: true

  # Prepočíta a uloží odhadovaný čas podľa dĺžky a terénu
  def aktualizuj_cas!
    update!(odhadovany_cas: vypocitaj_cas)
  end

  # Dĺžka trasy = počet zastávok × 3 km (min. 1)
  def aktualizuj_dlzku!
    update!(dlzka: [lokality.count * 3, 1].max)
  end

  def teren_label
    { "sneh" => "Sneh", "dazd" => "Dazd", "sucho" => "Sucho" }[typ_terenu] || typ_terenu
  end

  def teren_icon
    { "sneh" => "snow", "dazd" => "rain", "sucho" => "sun" }[typ_terenu] || "-"
  end

  private

  # Základný čas: 3 min/km, +20 min sneh, +10 min dážď
  def vypocitaj_cas
    base = dlzka.to_i * 3
    base += 20 if typ_terenu == "sneh"
    base += 10 if typ_terenu == "dazd"
    base
  end
end
