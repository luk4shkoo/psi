class HomeController < ApplicationController
  # Verejná domáca stránka pre nelogovaných používateľov
  def index
    # Ak je dispečer prihlásený, presmerujeme rovno na dashboard
    redirect_to prehlad_path and return if dispecer?
  end
end
