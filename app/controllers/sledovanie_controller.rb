# encoding: utf-8
# UC02: zákazník sleduje polohu kuriéra a mení údaje doručenia
class SledovanieController < ApplicationController
  before_action :require_customer_access, only: %i[show update problem odhlasit_objednavku]

  # Ak je zákazník prihlásený, presmeruje priamo na detail
  def new
    redirect_to sledovanie_show_path if customer_order
  end

  # Prihlásenie zákazníka cez order_id + heslo
  def create
    order = Order.find_by(order_id: params[:order_id].to_s.strip)
    if order && order.access_password.present? && order.access_password == params[:password]
      session[:customer_order_id] = order.id
      redirect_to sledovanie_show_path, notice: "Vitajte! Vidite detail svojej objednavky."
    else
      flash.now[:alert] = "Neplatne ID objednavky alebo heslo."
      @order_id = params[:order_id]
      render :new, status: :unauthorized
    end
  end

  # UC02: detail objednávky + GPS poloha kuriéra + poradie v trase
  def show
    @objednavka = customer_order
    @kurier      = @objednavka.courier
    @notifikacie = @objednavka.notifikacie.order(created_at: :desc).limit(3)

    if @kurier
      @gps_lat  = @kurier.gps_lat  || 48.1486
      @gps_lng  = @kurier.gps_lng  || 17.1077
      @lokalita = @kurier.lokalita || "Neznama lokalita"
      @trasa    = @kurier.aktualna_trasa
    end

    # Poradie zákazníka v trase kuriéra
    if @kurier
      orders_v_trase     = @kurier.orders.where(stav: %w[priradene na_ceste]).order(:planovany_datum)
      @poradie_v_trase   = orders_v_trase.index(@objednavka).to_i + 1
      @celkovy_pocet     = orders_v_trase.count
    end
  end

  # UC01: zákazník mení údaje doručenia
  def update
    if customer_order.update(customer_params)
      customer_order.zmenit_udaje_dorucenia!(
        nove_miesto:      customer_params[:miesto_dorucenia],
        novy_datum:       customer_params[:planovany_datum],
        nove_casove_okno: customer_params[:casove_okno]
      )
      redirect_to sledovanie_show_path, notice: "Udaje dorucenia boli aktualizovane. Kurier bol upozorneny."
    else
      @objednavka = customer_order
      render :show, status: :unprocessable_entity
    end
  end

  # Nahlási problém s objednávkou dispečerovi
  def problem
    customer_order.update(stav: "problem")
    Notifikacia.create!(
      typ: :chyba,
      sprava: "Zakaznik nahlasil problem s objednavkou #{customer_order.order_id}.",
      order: customer_order,
      courier: customer_order.courier
    )
    redirect_to sledovanie_show_path, notice: "Problem bol nahlaseny. Dispecer vas bude kontaktovat."
  end

  # Odhlási zákazníka zo sledovania
  def odhlasit_objednavku
    session.delete(:customer_order_id)
    redirect_to root_path, notice: "Boli ste odhlaseni z objednavky."
  end

  private

  def customer_params
    params.require(:order).permit(:miesto_dorucenia, :specialne_pokyny, :casove_okno, :planovany_datum)
  end
end
