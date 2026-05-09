# encoding: utf-8
# UC03: správa flotily — kurieri, ich stav, poloha a trasy
class FlotilaController < ApplicationController
  before_action :require_dispatcher
  before_action :nacitat_kuriera, only: %i[show edit update destroy
                                           nastavit_stav update_lokalita
                                           trasa notifikacie_kuriera]

  def index
    @kurieri        = Courier.order(:meno)
    @vybrany_kurier = @kurieri.first
  end

  # Detail kuriéra — trasa, notifikácie, denný report
  def show
    @kurieri        = Courier.order(:meno)
    @vybrany_kurier = @courier
    @aktualna_trasa = @courier.aktualna_trasa
    @notifikacie    = @courier.notifikacie.order(created_at: :desc).limit(5)
    @report_dnes    = @courier.reporty.where(za_datum: Date.current).first
    render :index
  end

  def new
    @courier = Courier.new(stav: "aktivny", typ_vozidla: "dodavka", max_balikov: 10)
  end

  # Vytvorí kuriéra s automaticky generovaným ID
  def create
    @courier = Courier.new(courier_params)
    @courier.kurier_id = "K-#{rand(1000..9999)}" if @courier.kurier_id.blank?
    if @courier.save
      redirect_to flotila_index_path, notice: "Kurier #{@courier.meno} bol pridany."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @courier.update(courier_params)
      redirect_to flotila_index_path, notice: "Kurier #{@courier.meno} bol aktualizovany."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @courier.destroy
    redirect_to flotila_index_path, notice: "Kurier bol odstraneny."
  end

  # Zmení stav kuriéra, pri prestávke pošle notifikáciu
  def nastavit_stav
    @courier.update(stav: params[:stav])
    if params[:stav] == "prestavka"
      Notifikacia.create!(
        typ: :upozornenie,
        sprava: "Kurier #{@courier.meno} je na prestavke.",
        courier: @courier
      )
    end
    redirect_to flotila_index_path, notice: "Stav nastaveny na: #{@courier.stav_label}"
  end

  # Aktualizuje GPS polohu kuriéra
  def update_lokalita
    @courier.update(lokalita: params[:lokalita],
                    gps_lat: params[:gps_lat], gps_lng: params[:gps_lng])
    redirect_to flotila_index_path, notice: "Lokalita aktualizovana."
  end

  def trasa
    @trasa = @courier.aktualna_trasa || TrasaKuriera.new(courier: @courier, typ_terenu: "sucho")
  end

  def notifikacie_kuriera
    @notifikacie = @courier.notifikacie.order(created_at: :desc).limit(20)
  end

  private

  def nacitat_kuriera
    @courier = Courier.find(params[:id])
  end

  def courier_params
    params.require(:courier).permit(:meno, :kurier_id, :typ_vozidla, :spz,
                                    :max_balikov, :stav, :lokalita, :gps_lat, :gps_lng)
  end
end
