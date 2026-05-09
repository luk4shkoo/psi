# Správa notifikácií — zobrazenie a označovanie ako prečítané
class NotifikacieController < ApplicationController
  before_action :require_dispatcher

  def index
    @notifikacie = Notifikacia.order(created_at: :desc).limit(50)
    @neprecitane_count = Notifikacia.neprecitane.count
  end

  # Označí jednu notifikáciu ako prečítanú
  def oznacit_precitanu
    n = Notifikacia.find(params[:id])
    n.update!(precitana: true)
    redirect_back fallback_location: notifikacie_path, notice: "Notifikácia označená ako prečítaná."
  end

  # Označí všetky nepročítané notifikácie naraz
  def oznacit_vsetky_precitane
    Notifikacia.neprecitane.update_all(precitana: true)
    redirect_back fallback_location: notifikacie_path, notice: "Všetky notifikácie označené ako prečítané."
  end
end
