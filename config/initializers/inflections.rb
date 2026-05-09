ActiveSupport::Inflector.inflections(:en) do |inflect|
  # Slovenské názvy resources potrebujú vlastné pravidlá:
  inflect.irregular "objednavka", "objednavky"
  inflect.irregular "notifikacia", "notifikacie"
  inflect.uncountable %w[flotila vykon prehlad planovanie]
end
