# encoding: utf-8
Rails.application.routes.draw do
  root "home#index"
  get "o-nas",   to: "pages#o_nas",   as: :o_nas
  get "sluzby",  to: "pages#sluzby",  as: :sluzby
  get "kontakt", to: "pages#kontakt", as: :kontakt

  # Scenar 2: Zakaznik sleduje polohu kuriera
  get    "sledovanie",          to: "sledovanie#new",                 as: :sledovanie
  post   "sledovanie",          to: "sledovanie#create"
  get    "sledovanie/zasielka", to: "sledovanie#show",                as: :sledovanie_show
  patch  "sledovanie/zasielka", to: "sledovanie#update"
  post   "sledovanie/problem",  to: "sledovanie#problem",             as: :sledovanie_problem
  delete "sledovanie",          to: "sledovanie#odhlasit_objednavku", as: :odhlasit_zasielku

  # Autentifikacia dispecera
  get    "login",  to: "sessions#new",     as: :login
  post   "login",  to: "sessions#create"
  delete "logout", to: "sessions#destroy", as: :logout

  # Dispecer: Hlavne sekcie
  get "prehlad",    to: "prehlad#index",    as: :prehlad
  get "planovanie", to: "planovanie#index", as: :planovanie
  get "vykon",      to: "vykon#index",      as: :vykon

  # Scenar 3: Flotila a kurieri
  resources :flotila, controller: "flotila" do
    member do
      patch :nastavit_stav
      patch :update_lokalita
      get   :trasa
      get   :notifikacie_kuriera
    end
  end

  # Notifikacie
  resources :notifikacie, only: %i[index show] do
    member do
      patch :oznacit_precitanu, as: ""
    end
    collection do
      patch :oznacit_vsetky_precitane
    end
  end
  patch "notifikacie/:id/oznacit_precitanu", to: "notifikacie#oznacit_precitanu", as: :oznacit_precitanu_notifikaciu

  # Scenar 1 + Scenar 3: Objednavky
  resources :objednavky do
    member do
      patch :priradit_kuriera
      patch :odobratie_kuriera
      patch :oznacit_dorucene
      patch :zmenit_dorucenie
      get   :platba
      post  :zaplatit
    end
    collection do
      get  :pristup
      post :pristup
    end
  end

  # Reporty vykonu
  resources :reporty, only: %i[index show] do
    collection do
      post :generovat
    end
  end
end
