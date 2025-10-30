class ProjectsController < ApplicationController
  before_action :set_team
  before_action :set_project, only: [ :show, :edit, :update, :destroy, :archive ]
  rate_limit to: 10, within: 1.minute, only: [ :create, :update ]

  def index
    @projects = policy_scope(Project).where(team: @team).not_archived
  end

  def show
    authorize @project
    @tasks = @project.tasks.order(position: :asc)
    @suggestions = Rails.cache.read("project_#{@project.id}_ai_suggestions")
  end

  def new
    @project = @team.projects.build
    authorize @project
  end

  def create
    @project = @team.projects.build(project_params)
    authorize @project
    if @project.save
      redirect_to team_projects_path(@team, @project), notice: "Project created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    authorize @project
    if @project.update(project_params)
      redirect_to team_projects_path(@team, @project), notice: "Project updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @project
    @project.destroy
    redirect_to team_projects_path(@team), notice: "Project deleted successfully."
  end

  def archive
    authorize @project

    if Projects::Archiver.new(project: @project).call
      redirect_to team_projects_path(@team), notice: "Project #{@project.archived? ? 'archived' : 'unarchived'} successfully."
    else
      redirect_to team_projects_path(@team), alert: "Project could not be archived."
    end
  end

  def generate_suggestions
    @project = @team.projects.find(params[:project_id])
    authorize @project, :show?

    generator = Projects::SuggestionGenerator.new(project: @project)
    if generator.call
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.append("notifications", partial: "shared/notification", locals: { message: "Generating suggestions..." }) }
        format.html { redirect_to team_project_path(@team, @project), notice: "Generating suggestions..." }
      end
    else
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.append("notifications", partial: "shared/notification", locals: { message: "Generating suggestions..." }) }
        format.html { redirect_to team_project_path(@team, @project), alert: "Couldn't generate suggestions." }
      end
    end
  end

  private

  def set_team
    @team = Team.find_by!(slug: params[:team_id])
  end

  def set_project
    @project = @team.projects.find(params[:id])
  end

  def project_params
    params.require(:project).permit(:name, :description, :status)
  end
end
