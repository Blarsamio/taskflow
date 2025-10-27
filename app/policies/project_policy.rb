class ProjectPolicy < ApplicationPolicy
  def show?
    user.member_of?(record.team)
  end

  def create?
    user.member_of?(record.team)
  end

  def update?
    user.member_of?(record.team)
  end

  def destroy?
    user.admin_of?(record.team)
  end

  class Scope < Scope
    def resolve
      team_ids = user.teams.pluck(:id)
      scope.where(team_id: team_ids)
    end
  end
end
