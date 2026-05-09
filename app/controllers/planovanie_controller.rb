# encoding: utf-8
# UC03: dispečer plánuje rozvoz — nepridelené objednávky, voľní kurieri
class PlanovanieController < ApplicationController
  before_action :require_dispatcher

  def index
    @zoznam_zasielok = ZoznamZasielok.new
    @nepridelene    = Order.nepridelene.order(:planovany_datum)
    @volni_kurieri  = Courier.volni.order(:meno)
    @volne_vozidla  = Vozidlo.volne
    @vsetky_kurieri = Courier.order(:meno)

    @stats = {
      nepridelene_count:  @nepridelene.count,
      aktivnych_kurierov: Courier.aktivni.count,
      kapacita_pct:       vypocitaj_kapacitu
    }

    # Ukážková optimalizácia trasy (statické dáta pre demonštráciu)
    @optimalizacia = {
      sklad:       "Ivanka pri Dunaji",
      ciel:        @nepridelene.first&.miesto_dorucenia || "—",
      vzdialenost: "18.4 km",
      usetrenych:  "12% paliva"
    }
  end

  private

  # Celková vyťaženosť flotily v percentách
  def vypocitaj_kapacitu
    suma_max = Courier.sum(:max_balikov)
    return 0 if suma_max.zero?
    (Order.aktivne.where.not(courier_id: nil).count.to_f / suma_max * 100).round
  end
end
