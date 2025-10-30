module Projects
  class SuggestionGenerator
    def initialize(project:)
      @project = project
    end

    def call
      AiTaskSuggestionJob.perform_later(@project.id)
      true
    rescue ActiveJob::DeserializationError
      false
    end
  end
end
