# == Schema Information
#
# Table name: memberships
#
#  id         :integer          not null, primary key
#  user_id    :integer          not null
#  team_id    :integer          not null
#  role       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_memberships_on_team_id  (team_id)
#  index_memberships_on_user_id  (user_id)
#

class Membership < ApplicationRecord
  belongs_to :user
  belongs_to :team

  enum role: { member: "member", admin: "admin" }

  validates :role, presence: true
  validates :user_id, uniqueness: { scope: :team_id }, message: "is already a member of this team"
end
