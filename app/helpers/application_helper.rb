module ApplicationHelper
  def nav_link_to(name, path, opts = {})
    css = "psi-nav__link"
    css << " psi-nav__link--active" if current_page?(path)
    link_to name, path, class: css, **opts
  end

  def stav_class(stav)
    {
      aktivny:       "badge badge--green",
      prestavka:     "badge badge--red",
      plne_vytazeny: "badge badge--green",
      caka:          "badge badge--gray"
    }[stav.to_sym] || "badge"
  end

  def stav_label(stav)
    {
      aktivny:       "Aktívny",
      prestavka:     "Prestávka",
      plne_vytazeny: "Plne vyťažený",
      caka:          "Čaká"
    }[stav.to_sym] || stav.to_s.humanize
  end

  def vozidlo_icon(typ)
    { dodavka: "🚚", osobne: "🚗", kamion: "🚛" }[typ.to_sym] || "📦"
  end

  def hviezdy(n)
    "★" * n.to_i + "☆" * (5 - n.to_i)
  end
end
