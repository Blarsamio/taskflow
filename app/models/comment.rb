# == Schema Information
#
# Table name: comments
#
#  id         :integer          not null, primary key
#  body       :text
#  task_id    :integer          not null
#  user_id    :integer          not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_comments_on_task_id  (task_id)
#  index_comments_on_user_id  (user_id)
#

class Comment < ApplicationRecord
  belongs_to :task
  belongs_to :user

  validates :body, presence: true

  after_create_commit :broadcast_comment
  after_destroy_commit :notify_participants

  private

  def broadcast_comment
    broadcast_append_to "task_#{task_id}_comments", target: "comments", partial: "comments/comment", locals: { comment: self }
  end

  def notify_participants
    CommentNotificationJob.perform_later(id)
  end
end
