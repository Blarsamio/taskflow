# == Schema Information
#
# Table name: task_activities
#
#  id         :integer          not null, primary key
#  task_id    :integer          not null
#  user_id    :integer          not null
#  action     :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_task_activities_on_task_id  (task_id)
#  index_task_activities_on_user_id  (user_id)
#

require "test_helper"

class TaskActivityTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
