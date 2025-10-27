class ApplicationController < ActionController::Base
  include Authentication
  include Pundit::Authorization
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  before_action :set_current_user

  after_action :verify_authorized, except: :index, unless: :skip_pundit?
  after_action :verify_policy_scoped, only: :index, unless: :skip_pundit?

  private

  def set_current_team
    if params[:team_id]
      team = Current.user.teams.find_by(slug: params[:team_id])
      Current.team = team if team
    else
      Current.team = Current.user.teams.first
    end
  end

  def user_not_authorized
    flash[:alert] = "You are not authorized to perform this action."
    redirect_to(request.referrer || root_path)
  end

  def skip_pundit?
    # Skip Pundit for Rails internal controllers and specific controllers
    params[:controller] =~ /(^(rails_)?admin)|(^pages$)|(^sessions$)|(^passwords$)/
  end
end
