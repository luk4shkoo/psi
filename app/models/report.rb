# encoding: utf-8
# Model reportu — denná štatistika výkonu kuriéra
class Report < ApplicationRecord
  self.table_name = "reporty"

  belongs_to :courier, optional: true

  validates :za_datum, presence: true

  scope :za_mesiac, ->(rok, mesiac) {
    where(za_datum: Date.new(rok, mesiac, 1)..Date.new(rok, mesiac, -1))
  }

  # Vygeneruje štatistiky: doručené, nedoručené, meškania za daný deň
  def generovat!
    if courier
      orders = courier.orders.where(
        "DATE(updated_at) = ?", za_datum
      )
      dorucene   = orders.where(stav: "dorucene").count
      nedorucene = orders.where(stav: %w[problem nepridelene]).count
      meskanie   = orders.where("planovany_datum < ? AND stav != ?",
                                Time.current, "dorucene").count
      update!(pocet_dorucenych: dorucene,
              pocet_nedorucenych: nedorucene,
              meskania: meskanie)
    end
    self
  end

  # Percentuálna úspešnosť doručenia
  def uspesnost_pct
    celkom = pocet_dorucenych + pocet_nedorucenych
    return 0 if celkom.zero?
    (pocet_dorucenych.to_f / celkom * 100).round(1)
  end
end
