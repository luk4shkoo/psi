# UC03: generovanie reportov výkonu kuriérov
class ReportyController < ApplicationController
  before_action :require_dispatcher

  def index
    @reporty = Report.includes(:courier).order(za_datum: :desc).limit(20)
  end

  def show
    @report = Report.find(params[:id])
  end

  # Vygeneruje report pre jedného alebo všetkých kuriérov za daný deň
  def generovat
    datum  = params[:datum].present? ? Date.parse(params[:datum]) : Date.current
    kurier = params[:courier_id].present? ? Courier.find(params[:courier_id]) : nil

    if kurier
      report = Report.find_or_initialize_by(courier: kurier, za_datum: datum)
      report.generovat!
      redirect_to reporty_index_path, notice: "Report pre #{kurier.meno} bol vygenerovaný."
    else
      Courier.all.each do |k|
        r = Report.find_or_initialize_by(courier: k, za_datum: datum)
        r.generovat!
      end
      redirect_to reporty_index_path, notice: "Reporty pre všetkých kuriérov boli vygenerované."
    end
  end
end
