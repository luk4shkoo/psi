# encoding: utf-8
# Model dispečera — autentifikácia a správa kuriérov
class User < ApplicationRecord
  has_secure_password

  ROLY = %w[dispecer].freeze

  validates :email, presence: true, uniqueness: { case_sensitive: false },
            format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :meno, presence: true
  validates :rola, inclusion: { in: ROLY }

  before_save { self.email = email.downcase.strip }

  def dispecer?
    rola == "dispecer"
  end

  def prihlasit_sa
    true
  end

  def ohlasit_sa
    true
  end

  # Aktualizuje čas a dĺžku trasy
  def upravit_trasu(trasa)
    trasa.aktualizuj_cas!
    trasa.aktualizuj_dlzku!
  end

  def potvrdit_trasu(trasa)
    trasa
  end

  def priradit_prioritu(order, priorita)
    order.update!(priorita: priorita)
  end

  # Vráti aktívne objednávky pre daného kuriéra
  def poslat_zoznam_zasielok(courier)
    courier.orders.where(stav: %w[priradene na_ceste])
  end

  # UC03: štatistiky výkonu pre každého kuriéra
  def vyhodnotit_vykonnost_kurierov
    Courier.all.map do |k|
      {
        kurier:   k,
        dorucene: k.orders.where(stav: "dorucene").count,
        aktivne:  k.aktualne_balikov,
        pct:      k.kapacita_pct
      }
    end
  end
end
