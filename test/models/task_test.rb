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

require "test_helper"

class TaskTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
