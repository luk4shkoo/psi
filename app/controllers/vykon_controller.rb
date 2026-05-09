# UC03: prehľad výkonu kuriérov — bonusy, úspešnosť, rebríček
class VykonController < ApplicationController
  before_action :require_dispatcher

  def index
    # Celkové odmeny za mesiac (ukážkové dáta)
    @celkove_odmeny = {
      mesiac: I18n.l(Date.current, format: "%B %Y"),
      suma_eur: "14 280,50",
      priemerny_bonus: "420,00 € / kuriér"
    }

    @vcasnost = { vcas_pct: 94.2, oneskorenie_pct: 5.8 }

    # Karty top 3 kuriérov s bonusmi a hodnotením
    @karty_kurierov = Courier.limit(3).map.with_index do |k, i|
      {
        iniciale: k.meno.split.map { |s| s[0] }.join.upcase[0..1],
        meno: k.meno,
        id: k.kurier_id,
        bonus: ["+580,20 €", "+410,50 €", "+385,00 €"][i] || "+200,00 €",
        dorucene: ["99.2%", "98.5%", "97.1%"][i] || "95.0%",
        teren: ["Horské oblasti (A+)", "Mestská doprava (B)", "Kopcovitý terén (A)"][i] || "Mestská (B)",
        hodnotenie: 5 - (i / 2)
      }
    end

    # Rebríček kuriérov podľa skóre
    @rebricek = @karty_kurierov.each_with_index.map do |k, i|
      { poradie: format("%02d", i + 1), iniciale: k[:iniciale], meno: k[:meno],
        skore: ["98.8", "95.4", "94.2"][i] || "90.0",
        dorucenia: ["1 240", "1 180", "1 095"][i] || "900" }
    end
  end
end
