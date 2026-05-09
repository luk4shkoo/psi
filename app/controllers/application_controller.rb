class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception
  helper_method :current_user, :dispecer?, :customer_order

  private

  # Vráti prihláseného dispečera zo session
  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def dispecer?
    current_user&.dispecer?
  end

  # Presmeruje na login ak nie je prihlásený dispečer
  def require_dispatcher
    return if dispecer?
    flash[:alert] = "Tato sekcia je dostupna len pre dispecerov. Prihlaste sa."
    redirect_to login_path
  end

  # Vráti objednávku zákazníka zo session
  def customer_order
    return @customer_order if defined?(@customer_order)
    oid = session[:customer_order_id]
    @customer_order = oid ? Order.find_by(id: oid) : nil
  end

  # Presmeruje na sledovanie ak zákazník nie je prihlásený
  def require_customer_access
    return if customer_order
    flash[:alert] = "Najprv sa prihlaste k svojej objednavke."
    redirect_to sledovanie_path
  end
end
