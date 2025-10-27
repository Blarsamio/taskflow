class CommentNotificationJob < ApplicationJob
  queue_as :default

  def perform(comment_id)
    comment = Comment.find(comment_id)
    task = comment.task

    TaskMailer.new_comment(comment, task.created_by).deliver_now if task.created_by != comment.user
    TaskMailer.new_comment(comment, task.assigned_to).deliver_now if task.assigned_to && task.assigned_to != comment.user
  end
end
