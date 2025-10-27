# == Schema Information
#
# Table name: tasks
#
#  id             :integer          not null, primary key
#  title          :string
#  description    :text
#  project_id     :integer          not null
#  assigned_to_id :integer          not null
#  created_by_id  :integer          not null
#  status         :string
#  priority       :string
#  due_date       :datetime
#  completed_at   :datetime
#  position       :integer
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
# Indexes
#
#  index_tasks_on_assigned_to_id  (assigned_to_id)
#  index_tasks_on_created_by_id   (created_by_id)
#  index_tasks_on_project_id      (project_id)
#

class Task < ApplicationRecord
  belongs_to :project
  belongs_to :assigned_to, class_name: "User", optional: true
  belongs_to :created_by, class_name: "User"
  has_many :comments, dependent: :destroy
  has_many :task_activities, dependent: :destroy
  has_many_attached :attachments

  enum :status, { backlog: "backlog", todo: "todo", in_progress: "in_progress", review: "review", done: "done" }
  enum :priority, { low: "low", medium: "medium", high: "high", urgent: "urgent" }

  validates :title, presence: true
  validates :status, presence: true
  validates :priority, presence: true

  after_update :log_activity
  after_update :notify_assignee, if: :assigned_to_id_previously_changed?
  after_update :broadcast_update

  scope :incomplete, -> { where.not(status: "done") }
  scope :overdue, -> { incomplete.where("due_date < ?", Time.current) }

  private

  def log_activity
    return unless saved_changes.any?

    TaskActivity.create!(
      task: self,
      user: Current.user,
      action: "updated",
      changes: saved_changes
    )
  end

  def notify_assignee
    TaskNotificationJob.perform_later(id, "assigned")
  end

  def broadcast_update
    broadcast_replace_to "project_#{project_id}_tasks", target: "task_#{id}", partial: "tasks/task", locals: { task: self }
  end
end
