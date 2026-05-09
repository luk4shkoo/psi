# encoding: utf-8
# Spravuje CRUD objednávok + UC01 (zmena doručenia) a pristup zákazníka
class ObjednavkyController < ApplicationController
  before_action :require_dispatcher, except: %i[pristup]
  before_action :nacitat_objednavku, only: %i[show edit update destroy
                                              priradit_kuriera odobratie_kuriera
                                              oznacit_dorucene zmenit_dorucenie
                                              platba zaplatit]

  def index
    @zoznam_objednavok = ZoznamObjednavok.new
    @objednavky = @zoznam_objednavok.zobrazit_zoznam
  end

  def show
    @volni_kurieri = Courier.volni
    @notifikacie   = @objednavka.notifikacie.order(created_at: :desc).limit(5)
    @platba        = @objednavka.platba
    @zasielka      = @objednavka.zasielka
  end

  def new
    @objednavka = Order.new(stav: "nepridelene", planovany_datum: 1.day.from_now, velkost: "M")
  end

  # Vytvorí objednávku a automaticky aj zásielku
  def create
    @objednavka = Order.new(order_params)
    @objednavka.order_id = "ORD-#{SecureRandom.hex(3).upcase}" if @objednavka.order_id.blank?
    if @objednavka.save
      Zasielka.create!(
        order: @objednavka,
        vaha: @objednavka.vaha_kg || 0,
        priorita: Order::PRIORITY.index(@objednavka.priorita) || 0,
        stav_pridelenia: 0
      )
      redirect_to objednavky_path, notice: "Objednavka #{@objednavka.order_id} bola vytvorena."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @objednavka.update(order_params)
      redirect_to objednavka_path(@objednavka), notice: "Objednavka aktualizovana."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @objednavka.destroy
    redirect_to objednavky_path, notice: "Objednavka bola odstranena."
  end

  # Priradí kuriéra k objednávke
  def priradit_kuriera
    courier = Courier.find(params[:courier_id])
    @objednavka.priradit!(courier)
    redirect_back fallback_location: planovanie_path,
                  notice: "Kurier #{courier.meno} bol priradeny k #{@objednavka.order_id}."
  end

  def odobratie_kuriera
    @objednavka.odobratie_kuriera!
    redirect_back fallback_location: objednavky_path,
                  notice: "Kurier bol odobraty z objednavky."
  end

  # Označí objednávku za doručenú a aktualizuje aj zásielku
  def oznacit_dorucene
    @objednavka.oznacit_dorucene!
    @objednavka.zasielka&.aktualizuj_stav_pridelenia!(2)
    redirect_to objednavka_path(@objednavka), notice: "Objednavka oznacena ako dorucena."
  end

  # UC01: dispečer mení miesto/dátum/čas doručenia
  def zmenit_dorucenie
    if @objednavka.update(zmena_params)
      @objednavka.zmenit_udaje_dorucenia!(
        nove_miesto:      params[:order][:miesto_dorucenia],
        novy_datum:       params[:order][:planovany_datum],
        nove_casove_okno: params[:order][:casove_okno]
      )
      redirect_to objednavka_path(@objednavka),
                  notice: "Udaje dorucenia boli zmenene. Kurier bol upozorneny."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # Prihlásenie zákazníka cez ID objednávky + heslo
  def pristup
    return unless request.post?
    order_id = params[:id_objednavky].to_s.strip
    heslo    = params[:heslo].to_s.strip
    objednavka = Order.find_by(order_id: order_id)
    if objednavka && objednavka.access_password == heslo
      session[:customer_order_id] = objednavka.id
      redirect_to sledovanie_show_path, notice: "Prihlásenie úspešné."
    else
      flash.now[:alert] = "Nesprávne ID objednávky alebo heslo."
      render :pristup, status: :unprocessable_entity
    end
  end

  # UC01: zobrazenie formulára pre doplatok za zmenu doručenia
  def platba
    @platba = @objednavka.platba || @objednavka.build_platba(
      suma: 0, metoda: "visa", stav: 0
    )
  end

  # Spracuje platbu za zmenu doručenia
  def zaplatit
    suma   = params[:suma].to_f
    metoda = params[:metoda] || "visa"

    platba = @objednavka.platba || Platba.new(order: @objednavka)
    platba.assign_attributes(
      suma: suma, metoda: metoda, stav: :zaplatene,
      posledne_styri: params[:posledne_styri]
    )
    if platba.save
      redirect_to objednavka_path(@objednavka),
                  notice: "Platba EUR #{format('%.2f', suma)} bola uspesne spracovana."
    else
      redirect_to platba_objednavka_path(@objednavka), alert: "Chyba pri spracovani platby."
    end
  end

  private

  def nacitat_objednavku
    @objednavka = Order.find_by(id: params[:id]) || Order.find_by!(order_id: params[:id])
  end

  def order_params
    params.require(:order).permit(
      :order_id, :stav, :miesto_vyzdvihnutia, :miesto_dorucenia,
      :priorita, :velkost, :vaha_kg, :polozky, :specialne_pokyny,
      :planovany_datum, :casove_okno, :courier_id, :access_password
    )
  end

  def zmena_params
    params.require(:order).permit(
      :miesto_dorucenia, :planovany_datum, :casove_okno, :specialne_pokyny
    )
  end
end
