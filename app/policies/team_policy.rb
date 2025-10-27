class TeamPolicy < ApplicationPolicy
  def show?
    user.member_of?(record)
  end

  def update?
    user.admin_of?(record)
  end

  def destroy?
    user.admin_of?(record)
  end

  class Scope < Scope
    def resolve
      scope.joins(:memberships).where(memberships: { user_id: user.id })
    end
  end
end
