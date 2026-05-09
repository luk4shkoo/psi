# encoding: utf-8
# Servisná trieda — správa a filtrovanie zoznamu objednávok
class ZoznamObjednavok
  attr_reader :zoznam

  def initialize(zoznam = Order.all)
    @zoznam = zoznam
  end

  # Vráti objednávky zoradené podľa dátumu (s kuriérom)
  def zobrazit_zoznam
    @zoznam.includes(:courier).order(planovany_datum: :desc)
  end

  # Prefiltruje zoznam podľa stavu
  def aktualizovat_zoznam(filter: nil)
    @zoznam = case filter
              when :aktivne     then Order.aktivne
              when :nepridelene then Order.nepridelene
              when :dorucene    then Order.ukoncene
              else Order.all
              end
    self
  end

  # Hľadá objednávku podľa order_id alebo DB id
  def najdi_objednavku(identifikator)
    Order.find_by(order_id: identifikator) ||
      Order.find_by(id: identifikator)
  end

  # Súhrnné štatistiky objednávok
  def statistiky
    {
      celkovo:     @zoznam.count,
      aktivne:     Order.aktivne.count,
      nepridelene: Order.nepridelene.count,
      dorucene:    Order.ukoncene.count
    }
  end
end
