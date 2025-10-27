# == Schema Information
#
# Table name: users
#
#  id              :integer          not null, primary key
#  email_address   :string           not null
#  password_digest :string           not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#
# Indexes
#
#  index_users_on_email_address  (email_address) UNIQUE
#

class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :memberships, dependent: :destroy
  has_many :teams, through: :memberships
  has_many :assigned_tasks, class_name: "Task", foreign_key: "assigned_to_id"
  has_many :created_tasks, class_name: "Task", foreign_key: "created_by_id"
  has_many :comments, dependent: :destroy
  has_many :task_activities, dependent: :destroy

  has_one_attached :avatar

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :name, presence: true
  validates :email_address, presence: true, uniqueness: true

  after_create :create_personal_team

  def admin_of?(team)
    memberships.find_by(team: team, role: "admin").present?
  end

  def member_of?(team)
    memberships.find_by(team: team).present?
  end

  private

  def create_personal_team
    team = teams.create!(name: "#{name}'s Team", slug: "#{name.parameterize}-#{SecureRandom.hex(3)}")
    # When creating a team through the association, a membership is automatically created
    # We need to ensure it has the admin role
    memberships.find_or_create_by!(team: team) do |membership|
      membership.role = "admin"
    end
  end
end
