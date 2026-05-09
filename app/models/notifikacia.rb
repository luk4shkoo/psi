# encoding: utf-8
# Model notifikácie — správy medzi systémom, dispečerom a kuriérom
class Notifikacia < ApplicationRecord
  self.table_name = "notifikacie"

  belongs_to :courier, optional: true
  belongs_to :order,   optional: true

  # Typy: info (0), upozornenie (1), chyba (2)
  enum typ: { info: 0, upozornenie: 1, chyba: 2 }

  validates :sprava, presence: true

  scope :neprecitane, -> { where(precitana: false) }
  scope :pre_kuriera, ->(c) { where(courier: c) }

  def odoslat!
    update!(precitana: false)
    true
  end

  def typ_label
    { "info" => "Info", "upozornenie" => "Upozornenie", "chyba" => "Chyba" }[typ] || typ
  end

  def typ_icon
    { "info" => "i", "upozornenie" => "!", "chyba" => "x" }[typ] || "-"
  end
end
