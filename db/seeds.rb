# Naseje databázu počiatočnými dátami pre demo PSI Logistický Dispečing

puts "Mažem existujúce dáta…"
Order.destroy_all
Courier.destroy_all
User.destroy_all

puts "Vytváram dispečerov…"
User.create!(meno: "Admin Dispečer",  email: "admin@psi.sk", password: "admin123", rola: "dispecer")
User.create!(meno: "Mária Dispečerka", email: "maria@psi.sk", password: "maria123", rola: "dispecer")

puts "Vytváram kuriérov…"
kurieri = [
  { meno: "Michal Kováč",   kurier_id: "K-2049", typ_vozidla: "dodavka", spz: "BA-123KM", max_balikov: 10, stav: "aktivny",       lokalita: "Bratislava — Staré Mesto" },
  { meno: "Anna Malá",      kurier_id: "K-3011", typ_vozidla: "osobne",  spz: "BA-456PM", max_balikov: 12, stav: "prestavka",     lokalita: "Petržalka" },
  { meno: "Peter Novák",    kurier_id: "K-1092", typ_vozidla: "osobne",  spz: "TT-789NV", max_balikov: 15, stav: "plne_vytazeny", lokalita: "Trnava región" },
  { meno: "Jana Smreková",  kurier_id: "K-2088", typ_vozidla: "dodavka", spz: "BA-321JS", max_balikov: 10, stav: "caka",          lokalita: "Sklad B1" },
  { meno: "Marek Lisický",  kurier_id: "K-8829", typ_vozidla: "kamion",  spz: "ZA-111ML", max_balikov: 20, stav: "aktivny",       lokalita: "Žilina — Centrum" }
].map { |attrs| Courier.create!(attrs) }

puts "Vytváram objednávky…"
Order.create!(
  order_id: "ORD-8829-XQ", access_password: "tajne123",
  stav: "na_ceste",
  miesto_vyzdvihnutia: "Sklad Ivanka pri Dunaji",
  miesto_dorucenia: "Bratislava obvod 04, Snakov 6767",
  velkost: "L", vaha_kg: 14.2,
  polozky: "Architektonický rysovací stôl (Model X-200, Slate Finish); Priemyselná stolná lampa (Matte Black 4000K LED)",
  specialne_pokyny: "Mám tu psa Dana, zazvoňte",
  planovany_datum: Time.zone.local(2026, 5, 1, 14, 0),
  casove_okno: "14:00 - 16:30",
  courier: kurieri[0]
)

Order.create!(
  order_id: "ORD-9921-X", access_password: "balik456",
  stav: "priradene",
  miesto_vyzdvihnutia: "Pošta Snakov", miesto_dorucenia: "Snakov 6767",
  velkost: "M", vaha_kg: 4.8,
  planovany_datum: Time.zone.local(2026, 5, 2, 10, 0),
  casove_okno: "10:00 - 12:00",
  courier: kurieri[1]
)

Order.create!(
  order_id: "ORD-7721-B", access_password: "rychlo789",
  stav: "priradene",
  miesto_vyzdvihnutia: "Sklad B1", miesto_dorucenia: "Nitra Chrenová",
  velkost: "S", priorita: "Štandard", vaha_kg: 1.2,
  planovany_datum: Time.zone.local(2026, 5, 3, 8, 30),
  casove_okno: "08:30 - 10:30",
  courier: kurieri[2]
)

Order.create!(
  order_id: "ORD-772", access_password: "expres1",
  stav: "nepridelene",
  miesto_dorucenia: "Bratislava - Staré Mesto",
  velkost: "XL", priorita: "ASAP", vaha_kg: 22.0,
  planovany_datum: Time.zone.local(2026, 5, 1, 13, 0),
  casove_okno: "13:00 - 15:00"
)

Order.create!(
  order_id: "ORD-773", access_password: "krehky2",
  stav: "nepridelene",
  miesto_dorucenia: "Trnava - Centrum",
  velkost: "M", priorita: "Krehký tovar", vaha_kg: 3.5,
  planovany_datum: Time.zone.local(2026, 5, 1, 15, 0),
  casove_okno: "15:00 - 17:00"
)

Order.create!(
  order_id: "ORD-775", access_password: "balik3",
  stav: "nepridelene",
  miesto_dorucenia: "Nitra - Chrenová",
  velkost: "L", vaha_kg: 8.0,
  planovany_datum: Time.zone.local(2026, 5, 2, 9, 0),
  casove_okno: "09:00 - 11:00"
)

puts "─" * 60
puts "Hotovo!"
puts "  • #{User.count} dispečerov, #{Courier.count} kuriérov, #{Order.count} objednávok"
puts ""
puts "PRIHLASOVACIE ÚDAJE:"
puts "  Dispečer:   admin@psi.sk / admin123"
puts "  Dispečer 2: maria@psi.sk / maria123"
puts ""
puts "ZÁKAZNÍCKY PRÍSTUP K OBJEDNÁVKE (na /sledovanie):"
Order.order(:order_id).each do |o|
  puts "  • #{o.order_id.ljust(15)} heslo: #{o.access_password}"
end
puts "─" * 60
