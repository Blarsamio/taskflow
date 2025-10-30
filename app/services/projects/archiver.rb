# What would this service need?
module Projects
  class Archiver
    def initialize(project:, archived_by: nil)
      @project = project
      @archived_by = archived_by
    end

    def call
      ActiveRecord::Base.transaction do
        @project.update!(archived: !@project.archived)
      end
      true
    rescue ActiveRecord::RecordInvalid
      false
    end
  end
end
