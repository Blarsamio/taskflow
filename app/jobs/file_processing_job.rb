class FileProcessingJob < ApplicationJob
  queue_as :default

  def perform(attachment_id)
    attachment = ActiveStorage::Attachment.find(attachment_id)

    if attachment.content_type.start_with?("image/")
      attachment.variant(resize_to_limit: [800, 600]).processed
      attachment.variant(resize_to_limit: [200, 150]).processed
    end

    task = attachment.record
    TaskActivity.create!(
      task: task,
      user: Current.user || task.created_by,
      action: "file_attached",
      changes: { filename: attachment.filename.to_s }
    )
  end
end
