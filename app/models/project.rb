# == Schema Information
#
# Table name: projects
#
#  id          :integer          not null, primary key
#  name        :string
#  description :text
#  team_id     :integer          not null
#  status      :string
#  archived    :boolean
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
# Indexes
#
#  index_projects_on_team_id  (team_id)
#

class Project < ApplicationRecord
  belongs_to :team
  has_many :tasks, dependent: :destroy

  enum :status, { active: "active", on_hold: "on_hold", completed: "completed" }

  validates :name, presence: true

  scope :not_archived, -> { where(archived: false) }
  scope :archived_projects, -> { where(archived: true) }

  broadcast_refreshes
end
