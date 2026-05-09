# encoding: utf-8
# Servisná trieda — správa a filtrovanie zoznamu zásielok
class ZoznamZasielok
  attr_reader :zoznam

  def initialize(zoznam = Zasielka.all)
    @zoznam = zoznam
  end

  # Zoradí zásielky podľa stavu a priority
  def zobrazit_zoznam
    @zoznam.includes(:order, :trasa_kuriera).order(:stav_pridelenia, :priorita)
  end

  def cakajuce
    @zoznam.where(stav_pridelenia: 0).includes(:order)
  end

  def priradene
    @zoznam.where(stav_pridelenia: 1).includes(:order, :trasa_kuriera)
  end

  def dorucene
    @zoznam.where(stav_pridelenia: 2).includes(:order)
  end

  def podla_priority
    @zoznam.order(:priorita, :casove_obmedzenie)
  end

  # Súhrnné štatistiky zásielok
  def statistiky
    {
      celkovo:   @zoznam.count,
      cakajuce:  cakajuce.count,
      priradene: priradene.count,
      dorucene:  dorucene.count
    }
  end
end
