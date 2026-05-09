# PSI · Logistický Dispečing — Ruby on Rails

Webová aplikácia postavená podľa Figma dizajnu **PSI** — kompletný systém pre logistiku s **dvomi rolami**:

* **Dispečer** (zamestnanec) — plný prístup ku všetkým pohľadom a CRUD operáciám
* **Zákazník** (bežný používateľ) — môže si len sledovať vlastnú objednávku po zadaní ID + hesla

## Funkcionalita

### Pre dispečerov (po prihlásení na `/login`)
* Dashboard s prehľadom aktívnych objednávok, kuriérov, kapacity
* Plánovanie — priraďovanie kuriérov k nepridelelným objednávkam
* Flotila — CRUD kuriérov, zmena stavu, polohy
* Objednávky — CRUD všetkých objednávok
* Výkonnostná analytika

### Pre zákazníkov (na `/sledovanie`)
* Po zadaní ID objednávky + hesla — detail vlastnej zásielky
* Aktuálna poloha kuriéra
* Stav doručenia
* Možnosť upraviť údaje doručenia (miesto, časové okno, špec. pokyny)
* Nahlásiť problém



### Verejné (bez prihlásenia)
| URL              | Popis                                     |
|------------------|-------------------------------------------|
| `/`              | Domov — landing page                      |
| `/sledovanie`    | Prístup k objednávke (ID + heslo)         |
| `/login`         | Prihlásenie dispečera                     |
| `/o-nas`         | O nás                                     |
| `/sluzby`        | Služby                                    |
| `/kontakt`       | Kontakt                                   |

### Po prihlásení dispečera
| URL                      | Popis                                |
|--------------------------|--------------------------------------|
| `/prehlad`               | Dashboard                            |
| `/planovanie`            | Priraďovanie kuriérov                |
| `/flotila`               | Flotila a kuriéri                    |
| `/flotila/new`           | Pridať kuriéra                       |
| `/flotila/:id/edit`      | Upraviť kuriéra                      |
| `/vykon`                 | Výkon                                |
| `/objednavky`            | Všetky objednávky                    |
| `/objednavky/new`        | Vytvoriť objednávku                  |
| `/objednavky/:id`        | Detail + priradenie kuriéra          |
| `/objednavky/:id/edit`   | Upraviť                              |

### Po prihlásení zákazníka k objednávke
| URL                      | Popis                                |
|--------------------------|--------------------------------------|
| `/sledovanie/zasielka`   | Detail vlastnej objednávky           |

## Spustenie (Windows)

```cmd
cd "je uložený súbor"

REM 1) Inštalácia Rails (ak nemáte nainštalované)
gem install rails -v "~> 7.1.0"

REM 2) Inštalácia závislostí
bundle install

REM 3) Vytvoriť databázu, migrácie a demo dáta
ruby bin\rails db:create
ruby bin\rails db:migrate
ruby bin\rails db:seed

REM 4) Spustiť server
ruby bin\rails server
```

Aplikácia beží na **http://localhost:3000**.

> Ak `bin\rails server` nefunguje, použite `ruby bin\rails server` 

### Spustenie (macOS / Linux)

```bash
cd stranka
bundle install
bin/rails db:create db:migrate db:seed
bin/rails server
```

## Demo prihlasovacie údaje

### Dispečer (`/login`)
* `admin@psi.sk` / `admin123`
* `maria@psi.sk` / `maria123`

### Zákaznícky prístup k objednávke (`/sledovanie`)
* `ORD-8829-XQ` / `tajne123`  (priradená — môžete vidieť polohu kuriéra)
* `ORD-9921-X`  / `balik456`
* `ORD-7721-B`  / `rychlo789`
* `ORD-772`, `ORD-773`, `ORD-775` — nepridelené (zákazník vidí, že kuriér zatiaľ nie je priradený)

## Modely

```
User
  ├── meno, email, password_digest (has_secure_password)
  └── rola: dispecer

Courier
  ├── meno, kurier_id, typ_vozidla, spz, max_balikov
  ├── stav: aktivny | prestavka | plne_vytazeny | caka
  ├── lokalita, gps_lat, gps_lng
  └── has_many :orders

Order
  ├── order_id, access_password (zakaznicky pristup)
  ├── miesto_vyzdvihnutia, miesto_dorucenia
  ├── stav: nepridelene | priradene | na_ceste | dorucene | problem
  ├── velkost: S | M | L | XL
  ├── priorita: ASAP | Krehký tovar | Štandard
  ├── vaha_kg, polozky, specialne_pokyny, planovany_datum, casove_okno
  └── belongs_to :courier (optional)
```

## Bezpečnosť

* Dispečerské stránky sú chránené `before_action :require_dispatcher`
* Zákaznícke stránky sú chránené `before_action :require_customer_access`
* Heslá dispečerov sú hashované cez `bcrypt`
* Zákaznícke heslá k objednávke sú zatiaľ plain-text (demo) — pre produkciu treba pridať hashing aj na `Order#access_password`

