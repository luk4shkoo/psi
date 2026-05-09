class PrehladController < ApplicationController
  before_action :require_dispatcher

  def index
    @stats = {
      nedorucenych:        Order.aktivne.count,
      aktivnych_kurierov:  Courier.aktivni.count,
      vozidla_v_servise:   3,
      kapacita_percent:    vypocitat_kapacitu
    }

    @akutne_terminy = Order.aktivne.order(:planovany_datum).limit(3)
    @aktivny_kurier = Courier.aktivni.first
  end

  private

  def vypocitat_kapacitu
    suma_max = Courier.sum(:max_balikov)
    return 0 if suma_max.zero?
    (Order.aktivne.where.not(courier_id: nil).count.to_f / suma_max * 100).round
  end
end
