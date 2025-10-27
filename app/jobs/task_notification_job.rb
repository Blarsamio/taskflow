class TaskNotificationJob < ApplicationJob
  queue_as :default

  def perform(task_id, notification_type)
    task = Task.find(task_id)
    case notification_type
    when "assigned"
        TaskMailer.assigned(task).deliver_now if task.assigned_to
    when "due_soon"
        TaskMailer.due_soon(task).deliver_now if task.assigned_to
    when "overdue"
        TaskMailer.overdue(task).deliver_now if task.assigned_to
    end
  end
end
