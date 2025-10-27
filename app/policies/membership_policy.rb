class MembershipPolicy < ApplicationPolicy
  def create?
    user.admin_of?(record.team)
  end

  def destroy?
    user.admin_of?(record.team) && record.user != user
  end
end
