class TaskPolicy < ApplicationPolicy
  def show?
    user.member_of?(record.project.team)
  end

  def create?
    user.member_of?(record.project.team)
  end

  def update?
    user.member_of?(record.project.team)
  end

  def destroy?
    user == record.created_by || user.admin_of?(record.project.team)
  end

  class Scope < Scope
    def resolve
      team_ids = user.teams.pluck(:id)
      scope.joins(project: :team).where(projects: { team_id: team_ids })
    end
  end
end
