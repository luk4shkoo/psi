#!/usr/bin/env ruby
# Generuje statické HTML preview súbory aplikácie PSI v adresári preview/.
# Spúšťa sa len pre náhľad; produkčný web beží cez `rails server`.

require 'fileutils'

ROOT = File.dirname(__FILE__)
OUT  = File.join(ROOT, 'preview')
FileUtils.mkdir_p(OUT)
FileUtils.cp_r(File.join(ROOT, 'public', 'stylesheets'), OUT)

NAV = [
  ["Prehľad",     "prehlad.html"],
  ["Plánovanie",  "planovanie.html"],
  ["Flotila",     "flotila.html"],
  ["Výkon",       "vykon.html"],
  ["Objednávky",  "objednavky.html"],
  ["O nás",       "o-nas.html"],
  ["Služby",      "sluzby.html"],
  ["Kontakt",     "kontakt.html"]
]

def layout(title, current, body)
  nav_links = NAV.map { |name, href|
    cls = "psi-nav__link"
    cls += " psi-nav__link--active" if href == current
    %(<a href="#{href}" class="#{cls}">#{name}</a>)
  }.join("\n")

  footer_year = Time.now.year

  <<~HTML
    <!DOCTYPE html>
    <html lang="sk">
    <head>
      <meta charset="utf-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <title>#{title}</title>
      <link rel="stylesheet" href="stylesheets/application.css">
      <link rel="preconnect" href="https://fonts.googleapis.com">
      <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
      <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800;900&display=swap" rel="stylesheet">
    </head>
    <body>
      <header class="psi-header">
        <div class="psi-header__inner">
          <a href="prehlad.html" class="psi-logo">
            <span class="psi-logo__mark">▦</span>
            <span class="psi-logo__text">
              <strong>PSI</strong>
              <span class="psi-logo__sub">Logistický Dispečing</span>
            </span>
          </a>
          <nav class="psi-nav" aria-label="Hlavné menu">
            #{nav_links}
          </nav>
          <div class="psi-header__actions">
            <a href="objednavky_pristup.html" class="btn btn--ghost btn--sm">Prístup k objednávke</a>
            <a href="#" class="btn btn--primary btn--sm">Prihlásiť sa</a>
            <button class="psi-burger" aria-label="Otvoriť menu" onclick="document.body.classList.toggle('nav-open')">☰</button>
          </div>
        </div>
      </header>

      <main class="psi-main">
        #{body}
      </main>

      <footer class="psi-footer">
        <div class="psi-footer__inner">
          <div class="psi-footer__col">
            <strong>PSI Logistický Dispečing</strong>
            <p>Systém v4.2 — riadenie kuriérov, flotily a objednávok v reálnom čase.</p>
          </div>
          <div class="psi-footer__col">
            <h4>Produkt</h4>
            <ul>
              <li><a href="prehlad.html">Prehľad</a></li>
              <li><a href="planovanie.html">Plánovanie</a></li>
              <li><a href="flotila.html">Flotila</a></li>
              <li><a href="vykon.html">Výkon</a></li>
            </ul>
          </div>
          <div class="psi-footer__col">
            <h4>Spoločnosť</h4>
            <ul>
              <li><a href="o-nas.html">O nás</a></li>
              <li><a href="sluzby.html">Služby</a></li>
              <li><a href="kontakt.html">Kontakt</a></li>
            </ul>
          </div>
          <div class="psi-footer__col">
            <h4>Kontakt</h4>
            <ul>
              <li>info@psi-dispecing.sk</li>
              <li>+421 900 000 000</li>
              <li>Bratislava, Slovensko</li>
            </ul>
          </div>
        </div>
        <div class="psi-footer__bottom">© #{footer_year} PSI Logistický Dispečing — všetky práva vyhradené.</div>
      </footer>
    </body>
    </html>
  HTML
end

# ============================================
# DATA
# ============================================
def stav_class(s); { aktivny: "badge badge--green", prestavka: "badge badge--red", plne_vytazeny: "badge badge--green", caka: "badge badge--gray" }[s] || "badge"; end
def stav_label(s); { aktivny: "Aktívny", prestavka: "Prestávka", plne_vytazeny: "Plne vyťažený", caka: "Čaká" }[s] || s.to_s; end
def vozidlo_icon(t); { dodavka: "🚚", osobne: "🚗", kamion: "🚛" }[t] || "📦"; end
def hviezdy(n); "★" * n + "☆" * (5 - n); end

# ============================================
# PAGE: PREHĽAD
# ============================================
def page_prehlad
  stats = { nedorucenych: 45, aktivnych_kurierov: 12, vozidla_v_servise: 3, kapacita_percent: 85 }
  terminy = [
    { id: "8842-X", od: "Bratislava, Staré Mesto",  do: "Express do 14:00", deadline: "12:45" },
    { id: "9012-A", od: "Trnava, Logistický park",  do: "Krehký tovar",     deadline: "15:00" },
    { id: "7721-B", od: "Nitra, Chrenová",          do: "Štandard",         deadline: "16:30" }
  ]
  bars = [40, 55, 35, 70, 50, 65, 80, 85].map { |h| %(<div class="bar" style="height: #{h}%"></div>) }.join

  cards = terminy.each_with_index.map { |t, i|
    %(<div class="order">
        <div class="order__head">
          <div>
            <div class="label" style="margin-bottom: 6px;">0#{i+1} Zásielka ##{t[:id]}</div>
            <div class="order__id">#{t[:do]}</div>
            <div class="order__meta" style="margin-top: 6px;">#{t[:od]}</div>
          </div>
        </div>
        <div style="display:flex; justify-content: space-between; align-items: center; margin-top: 14px;">
          <div>
            <div class="label">Deadline</div>
            <div class="order__time">#{t[:deadline]}</div>
          </div>
          <a href="planovanie.html" class="btn btn--primary btn--sm">Priradiť</a>
        </div>
      </div>)
  }.join

  <<~HTML
    <div class="container">
      <div class="eyebrow">Denný operatívny stav</div>
      <h1 class="hero-title">Stav<br>systému.</h1>
      <p style="max-width: 540px; color: var(--psi-text-mid); margin-bottom: 32px;">
        Aktualizovaný prehľad o 5 minútach. Systém ladí v optimálnom režime.
      </p>

      <div class="grid grid--3" style="margin-bottom: 32px;">
        <div class="stat stat--dark">
          <div><div class="stat__icon">📦</div><div class="stat__label">Nedoručených</div></div>
          <div class="stat__value">#{stats[:nedorucenych]}</div>
        </div>
        <div class="stat">
          <div><div class="stat__icon">🚚</div><div class="stat__label">Aktívnych kuriérov</div></div>
          <div class="stat__value">#{stats[:aktivnych_kurierov]}</div>
        </div>
        <div class="stat stat--dark">
          <div><div class="stat__icon">🔧</div><div class="stat__label">Vozidlá v servise</div></div>
          <div class="stat__value">#{stats[:vozidla_v_servise]}</div>
        </div>
      </div>

      <div class="card capacity-card" style="margin-bottom: 32px;">
        <div style="display:flex; justify-content:space-between; align-items:baseline;">
          <div class="label">Kapacita</div>
          <div style="font-size: 28px; font-weight: 900; color: var(--psi-red);">#{stats[:kapacita_percent]}%</div>
        </div>
        <div class="bars">#{bars}</div>
      </div>

      <div style="display:flex; justify-content: space-between; align-items: center; margin-bottom: 16px;">
        <h2 class="section-title" style="margin:0;">Akútne termíny</h2>
        <span class="badge badge--solid-red">Priorita</span>
      </div>
      <div class="grid grid--3" style="margin-bottom: 32px;">#{cards}</div>

      <h2 class="section-title">Aktuálna pozícia</h2>
      <div class="card" style="padding: 0; overflow: hidden;">
        <div class="map">
          <div style="position: absolute; top: 16px; left: 16px; background: rgba(255,255,255,0.95); padding: 8px 12px; border-radius: 4px; font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.08em;">Live tracking active</div>
          <div class="map__pin"></div>
        </div>
        <div style="padding: 20px;">
          <div class="label">Kuriér Peter M. · vozidlo 4×4</div>
          <p style="margin: 8px 0 16px 0; color: var(--psi-text-mid); font-size: 14px;">Smer Bratislava IV — optimalizovaná trasa cez križovatku.</p>
          <a href="planovanie.html" class="btn btn--dark btn--sm">Optimalizovať trasu</a>
        </div>
      </div>
    </div>
  HTML
end

# ============================================
# PAGE: PLÁNOVANIE
# ============================================
def page_planovanie
  nepridelene = [
    { id: "ORD-772", lokalita: "Bratislava - Staré Mesto", priorita: "ASAP",         velkost: "XL" },
    { id: "ORD-773", lokalita: "Trnava - Centrum",         priorita: "Krehký tovar", velkost: "M"  },
    { id: "ORD-775", lokalita: "Nitra - Chrenová",         priorita: nil,            velkost: "L"  }
  ]
  cards = nepridelene.map { |o|
    p = o[:priorita] ? %(<div class="order__row">⏱ Priorita: #{o[:priorita]}</div>) : ""
    %(<div class="card card--bordered-left">
        <div style="display:flex; justify-content: space-between; align-items: flex-start; margin-bottom: 12px;">
          <div class="order__id">#{o[:id]}</div>
          <span class="badge badge--label">Veľkosť: #{o[:velkost]}</span>
        </div>
        <div class="order__row">📍 #{o[:lokalita]}</div>
        #{p}
        <a href="#" class="btn btn--primary btn--block" style="margin-top: 14px;">Priradiť kuriérovi</a>
      </div>)
  }.join("\n")

  <<~HTML
    <div class="container">
      <div class="eyebrow">Front-end</div>
      <h1 class="hero-title hero-title--red">Nepridelené.</h1>
      <div style="display:flex; align-items:center; gap: 12px; margin-bottom: 32px;">
        <span class="badge badge--solid-red">5 aktívnych</span>
        <span style="color: var(--psi-text-soft); font-size: 13px;">Priraďte kuriéra k objednávke</span>
      </div>

      <div class="grid grid--sidebar">
        <div>
          <div style="display: flex; flex-direction: column; gap: 16px;">#{cards}</div>

          <div class="card" style="margin-top: 24px;">
            <div class="label" style="margin-bottom: 14px;">Aktuálny výber</div>
            <div style="display: grid; grid-template-columns: auto auto 1fr; gap: 12px; align-items: center;">
              <div style="background: var(--psi-bg); padding: 12px; border-radius: 4px; font-weight: 800; text-align: center;">ORD-772</div>
              <span style="font-size: 22px; color: var(--psi-text-soft);">→</span>
              <select class="form-control" style="margin: 0;"><option>Peter M. - Dodávka</option></select>
            </div>
            <div style="display: flex; justify-content: space-between; align-items: center; margin-top: 16px; gap: 12px;">
              <div>
                <div class="label">E.T.A.</div>
                <div style="font-size: 26px; font-weight: 900;">14:20</div>
              </div>
              <a href="#" class="btn btn--primary">Potvrdiť priradenie</a>
            </div>
          </div>
        </div>

        <aside>
          <div class="card" style="background: var(--psi-bg-light);">
            <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 16px;">
              <div class="label">Optimalizácia trasy</div>
              <div style="display:flex; gap: 4px;">
                <button class="btn btn--ghost btn--sm" style="padding: 6px 10px;">+</button>
                <button class="btn btn--ghost btn--sm" style="padding: 6px 10px;">−</button>
              </div>
            </div>
            <ul style="font-size: 13px; color: var(--psi-text-mid);">
              <li style="padding: 4px 0;">● Sklad: Ivanka pri Dunaji</li>
              <li style="padding: 4px 0;">● Cieľ: Palisády 44, BA</li>
            </ul>
            <div style="margin-top: 12px; font-size: 12px; color: var(--psi-text-soft);">Vzdialenosť: <strong>18.4 km</strong> · Ušetrené: <strong style="color: var(--psi-red);">12% paliva</strong></div>
            <div class="map" style="height: 180px; margin-top: 16px;"><div class="map__pin"></div></div>
            <div style="margin-top: 16px; padding: 14px; background: var(--psi-card); border-radius: 4px; font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.1em; color: var(--psi-text-mid); text-align: center;">✨ Trasa plne optimalizovaná systémom AI</div>
          </div>
        </aside>
      </div>
    </div>
  HTML
end

# ============================================
# PAGE: FLOTILA
# ============================================
def page_flotila
  kurieri = [
    { id: 2049, meno: "Michal Kováč",  typ: :dodavka, balikov: "8/10",  lokalita: "Staré Mesto",   stav: :aktivny },
    { id: 3011, meno: "Anna Malá",     typ: :osobne,  balikov: "3/12",  lokalita: "Petržalka",     stav: :prestavka },
    { id: 1092, meno: "Peter Novák",   typ: :osobne,  balikov: "15/15", lokalita: "Trnava region", stav: :plne_vytazeny },
    { id: 2088, meno: "Jana Smreková", typ: :dodavka, balikov: "0/10",  lokalita: "Sklad B1",      stav: :caka }
  ]
  cards = kurieri.map { |k|
    a, b = k[:balikov].split("/").map(&:to_i)
    pct = (a.to_f / [b, 1].max * 100).to_i
    %(<div class="courier">
        <div class="courier__head">
          <div>
            <div class="courier__id">Kuriér ID ##{k[:id]}</div>
            <div class="courier__name">#{k[:meno]}</div>
          </div>
          <div class="courier__icon">#{vozidlo_icon(k[:typ])}</div>
        </div>
        <div class="courier__meter">
          <span class="label">Aktuálne zaťaženie</span>
          <strong style="font-size: 18px;">#{k[:balikov]} <span style="font-size: 11px; color: var(--psi-text-soft);">balíkov</span></strong>
        </div>
        <div class="progress"><div class="progress__bar#{' progress__bar--black' if k[:stav] == :aktivny}" style="width: #{pct}%"></div></div>
        <div class="courier__foot">
          <span style="color: var(--psi-text-mid);">📍 #{k[:lokalita]}</span>
          <span class="#{stav_class(k[:stav])}">#{stav_label(k[:stav])}</span>
        </div>
      </div>)
  }.join("\n")

  <<~HTML
    <div class="container">
      <div class="eyebrow">Aktuálny stav systému</div>
      <h1 class="hero-title">Flotila &<br>kuriéri.</h1>

      <div style="display: flex; gap: 12px; margin-bottom: 32px;">
        <a href="#" class="btn btn--ghost">Export reportu</a>
        <a href="#" class="btn btn--dark">+ Nové vozidlo</a>
      </div>

      <div class="tabs">
        <span class="tab tab--active">Všetky</span>
        <span class="tab">Osobné</span>
        <span class="tab">Dodávka</span>
        <span class="tab">Kamión</span>
      </div>

      <input type="search" class="form-control" placeholder="🔍  Hľadať kuriéra alebo ŠPZ..." style="margin-bottom: 24px;">

      <div class="grid grid--sidebar">
        <div style="display: flex; flex-direction: column; gap: 14px;">#{cards}</div>

        <aside>
          <div class="card" style="background: var(--psi-bg-light);">
            <div style="display:flex; justify-content: space-between; align-items: center; margin-bottom: 16px;">
              <div class="label">Detail vozidla</div>
              <span class="badge badge--solid-dark">SCANIA-402-BR</span>
            </div>
            <div style="background: var(--psi-card); border-radius: 4px; padding: 32px; text-align: center; margin-bottom: 16px;">
              <div style="font-size: 48px;">🚚</div>
              <div style="font-size: 11px; font-weight: 700; text-transform: uppercase; color: var(--psi-text-soft); margin-top: 8px;">Model: Heavy Carrier 2024</div>
            </div>
            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 16px;">
              <div>
                <div class="label">Kapacita</div>
                <div style="font-size: 28px; font-weight: 900;">42.5 <span style="font-size: 12px; color: var(--psi-text-soft);">m³</span></div>
              </div>
              <div>
                <div class="label">Stav paliva</div>
                <div style="font-size: 28px; font-weight: 900;">74 <span style="font-size: 12px; color: var(--psi-text-soft);">%</span></div>
              </div>
            </div>
            <div class="label">Servisný interval</div>
            <div style="display:flex; justify-content: space-between; align-items: center; font-size: 13px; margin-bottom: 6px;">
              <strong>12 400 km do kontroly</strong>
              <span style="color: var(--psi-text-soft);">80% v poriadku</span>
            </div>
            <div class="progress"><div class="progress__bar progress__bar--black" style="width: 80%"></div></div>
            <div style="display: flex; flex-direction: column; gap: 8px; margin-top: 20px;">
              <a href="#" class="btn btn--dark btn--block">Plánovať trasu</a>
              <a href="#" class="btn btn--ghost btn--block">História jázd</a>
            </div>
          </div>
        </aside>
      </div>
    </div>
  HTML
end

# ============================================
# PAGE: VÝKON
# ============================================
def page_vykon
  karty = [
    { iniciale: "ML", meno: "Marek Lisický", id: "K-8829", bonus: "+580,20 €", dorucene: "99.2%", teren: "Horské oblasti (A+)", hodnotenie: 5 },
    { iniciale: "JH", meno: "Ján Hudák",     id: "K-3312", bonus: "+410,50 €", dorucene: "98.5%", teren: "Mestská doprava (B)", hodnotenie: 5 },
    { iniciale: "AK", meno: "Anna Kovágová", id: "K-1109", bonus: "+385,00 €", dorucene: "97.1%", teren: "Kopcovitý terén (A)", hodnotenie: 4 }
  ]
  rebricek = [
    { poradie: "01", iniciale: "ML", meno: "Marek Lisický", skore: "98.8", dorucenia: "1 240" },
    { poradie: "02", iniciale: "JH", meno: "Ján Hudák",     skore: "95.4", dorucenia: "1 180" },
    { poradie: "03", iniciale: "AK", meno: "Anna Kováčová", skore: "94.2", dorucenia: "1 095" }
  ]
  cards = karty.map { |k|
    %(<div class="card">
        <div style="display: flex; gap: 12px; align-items: center; margin-bottom: 14px;">
          <div style="width: 44px; height: 44px; background: var(--psi-bg); border-radius: 4px; display: grid; place-items: center; font-weight: 800;">#{k[:iniciale]}</div>
          <div style="flex: 1;">
            <div style="font-weight: 800; text-transform: uppercase;">#{k[:meno]}</div>
            <div class="courier__id">ID: #{k[:id]}</div>
          </div>
          <div style="text-align: right;">
            <div class="label">Bonus</div>
            <div style="font-weight: 800; color: var(--psi-red); font-size: 16px;">#{k[:bonus]}</div>
          </div>
        </div>
        <div style="display: flex; justify-content: space-between; padding: 8px 0; border-top: 1px solid var(--psi-border); font-size: 13px;">
          <span class="label">Doručené včas</span><strong>#{k[:dorucene]}</strong>
        </div>
        <div style="display: flex; justify-content: space-between; padding: 8px 0; border-top: 1px solid var(--psi-border); font-size: 13px;">
          <span class="label">Náročnosť terénu</span><span class="badge badge--label">#{k[:teren]}</span>
        </div>
        <div style="display: flex; justify-content: space-between; padding: 8px 0; border-top: 1px solid var(--psi-border); font-size: 13px;">
          <span class="label">Hodnotenie</span><span style="color: var(--psi-warn); letter-spacing: 2px;">#{hviezdy(k[:hodnotenie])}</span>
        </div>
        <a href="#" class="btn btn--primary btn--block" style="margin-top: 14px;">Detailný report</a>
      </div>)
  }.join

  rb = rebricek.map { |r|
    %(<div class="rank-row">
        <div class="rank-row__no">#{r[:poradie]}</div>
        <div class="rank-row__avatar">#{r[:iniciale]}</div>
        <div>
          <div class="rank-row__name">#{r[:meno]}</div>
          <div class="rank-row__meta">#{r[:skore]} skóre · #{r[:dorucenia]} doručení</div>
        </div>
      </div>)
  }.join

  <<~HTML
    <div class="container">
      <div class="eyebrow">Efektivita a finančné vyhodnotenie</div>
      <h1 class="hero-title">Analýza<br>výkonu.</h1>

      <div class="card" style="margin-bottom: 24px;">
        <h3 style="margin: 0 0 4px 0; font-size: 18px; font-weight: 800;">Včasnosť vs. Oneskorenie</h3>
        <div style="font-size: 13px; color: var(--psi-text-mid); margin-bottom: 16px;">Kumulatívny prehľad doručení za aktuálny mesiac.</div>
        <div style="display: flex; gap: 24px; font-size: 12px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.08em; margin-bottom: 16px;">
          <span>■ Včas (94.2%)</span>
          <span style="color: var(--psi-text-soft);">▢ Oneskorenie (5.8%)</span>
        </div>
        <svg viewBox="0 0 600 200" style="width: 100%; height: 200px;">
          <polyline fill="none" stroke="var(--psi-text-soft)" stroke-width="2" stroke-dasharray="4 4" points="0,140 80,135 160,138 240,130 320,128 400,125 480,120 560,115 600,110" />
          <polyline fill="none" stroke="var(--psi-black)" stroke-width="3" points="0,150 80,140 160,130 240,90 320,100 400,70 480,60 560,40 600,30" />
        </svg>
        <div style="display: flex; justify-content: space-between; font-size: 11px; color: var(--psi-text-soft); margin-top: 8px;">
          <span>01.03.</span><span>08.03.</span><span>15.03.</span><span>22.03.</span><span>31.03.</span>
        </div>
      </div>

      <div class="card card--red" style="margin-bottom: 32px;">
        <div style="font-size: 24px;">💰</div>
        <h3 style="margin: 12px 0 4px 0; font-size: 24px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.04em;">Celkové odmeny</h3>
        <div class="label" style="color: rgba(255,255,255,0.85); margin-bottom: 8px;">Marec 2024</div>
        <div style="font-size: 56px; font-weight: 900; line-height: 1;">14 280,50 €</div>
        <div style="margin-top: 16px; padding-top: 16px; border-top: 1px solid rgba(255,255,255,0.2);">
          <div class="label" style="color: rgba(255,255,255,0.85);">Priemerný bonus</div>
          <div style="font-size: 18px; font-weight: 800; margin-top: 4px;">420,00 € / kuriér</div>
        </div>
      </div>

      <h2 class="section-title">Karty kuriérov</h2>
      <div class="tabs">
        <span class="label" style="margin-right: 12px;">Filter: Všetci</span>
        <span class="tab tab--active">Zoradiť: Skóre</span>
      </div>
      <div class="grid grid--3" style="margin-bottom: 32px;">#{cards}</div>

      <div class="card" style="border-left: 4px solid var(--psi-red);">
        <h3 style="margin: 0 0 16px 0; font-size: 22px; font-weight: 800; text-transform: uppercase;">Rebríček kuriérov mesiaca</h3>
        #{rb}
      </div>
    </div>
  HTML
end

# ============================================
# PAGE: OBJEDNÁVKY
# ============================================
def page_objednavky
  objednavky = [
    { id: "8829-XQ", stav: "Na ceste",   lokalita: "Bratislava obvod 04", datum: "October 24, 2023", okno: "14:00 - 16:30 EST" },
    { id: "9921-X",  stav: "Doručené",   lokalita: "Snakov 6767",          datum: "October 23, 2023", okno: "10:00 - 12:00 EST" },
    { id: "7721-B",  stav: "Pripravené", lokalita: "Nitra Chrenová",       datum: "October 25, 2023", okno: "08:30 - 10:30 EST" }
  ]
  cards = objednavky.map { |o|
    cls = case o[:stav]
          when "Doručené"   then "badge badge--green"
          when "Pripravené" then "badge badge--gray"
          else                   "badge badge--red"
          end
    href = "objednavka_#{o[:id]}.html"
    %(<a href="#{href}" class="order" style="color: inherit; text-decoration: none;">
        <div class="order__head">
          <div>
            <div class="label">Objednávka</div>
            <div class="order__id">##{o[:id]}</div>
          </div>
          <span class="#{cls}">#{o[:stav]}</span>
        </div>
        <div class="order__row">📍 #{o[:lokalita]}</div>
        <div class="order__row">📅 #{o[:datum]}</div>
        <div class="order__row">⏱ #{o[:okno]}</div>
      </a>)
  }.join

  <<~HTML
    <div class="container">
      <div class="eyebrow">Správa objednávok</div>
      <h1 class="hero-title">Vaše<br>zásielky.</h1>
      <p style="max-width: 540px; color: var(--psi-text-mid); margin-bottom: 32px;">Sledujte stav, upravujte termíny a komunikujte s podporou — všetko na jednom mieste.</p>

      <div style="display: flex; gap: 12px; margin-bottom: 24px; flex-wrap: wrap;">
        <a href="objednavky_pristup.html" class="btn btn--primary">Prístup k objednávke</a>
        <a href="#" class="btn btn--ghost">Sledovať zásielku</a>
      </div>

      <div class="grid grid--3">#{cards}</div>
    </div>
  HTML
end

# ============================================
# PAGE: OBJEDNÁVKA SHOW
# ============================================
def page_objednavka_show
  <<~HTML
    <div class="container container--narrow">
      <div class="label" style="margin-bottom: 8px;">Objednávka #8829-XQ</div>
      <h1 class="hero-title hero-title--red">Na ceste.</h1>

      <p style="color: var(--psi-text-mid); margin-bottom: 12px;">Vaša zásielka sa momentálne nachádza v distribučnom centre. Predpokladaný príchod do 2 hodín.</p>
      <div class="tracker"><div class="tracker__fill" style="width: 60%"></div></div>

      <div class="card" style="margin-top: 32px;">
        <div class="label" style="margin-bottom: 14px;">📦 Zhrnutie položiek</div>
        <div style="padding: 8px 0; border-bottom: 1px solid var(--psi-border);">
          <strong>Architektonický rysovací stôl (na mieru)</strong>
          <div style="font-size: 13px; color: var(--psi-text-soft);">Model X-200 | Slate Finish</div>
        </div>
        <div style="padding: 8px 0;">
          <strong>Priemyselná stolná lampa</strong>
          <div style="font-size: 13px; color: var(--psi-text-soft);">Matte Black | 4000K LED</div>
        </div>
      </div>

      <div class="card" style="margin-top: 16px;">
        <div class="label">Lokalita</div>
        <div style="font-size: 22px; font-weight: 800; margin-top: 4px;">Snakov 6767</div>
      </div>

      <div class="card" style="margin-top: 16px;">
        <div class="label">Plánované</div>
        <div style="font-size: 22px; font-weight: 800; margin-top: 4px;">October 24, 2023</div>
        <div style="color: var(--psi-text-mid);">14:00 - 16:30 EST</div>
      </div>

      <div class="card card--red" style="margin-top: 16px;">
        <div class="label">Logistická kontrola</div>
        <h3 style="margin: 8px 0 16px 0; font-size: 20px; font-weight: 800;">Potrebujete zmeniť termín alebo miesto doručenia?</h3>
        <a href="objednavka_9921-X_upravit.html" class="btn btn--block" style="background: white; color: var(--psi-red);">Zmeniť údaje o doručení</a>
      </div>

      <div style="margin-top: 24px; text-align: center;">
        <p style="color: var(--psi-text-mid); margin-bottom: 8px;">Máte problémy so sledovaním alebo tovarom?</p>
        <a href="kontakt.html" style="color: var(--psi-red); font-weight: 700; text-transform: uppercase; letter-spacing: 0.08em; border-bottom: 1px solid var(--psi-red); padding-bottom: 2px;">Kontaktovať podporu</a>
      </div>

      <div class="card" style="margin-top: 32px; padding: 0; overflow: hidden;">
        <div class="map"><div class="map__pin"></div></div>
        <div style="padding: 20px;">
          <div class="label">Živé sledovanie</div>
          <div style="font-size: 22px; font-weight: 800; color: var(--psi-red); margin-top: 4px;">Bratislava obvod 04</div>
        </div>
      </div>

      <div style="display: flex; flex-direction: column; gap: 8px; margin-top: 24px;">
        <a href="objednavka_8829-XQ_platba.html" class="btn btn--primary btn--lg btn--block">Pokračovať na platbu</a>
        <a href="kontakt.html" class="btn btn--ghost btn--block">Problém?</a>
      </div>
    </div>
  HTML
end

# ============================================
# PAGE: PRÍSTUP
# ============================================
def page_pristup
  <<~HTML
    <div class="container container--narrow">
      <div class="eyebrow">Správa objednávok</div>
      <h1 class="hero-title hero-title--red">Prístup k<br>objednávke.</h1>
      <p style="color: var(--psi-text-mid); margin-bottom: 32px;">Zadajte svoje logistické údaje pre zobrazenie stavu v reálnom čase a správu podrobností o zásielke.</p>

      <form>
        <div class="form-group">
          <label>ID objednávky</label>
          <input class="form-control" placeholder="ORD-000000">
        </div>
        <div class="form-group">
          <label>Heslo</label>
          <input type="password" class="form-control" placeholder="••••••••">
        </div>
        <button type="button" class="btn btn--primary btn--lg btn--block">Pristúpiť k objednávke →</button>
        <div style="margin-top: 24px;">
          <a href="#" style="font-size: 13px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.08em; color: var(--psi-text); border-bottom: 1px solid var(--psi-text); padding-bottom: 2px;">Zabudnuté heslo?</a>
        </div>
      </form>
    </div>
  HTML
end

# ============================================
# PAGE: UPRAVIŤ DORUČENIE
# ============================================
def page_upravit
  <<~HTML
    <div class="container container--narrow">
      <div class="notice">
        <div class="notice__icon">🔔</div>
        <div>
          <div class="notice__title">Systémové upozornenie</div>
          <div style="font-size: 13px;">Pokyny na doručenie boli aktualizované pre objednávku #9921-X.</div>
        </div>
      </div>

      <div class="label" style="margin-bottom: 8px;">Stav: prebieha preprava</div>
      <h1 class="hero-title hero-title--red">Poloha<br>balíka.</h1>

      <div class="card card--bordered-left" style="margin-bottom: 24px;">
        <div class="label">Nový dátum doručenia</div>
        <div style="font-size: 22px; font-weight: 800; margin-top: 4px;">Oct 24, 2023</div>
      </div>

      <div class="form-group">
        <label>Miesto vyzdvihnutia</label>
        <input class="form-control" value="Pošta Snakov" readonly>
      </div>

      <div class="form-group">
        <label>Miesto doručenia</label>
        <input class="form-control" value="Snakov 6767">
      </div>

      <div class="card" style="margin-bottom: 24px; padding: 0; overflow: hidden;">
        <div class="map" style="height: 200px;"><div class="map__pin"></div></div>
        <div style="display: grid; grid-template-columns: 1fr 1fr;">
          <button class="btn" style="background: white; color: var(--psi-red); border-radius: 0; padding: 18px;">🚫 Nedoručené</button>
          <button class="btn btn--ghost" style="border-radius: 0; padding: 18px;">✓ Doručené</button>
        </div>
      </div>

      <div class="card" style="background: var(--psi-bg-light); margin-bottom: 24px;">
        <div class="label">Špeciálne pokyny</div>
        <textarea class="form-control" rows="3" style="margin-top: 8px;">Mám tu psa Dana zazvoňte</textarea>
      </div>

      <div class="card card--red" style="margin-bottom: 16px;">
        <div style="display: flex; gap: 12px; align-items: center;">
          <div style="font-size: 24px;">📦</div>
          <div>
            <div class="label" style="color: rgba(255,255,255,0.85);">Hmotnosť balíka</div>
            <div style="font-size: 24px; font-weight: 900;">14.2 KG</div>
          </div>
        </div>
      </div>

      <div style="display: flex; flex-direction: column; gap: 8px;">
        <a href="objednavka_8829-XQ_platba.html" class="btn btn--primary btn--lg btn--block">Označiť ako doručené</a>
        <a href="kontakt.html" class="btn btn--ghost btn--block">Problém?</a>
      </div>
    </div>
  HTML
end

# ============================================
# PAGE: PLATBA
# ============================================
def page_platba
  <<~HTML
    <div class="container container--narrow">
      <div class="eyebrow">Platba a potvrdenie</div>
      <h1 class="hero-title">Skontrolujte<br>a zaplaťte.</h1>

      <p style="color: var(--psi-text-mid); margin-bottom: 32px;">Objednávka #8829-XQ je pripravená na vyrovnanie. Po potvrdení dostanete e-mailové potvrdenie.</p>

      <div class="card" style="margin-bottom: 16px;">
        <h3 style="margin: 0 0 16px 0; font-size: 16px; font-weight: 800; text-transform: uppercase;">Súhrn</h3>
        <div style="display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid var(--psi-border);">
          <span class="label">Cena tovaru</span><strong>248,00 EUR</strong>
        </div>
        <div style="display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid var(--psi-border);">
          <span class="label">Doprava</span><strong>12,50 EUR</strong>
        </div>
        <div style="display: flex; justify-content: space-between; padding: 14px 0 4px 0;">
          <span style="font-weight: 800; text-transform: uppercase;">Spolu</span>
          <strong style="font-size: 26px; color: var(--psi-red);">260,50 EUR</strong>
        </div>
      </div>

      <div class="card" style="margin-bottom: 24px;">
        <h3 style="margin: 0 0 16px 0; font-size: 16px; font-weight: 800; text-transform: uppercase;">Spôsob platby</h3>
        <label style="display: flex; gap: 12px; align-items: center; padding: 12px; border: 1px solid var(--psi-red); border-radius: 4px; margin-bottom: 8px; cursor: pointer;">
          <input type="radio" name="payment" checked>
          <span style="font-size: 22px;">💳</span>
          <div style="flex: 1;"><div style="font-weight: 700;">Karta</div><div style="font-size: 12px; color: var(--psi-text-soft);">Visa, Mastercard</div></div>
        </label>
        <label style="display: flex; gap: 12px; align-items: center; padding: 12px; border: 1px solid var(--psi-border); border-radius: 4px; margin-bottom: 8px; cursor: pointer;">
          <input type="radio" name="payment">
          <span style="font-size: 22px;">🏦</span>
          <div style="flex: 1;"><div style="font-weight: 700;">Bankový prevod</div><div style="font-size: 12px; color: var(--psi-text-soft);">Príkaz na úhradu</div></div>
        </label>
        <label style="display: flex; gap: 12px; align-items: center; padding: 12px; border: 1px solid var(--psi-border); border-radius: 4px; cursor: pointer;">
          <input type="radio" name="payment">
          <span style="font-size: 22px;">📱</span>
          <div style="flex: 1;"><div style="font-weight: 700;">Apple Pay / Google Pay</div><div style="font-size: 12px; color: var(--psi-text-soft);">Rýchla platba</div></div>
        </label>
      </div>

      <div style="display: flex; flex-direction: column; gap: 8px;">
        <a href="#" class="btn btn--primary btn--lg btn--block">Zaplatiť 260,50 EUR</a>
        <a href="objednavka_8829-XQ.html" class="btn btn--ghost btn--block">← Späť na detail</a>
      </div>
    </div>
  HTML
end

# ============================================
# PAGE: O NÁS
# ============================================
def page_o_nas
  <<~HTML
    <div class="container container--narrow">
      <div class="eyebrow">Spoločnosť</div>
      <h1 class="hero-title">O nás.</h1>
      <p style="font-size: 18px; color: var(--psi-text-mid); line-height: 1.6;">PSI Logistický Dispečing je systém štvrtej generácie pre riadenie kuriérov, flotily a zásielok v reálnom čase. Stojí za ním tím, ktorý dvanásť rokov tlačí vpred logistiku v strednej Európe.</p>

      <div class="grid grid--3" style="margin-top: 32px;">
        <div class="card"><div class="stat__value" style="color: var(--psi-red); font-size: 40px;">12+</div><div class="label">Rokov skúseností</div></div>
        <div class="card"><div class="stat__value" style="color: var(--psi-red); font-size: 40px;">1.2M</div><div class="label">Zásielok ročne</div></div>
        <div class="card"><div class="stat__value" style="color: var(--psi-red); font-size: 40px;">98%</div><div class="label">Včasnosť doručenia</div></div>
      </div>
    </div>
  HTML
end

# ============================================
# PAGE: SLUŽBY
# ============================================
def page_sluzby
  sluzby = [
    { ikona: "🚚", nazov: "Riadenie flotily",     popis: "Komplexný prehľad o všetkých vozidlách, kuriéroch a kapacite v reálnom čase." },
    { ikona: "📦", nazov: "Plánovanie rozvozov",  popis: "AI-optimalizované trasy, ktoré ušetria až 12% nákladov na palivo." },
    { ikona: "📊", nazov: "Výkonnostná analytika",popis: "Bonusy, hodnotenia a rebríčky kuriérov mesiaca pre motiváciu tímu." },
    { ikona: "🛰", nazov: "Live tracking",         popis: "Sledovanie zásielok v reálnom čase pre dispečerov aj zákazníkov." },
    { ikona: "⚡", nazov: "Express doručenie",    popis: "Akútne termíny do 2 hodín s prioritným spracovaním." },
    { ikona: "🛟", nazov: "24/7 podpora",         popis: "Tím, ktorý vám zdvihne, keď to potrebujete najviac." }
  ]
  cards = sluzby.map { |s|
    %(<div class="card">
        <div style="font-size: 40px; margin-bottom: 12px;">#{s[:ikona]}</div>
        <h3 style="margin: 0 0 8px 0; font-size: 18px; font-weight: 800; text-transform: uppercase;">#{s[:nazov]}</h3>
        <p style="margin: 0; color: var(--psi-text-mid); font-size: 14px;">#{s[:popis]}</p>
      </div>)
  }.join

  <<~HTML
    <div class="container">
      <div class="eyebrow">Čo robíme</div>
      <h1 class="hero-title">Naše<br>služby.</h1>
      <div class="grid grid--3" style="margin-top: 32px;">#{cards}</div>
    </div>
  HTML
end

# ============================================
# PAGE: KONTAKT
# ============================================
def page_kontakt
  <<~HTML
    <div class="container container--narrow">
      <div class="eyebrow">Spojte sa s nami</div>
      <h1 class="hero-title hero-title--red">Kontakt.</h1>

      <div class="grid grid--2" style="margin-top: 16px; margin-bottom: 32px;">
        <div class="card">
          <div class="label">Telefón</div>
          <div style="font-size: 18px; font-weight: 800; margin-top: 4px;">+421 900 000 000</div>
          <div style="color: var(--psi-text-soft); font-size: 12px; margin-top: 4px;">Po–Pi 8:00–18:00</div>
        </div>
        <div class="card">
          <div class="label">E-mail</div>
          <div style="font-size: 18px; font-weight: 800; margin-top: 4px;">info@psi-dispecing.sk</div>
          <div style="color: var(--psi-text-soft); font-size: 12px; margin-top: 4px;">Odpovieme do 24 h</div>
        </div>
      </div>

      <div class="card">
        <h3 style="margin: 0 0 16px 0; font-size: 18px; font-weight: 800; text-transform: uppercase;">Napíšte nám</h3>
        <form>
          <div class="form-group"><label>Meno</label><input class="form-control"></div>
          <div class="form-group"><label>E-mail</label><input type="email" class="form-control"></div>
          <div class="form-group"><label>Správa</label><textarea rows="5" class="form-control"></textarea></div>
          <button type="button" class="btn btn--primary btn--lg btn--block">Odoslať</button>
        </form>
      </div>
    </div>
  HTML
end

# ============================================
# RENDER
# ============================================
PAGES = [
  ["index.html",                     "Prehľad dispečera · PSI",      "prehlad.html",       page_prehlad],
  ["prehlad.html",                   "Prehľad dispečera · PSI",      "prehlad.html",       page_prehlad],
  ["planovanie.html",                "Plánovanie rozvozov · PSI",    "planovanie.html",    page_planovanie],
  ["flotila.html",                   "Flotila a kuriéri · PSI",       "flotila.html",       page_flotila],
  ["vykon.html",                     "Výkonnosť kuriérov · PSI",      "vykon.html",         page_vykon],
  ["objednavky.html",                "Správa objednávok · PSI",       "objednavky.html",    page_objednavky],
  ["objednavky_pristup.html",        "Prístup k objednávke · PSI",    "objednavky.html",    page_pristup],
  ["objednavka_8829-XQ.html",        "Detail objednávky · PSI",       "objednavky.html",    page_objednavka_show],
  ["objednavka_9921-X_upravit.html", "Upraviť doručenie · PSI",       "objednavky.html",    page_upravit],
  ["objednavka_8829-XQ_platba.html", "Platba a potvrdenie · PSI",     "objednavky.html",    page_platba],
  ["o-nas.html",                     "O nás · PSI",                   "o-nas.html",         page_o_nas],
  ["sluzby.html",                    "Služby · PSI",                  "sluzby.html",        page_sluzby],
  ["kontakt.html",                   "Kontakt · PSI",                 "kontakt.html",       page_kontakt]
]

PAGES.each do |fname, title, current, body|
  File.write(File.join(OUT, fname), layout(title, current, body))
  puts "✓ #{fname}"
end

puts "\nPreview created: #{OUT}/index.html"
