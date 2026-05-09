class SessionsController < ApplicationController
  # Formulár pre prihlásenie dispečera
  def new; end

  # Overí email+heslo, uloží user_id do session
  def create
    user = User.find_by(email: params[:email].to_s.downcase.strip)
    if user&.authenticate(params[:password])
      session[:user_id] = user.id
      redirect_to prehlad_path, notice: "Vitajte späť, #{user.meno}."
    else
      flash.now[:alert] = "Nesprávny email alebo heslo."
      render :new, status: :unauthorized
    end
  end

  # Odhlásenie — vymaže celú session
  def destroy
    reset_session
    redirect_to root_path, notice: "Boli ste odhlásený."
  end
end
