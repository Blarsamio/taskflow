class AiTaskSuggestionJob < ApplicationJob
  queue_as :default

  def perform(project_id)
    project = Project.find(project_id)
    # TODO: Implement AI task suggestion logic
    sleep 2 # Simulate long-running task
    suggestions = generate_suggestions(project)
    Rails.cache.write("project_#{project_id}_ai_suggestions", suggestions, expires_in: 1.hour)
    ActionCable.server.broadcast("project_#{project_id}", {
      type: "suggestions_ready",
      suggestions: suggestions
    })
  end

  private

  def generate_suggestions(project)
    incomplete_tasks = project.tasks.incomplete

    {
      overdue_count: incomplete_tasks.overdue.count,
      unassigned_count: incomplete_tasks.where(assigned_to: nil).count,
      high_priority_count: incomplete_tasks.where(priority: "high").count,
      recommendations: [
        "3 tasks are overdue - consider adjusting deadlines",
        "5 tasks are unassigned - distribute workload",
        "Consider breaking down large tasks into subtasks"
      ]
    }
  end
end
