# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.1].define(version: 2026_02_00_000007) do

  # ─── Pôvodné tabuľky ────────────────────────────────────────────────────
  create_table "couriers", force: :cascade do |t|
    t.string  "meno",        null: false
    t.string  "kurier_id",   null: false
    t.string  "typ_vozidla", default: "dodavka"
    t.string  "spz"
    t.integer "max_balikov", default: 10
    t.string  "stav",        default: "aktivny"
    t.string  "lokalita",    default: "Sklad"
    t.float   "gps_lat"
    t.float   "gps_lng"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["kurier_id"], name: "index_couriers_on_kurier_id", unique: true
  end

  create_table "orders", force: :cascade do |t|
    t.string  "order_id",            null: false
    t.string  "stav",                default: "nepridelene"
    t.string  "miesto_vyzdvihnutia"
    t.string  "miesto_dorucenia"
    t.string  "priorita"
    t.string  "velkost",             default: "M"
    t.float   "vaha_kg"
    t.text    "polozky"
    t.text    "specialne_pokyny"
    t.datetime "planovany_datum"
    t.string  "casove_okno"
    t.integer "courier_id"
    t.string  "access_password"
    t.datetime "created_at",         null: false
    t.datetime "updated_at",         null: false
    t.index ["courier_id"], name: "index_orders_on_courier_id"
    t.index ["order_id"],   name: "index_orders_on_order_id",   unique: true
    t.index ["stav"],       name: "index_orders_on_stav"
  end

  create_table "users", force: :cascade do |t|
    t.string  "email",           null: false
    t.string  "password_digest", null: false
    t.string  "meno",            null: false
    t.string  "rola",            default: "dispecer"
    t.datetime "created_at",     null: false
    t.datetime "updated_at",     null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  # ─── Infrastruktura::Mapa ────────────────────────────────────────────────
  create_table "mapy", force: :cascade do |t|
    t.float   "zobrazena_poloha_lat",  default: 48.1486
    t.float   "zobrazena_poloha_lng",  default: 17.1077
    t.boolean "je_dostupny_signal",    default: true
    t.integer "courier_id"
    t.datetime "created_at",           null: false
    t.datetime "updated_at",           null: false
    t.index ["courier_id"], name: "index_mapy_on_courier_id"
  end

  # ─── Logistika::TrasakKuriera ────────────────────────────────────────────
  create_table "trasy_kurierov", force: :cascade do |t|
    t.string  "typ_terenu",     default: "sucho"
    t.integer "dlzka",          default: 0
    t.integer "odhadovany_cas", default: 0
    t.integer "courier_id",     null: false
    t.datetime "created_at",    null: false
    t.datetime "updated_at",    null: false
    t.index ["courier_id"], name: "index_trasy_kurierov_on_courier_id"
  end

  # ─── Infrastruktura::Lokalita ────────────────────────────────────────────
  create_table "lokality", force: :cascade do |t|
    t.float   "latitude",             default: 48.1486, null: false
    t.float   "longitude",            default: 17.1077, null: false
    t.integer "poradie_v_doruceni",   default: 0
    t.integer "cas_prichodu"
    t.string  "nazov"
    t.integer "trasa_kuriera_id"
    t.datetime "created_at",          null: false
    t.datetime "updated_at",          null: false
    t.index ["trasa_kuriera_id"], name: "index_lokality_on_trasa_kuriera_id"
  end

  # ─── Objednavka::Platba ──────────────────────────────────────────────────
  create_table "platby", force: :cascade do |t|
    t.decimal "suma",           precision: 10, scale: 2, default: "0.0", null: false
    t.integer "stav",           default: 0
    t.string  "metoda"
    t.string  "posledne_styri"
    t.integer "order_id",       null: false
    t.datetime "created_at",   null: false
    t.datetime "updated_at",   null: false
    t.index ["order_id"], name: "index_platby_on_order_id"
  end

  # ─── Logistika::Notifikacia ──────────────────────────────────────────────
  create_table "notifikacie", force: :cascade do |t|
    t.integer  "typ",       default: 0
    t.text     "sprava",    null: false
    t.boolean  "precitana", default: false
    t.integer  "courier_id"
    t.integer  "order_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["courier_id"], name: "index_notifikacie_on_courier_id"
    t.index ["order_id"],   name: "index_notifikacie_on_order_id"
  end

  # ─── Logistika::Zasielka ─────────────────────────────────────────────────
  create_table "zasielky", force: :cascade do |t|
    t.integer "priorita",           default: 0
    t.integer "casove_obmedzenie",  default: 0
    t.integer "stav_pridelenia",    default: 0
    t.decimal "vaha",               precision: 8, scale: 2, default: "0.0"
    t.integer "order_id",           null: false
    t.integer "trasa_kuriera_id"
    t.datetime "created_at",        null: false
    t.datetime "updated_at",        null: false
    t.index ["order_id"],         name: "index_zasielky_on_order_id"
    t.index ["trasa_kuriera_id"], name: "index_zasielky_on_trasa_kuriera_id"
  end

  # ─── Infrastruktura::Report ──────────────────────────────────────────────
  create_table "reporty", force: :cascade do |t|
    t.integer "pocet_dorucenych",   default: 0
    t.integer "pocet_nedorucenych", default: 0
    t.integer "meskania",           default: 0
    t.date    "za_datum"
    t.integer "courier_id"
    t.datetime "created_at",        null: false
    t.datetime "updated_at",        null: false
    t.index ["courier_id"], name: "index_reporty_on_courier_id"
    t.index ["za_datum"],   name: "index_reporty_on_za_datum"
  end

  # ─── Foreign keys ────────────────────────────────────────────────────────
  add_foreign_key "orders",          "couriers"
  add_foreign_key "mapy",            "couriers"
  add_foreign_key "trasy_kurierov",  "couriers"
  add_foreign_key "lokality",        "trasy_kurierov"
  add_foreign_key "platby",          "orders"
  add_foreign_key "notifikacie",     "couriers"
  add_foreign_key "notifikacie",     "orders"
  add_foreign_key "zasielky",        "orders"
  add_foreign_key "zasielky",        "trasy_kurierov"
  add_foreign_key "reporty",         "couriers"
end
