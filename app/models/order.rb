# encoding: utf-8
# Model objednávky
class Order < ApplicationRecord
  belongs_to :courier,     optional: true
  has_one    :platba,      dependent: :destroy,  class_name: "Platba"
  has_many   :notifikacie, dependent: :destroy,  class_name: "Notifikacia"
  has_one    :zasielka,    dependent: :destroy,  class_name: "Zasielka"

  STAVY    = %w[nepridelene priradene na_ceste dorucene problem].freeze
  PRIORITY = ["ASAP", "Krehky tovar", "Standard"].freeze
  VELKOSTI = %w[S M L XL].freeze

  validates :order_id, presence: true, uniqueness: true
  validates :miesto_dorucenia, presence: true
  validates :stav, inclusion: { in: STAVY }
  validates :velkost, inclusion: { in: VELKOSTI }, allow_nil: true

  # Scopy pre filtrovanie objednávok
  scope :nepridelene, -> { where(courier_id: nil) }
  scope :aktivne,     -> { where.not(stav: "dorucene") }
  scope :ukoncene,    -> { where(stav: "dorucene") }

  # popis stavu pre UI
  def stav_label
    {
      "nepridelene" => "Nepridelene",
      "priradene"   => "Priradene",
      "na_ceste"    => "Na ceste",
      "dorucene"    => "Dorucene",
      "problem"     => "Problem"
    }[stav] || stav
  end

  # CSS trieda pre farebný badge stavu
  def stav_badge_class
    {
      "nepridelene" => "badge badge--red",
      "priradene"   => "badge badge--gray",
      "na_ceste"    => "badge badge--red",
      "dorucene"    => "badge badge--green",
      "problem"     => "badge badge--solid-red"
    }[stav] || "badge"
  end

  # Priradí kuriéra a pošle mu notifikáciu
  def priradit!(courier)
    update!(courier: courier, stav: stav == "nepridelene" ? "priradene" : stav)
    courier.notifikacie.create!(
      typ: :info,
      sprava: "Bola vam pridelena nova objednavka #{order_id} — dorucit do: #{miesto_dorucenia}",
      order: self
    )
  end

  # Odoberie kuriéra a vráti objednávku do stavu nepridelene
  def odobratie_kuriera!
    update!(courier: nil, stav: "nepridelene")
  end

  # UC01: zákazník mení miesto/dátum/čas doručenia, kuriér dostane notifikáciu
  def zmenit_udaje_dorucenia!(nove_miesto: nil, novy_datum: nil, nove_casove_okno: nil)
    zmeny = {}
    zmeny[:miesto_dorucenia] = nove_miesto      if nove_miesto.present?
    zmeny[:planovany_datum]  = novy_datum        if novy_datum.present?
    zmeny[:casove_okno]      = nove_casove_okno  if nove_casove_okno.present?
    update!(zmeny) if zmeny.any?

    if courier.present?
      courier.notifikacie.create!(
        typ: :upozornenie,
        sprava: "Zakaznik zmenil udaje dorucenia pre #{order_id}. " \
                "Miesto: #{miesto_dorucenia}, cas: #{casove_okno}",
        order: self
      )
    end
    self
  end

  # Označí objednávku ako doručenú a vytvorí potvrdzujúcu notifikáciu
  def oznacit_dorucene!
    update!(stav: "dorucene")
    notifikacie.create!(
      typ: :info,
      sprava: "Objednavka #{order_id} bola uspesne dorucena.",
      courier: courier
    )
  end

  # Vypočíta doplatok za každý km navyše (1.94 €/km)
  def potrebny_doplatop_za_vzdialenost(km_navyse)
    (km_navyse * 1.94).round(2)
  end
end
