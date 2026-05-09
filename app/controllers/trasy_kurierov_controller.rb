class TrasyKurierovController < ApplicationController
  before_action :require_dispatcher

  def show
    @trasa   = TrasaKuriera.includes(:courier, :lokality, :zasielky).find(params[:id])
    @courier = @trasa.courier
  end

  def create
    courier = Courier.find(params[:courier_id])
    @trasa  = courier.trasy_kurierov.build(trasa_params)
    if @trasa.save
      @trasa.aktualizuj_cas!
      @trasa.aktualizuj_dlzku!
      redirect_to flotila_path(courier), notice: "Trasa bola vytvorená."
    else
      redirect_back fallback_location: flotila_index_path, alert: "Chyba pri vytváraní trasy."
    end
  end

  def update
    @trasa = TrasaKuriera.find(params[:id])
    if @trasa.update(trasa_params)
      @trasa.aktualizuj_cas!
      redirect_to flotila_path(@trasa.courier), notice: "Trasa aktualizovaná."
    else
      render :show, status: :unprocessable_entity
    end
  end

  def optimalizovat
    @trasa = TrasaKuriera.find(params[:id])
    @trasa.aktualizuj_cas!
    @trasa.aktualizuj_dlzku!
    redirect_back fallback_location: flotila_path(@trasa.courier),
                  notice: "Trasa optimalizovaná. Odhadovaný čas: #{@trasa.odhadovany_cas} min."
  end

  private

  def trasa_params
    params.require(:trasa_kuriera).permit(:typ_terenu, :dlzka, :odhadovany_cas)
  end
end
