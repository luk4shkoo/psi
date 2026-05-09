# encoding: utf-8
# Model platby — suma, metóda a stav platby k objednávke
class Platba < ApplicationRecord
  self.table_name = "platby"

  belongs_to :order

  # Stavy: caka (0), zaplatene (1), vratene (2)
  enum stav: { caka: 0, zaplatene: 1, vratene: 2 }

  validates :suma,   presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :metoda, presence: true

  METODY = %w[visa apple_pay hotovost].freeze

  # Označí platbu ako zaplatenú
  def spracovat_platbu!
    update!(stav: :zaplatene)
  end

  # Vráti platbu zákazníkovi
  def vrat_platbu!
    update!(stav: :vratene)
  end

  def metoda_label
    { "visa" => "VISA", "apple_pay" => "Apple Pay", "hotovost" => "Hotovost" }[metoda] || metoda
  end

  def stav_label
    { "caka" => "Caka", "zaplatene" => "Zaplatene", "vratene" => "Vratene" }[stav] || stav
  end
end
