class TeamsController < ApplicationController
  before_action :set_team, only: [ :show, :edit, :update, :destroy ]

  def index
    @teams = policy_scope(Team)
  end

  def show
    authorize @team
    @projects = @team.projects.not_archived
  end

  def new
    @team = Team.new
    authorize @team
  end

  def create
    @team = Team.new(team_params)
    authorize @team
    if @team.save
      @team.memberships.create!(user: Current.user, role: "admin")
      redirect_to @team, notice: "Team created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    authorize @team
    if @team.update(team_params)
      redirect_to @team, notice: "Team updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @team
    @team.destroy
    redirect_to teams_path, notice: "Team deleted successfully."
  end

  private

  def set_team
    @team = Team.find_by(slug: params[:id])
  end

  def team_params
    params.require(:team).permit(:name)
  end
end
