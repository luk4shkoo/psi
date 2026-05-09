# encoding: utf-8
# Model zásielky — fyzický balík viazaný na objednávku a trasu
class Zasielka < ApplicationRecord
  self.table_name = "zasielky"

  belongs_to :order
  belongs_to :trasa_kuriera, optional: true

  STAVY_PRIDELENIA = %w[caka priradena dorucena].freeze

  validates :vaha,            numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :stav_pridelenia, inclusion: { in: [0, 1, 2] }

  def aktualizuj_prioritu!(nova)
    update!(priorita: nova)
  end

  def aktualizuj_stav_pridelenia!(novy_stav)
    update!(stav_pridelenia: novy_stav)
  end

  def aktualizuj_cas_dovozu!(cas)
    update!(casove_obmedzenie: cas)
  end

  # Textový popis stavu (0=Caka, 1=Priradena, 2=Dorucena)
  def stav_label
    %w[Caka Priradena Dorucena][stav_pridelenia] || "Neznamy"
  end
end
