# encoding: utf-8
# Model kuriéra — spravuje stav, polohu a kapacitu
class Courier < ApplicationRecord
  has_many :orders,         dependent: :nullify
  has_many :trasy_kurierov, dependent: :destroy,  class_name: "TrasaKuriera"
  has_many :notifikacie,    dependent: :destroy,  class_name: "Notifikacia"
  has_many :reporty,        dependent: :destroy,  class_name: "Report"
  has_one  :mapa,           dependent: :destroy,  class_name: "Mapa"

  STAVY = %w[aktivny prestavka plne_vytazeny caka].freeze
  TYPY  = %w[dodavka osobne kamion].freeze

  validates :meno, :kurier_id, presence: true
  validates :kurier_id, uniqueness: true
  validates :stav, inclusion: { in: STAVY }
  validates :typ_vozidla, inclusion: { in: TYPY }

  scope :aktivni, -> { where(stav: %w[aktivny prestavka]) }
  scope :volni,   -> { where(stav: %w[aktivny caka]) }

  # Počet aktívnych balíkov kuriéra
  def aktualne_balikov
    orders.where(stav: %w[priradene na_ceste]).count
  end

  # Percentuálna vyťaženosť kapacity
  def kapacita_pct
    (aktualne_balikov.to_f / [max_balikov, 1].max * 100).to_i
  end

  def stav_label
    {
      "aktivny"       => "Aktivny",
      "prestavka"     => "Prestavka",
      "plne_vytazeny" => "Plne vytazeny",
      "caka"          => "Caka"
    }[stav] || stav
  end

  def vozidlo_icon
    { "dodavka" => "🚚", "osobne" => "🚗", "kamion" => "🚛" }[typ_vozidla] || "📦"
  end

  # Vráti poslednú trasu kuriéra
  def aktualna_trasa
    trasy_kurierov.order(created_at: :desc).first
  end

  # Nahlási poruchu — vytvorí notifikáciu a prepne kuriéra na prestávku
  def nahlas_poruchu!(sprava = "Porucha vozidla")
    notifikacie.create!(
      typ: :upozornenie,
      sprava: "Kurier #{meno} nahlasil poruchu: #{sprava}"
    )
    update!(stav: "prestavka")
  end

  # Aktualizuje GPS polohu, voliteľne aj textový názov lokality
  def aktualizuj_polohu!(lat, lng, lokalita_text = nil)
    update!(gps_lat: lat, gps_lng: lng)
    update!(lokalita: lokalita_text) if lokalita_text.present?
  end
end
