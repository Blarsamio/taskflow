class TaskMailer < ApplicationMailer
  def assigned(task)
    @task = task
    @user = task.assigned_to
    mail(to: @user.email_address, subject: "New Task Assigned: #{@task.title}")
  end

  def due_soon(task)
    @task = task
    @user = task.assigned_to
    mail(to: @user.email_address, subject: "Task Due Soon: #{@task.title}")
  end

  def overdue(task)
    @task = task
    @user = task.assigned_to
    mail(to: @user.email_address, subject: "Task Overdue: #{@task.title}")
  end

  def new_comment(comment, user)
    @comment = comment
    @user = user
    mail(to: @user.email_address, subject: "New Comment on Task: #{@comment.task.title}")
  end

  def daily_digest(user)
    @user = user
    @tasks = user.assigned_tasks.incomplete
    @overdue_tasks = @tasks.overdue

    mail(to: @user.email_address, subject: "Daily Task Digest")
  end
end
