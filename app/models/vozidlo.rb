# encoding: utf-8
# Servisná trieda (nie AR) — obaľuje Courier a pridáva logiku vozidla
class Vozidlo
  attr_reader :courier

  TYPY = %w[dodavka osobne kamion].freeze

  def initialize(courier)
    @courier = courier
  end

  def kapacita
    courier.max_balikov
  end

  # True ak kuriér nie je plne vyťažený a je aktívny
  def je_volne
    courier.stav.in?(%w[aktivny caka]) && !plne_vytazene?
  end

  def plne_vytazene?
    courier.stav == "plne_vytazeny"
  end

  def typ
    courier.typ_vozidla
  end

  def prucha
    courier.spz
  end

  def icon
    courier.vozidlo_icon
  end

  def self.pre_kuriera(courier)
    new(courier)
  end

  # Všetky vozidlá
  def self.vsetky
    Courier.all.map { |c| new(c) }
  end

  # Iba voľné vozidlá
  def self.volne
    Courier.volni.map { |c| new(c) }
  end
end
